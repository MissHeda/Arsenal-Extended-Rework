"""Arma config reader for the verify tools: preprocessor, lenient parser, addon merge, class inheritance.

Independent of the mod under test. Parses derapified / plain config text the way the game treats it:
 - unquoted values are strings (or numbers when they look like one), a missing ';' after '}' is accepted,
 - a class defined twice in one file: the FIRST definition is kept (same rule as debin's rap.mjs), counted in stats,
 - a class defined again by a LATER addon updates the existing class (new/changed properties, optional new base),
 - `class X: Y` looks Y up in the enclosing scope and its bases, then outwards (never X itself).

Only the parts of the big item roots that the tools need are stored (see ITEM_PROPS / ITEM_SUBS); XtdGearModels,
XtdGearInfos and CfgPatches are stored completely.
"""
import os
import re

MISSING = object()

# ----------------------------------------------------------------------------------------------- tree


class Cls:
    __slots__ = ("name", "parent", "owner", "props", "subs", "extra", "defined", "addon", "tok", "_base")

    def __init__(self, name, parent, owner, addon):
        self.name = name
        self.parent = parent          # base class name as written, or None
        self.owner = owner            # enclosing class (None for the file root)
        self.props = {}               # lower name -> (name, value)
        self.subs = {}                # lower name -> Cls   (insertion order = config order)
        self.extra = 0                # entries that were parsed but not stored (filtered roots)
        self.defined = False          # False while only forward-declared ("class X;")
        self.addon = addon            # addon whose file first gave the class a body
        self.tok = None               # token of the file that last opened the body (duplicate detection)
        self._base = MISSING

    # -- inheritance
    def base(self):
        b = self._base
        if b is MISSING:
            b = None
            if self.parent is not None:
                key = self.parent.lower()
                scope = self.owner
                guard = 0
                placeholder = None
                while scope is not None and b is None and guard < 64:
                    s, g2 = scope, 0
                    while s is not None and g2 < 64:
                        c = s.subs.get(key)
                        if c is not None and c is not self:
                            if c.defined:
                                b = c
                                break
                            if placeholder is None:
                                placeholder = c
                        s = s.base() if s is not self else None
                        g2 += 1
                    scope = scope.owner
                    guard += 1
                if b is None:
                    b = placeholder   # only forward-declared: an external class we have no body for
            self._base = b
        return b

    def chain(self):
        """self, base, base of base ... (loop-safe)"""
        out, seen, c = [], set(), self
        while c is not None and id(c) not in seen:
            seen.add(id(c))
            out.append(c)
            c = c.base()
        return out

    def get(self, key, default=MISSING):
        """property value with inheritance (config `>>` on a value entry)"""
        key = key.lower()
        for c in self.chain():
            p = c.props.get(key)
            if p is not None:
                return p[1]
        return default

    def sub(self, key):
        """sub class with inheritance (config `>>` on a class entry), None when missing"""
        key = key.lower()
        for c in self.chain():
            s = c.subs.get(key)
            if s is not None and s.defined:
                return s
        return None

    def flat_props(self):
        """lower -> (name, value), inherited ones first, own ones override"""
        out = {}
        for c in reversed(self.chain()):
            for k, v in c.props.items():
                out[k] = v
        return out

    def flat_subs(self):
        out = {}
        for c in reversed(self.chain()):
            for k, v in c.subs.items():
                out[k] = v
        return out

    def count(self):
        """`count config`: direct entries only (not inherited)"""
        return len(self.props) + len(self.subs) + self.extra

    def is_kind_of(self, name):
        name = name.lower()
        return any(c.name.lower() == name for c in self.chain())

    def path(self):
        parts, c = [], self
        while c is not None and c.owner is not None:
            parts.append(c.name)
            c = c.owner
        return " >> ".join(reversed(parts))


def is_num(v):
    return isinstance(v, (int, float)) and not isinstance(v, bool)


_EXPR = re.compile(r"[0-9eE.+\-*/() \t]+\Z")


def get_number(v):
    """getNumber: 0 for a missing entry; a text entry is evaluated by the game (e.g. type = "1 + 4"),
    here plain arithmetic only, anything else counts as 0"""
    if is_num(v):
        return v
    if isinstance(v, str):
        t = v.strip()
        if t and _EXPR.match(t):
            try:
                r = eval(compile(t, "<cfg>", "eval"), {"__builtins__": {}}, {})
                if is_num(r):
                    return int(r) if isinstance(r, float) and r == int(r) else r
            except Exception:
                return 0
    return 0


def get_text(v):
    """getText: "" for a missing entry or an array. ASSUMPTION: a number entry gives its text form."""
    if isinstance(v, str):
        return v
    if is_num(v):
        if isinstance(v, float) and v == int(v):
            return str(int(v))
        return str(v)
    return ""


# ----------------------------------------------------------------------------------------------- preprocessor

_PP_STRIP = re.compile(r'"(?:[^"\n]|"")*"|//[^\n]*|/\*.*?\*/', re.S)
_IDENT = re.compile(r"[A-Za-z_][A-Za-z0-9_]*")
_PP_TOKEN = re.compile(r'"(?:[^"\n]|"")*"|[A-Za-z_][A-Za-z0-9_]*')
_DIRECTIVE = re.compile(r"^[ \t]*#[ \t]*(include|define|undef|ifdef|ifndef|else|endif)\b[ \t]*(.*)$", re.S)


def needs_preprocessor(text):
    return re.search(r"(?m)^[ \t]*#[ \t]*(?:include|define|undef|ifdef|ifndef|else|endif)\b", text) is not None


class Preprocessor:
    """Small Arma-style preprocessor: #include, #define (object and function like, ## and #), #undef,
    #ifdef/#ifndef/#else/#endif, line continuation in directives. Macros are not expanded inside "strings"."""

    def __init__(self, include_roots=None):
        self.macros = {}              # name -> (params or None, body)
        self.include_roots = include_roots or []   # [(prefix lower without leading \, dir)]
        self.missing = []             # unresolved includes
        self.files = []

    def run(self, path):
        out = []
        self._file(path, out, 0)
        return "".join(out)

    def _resolve(self, inc, cur_dir):
        inc_os = inc.replace("\\", os.sep).replace("/", os.sep)
        if not inc.startswith(("\\", "/")):
            p = os.path.join(cur_dir, inc_os)
            if os.path.isfile(p):
                return p
        low = inc.replace("/", "\\").lstrip("\\").lower()
        for prefix, d in self.include_roots:
            if low.startswith(prefix + "\\"):
                p = os.path.join(d, low[len(prefix) + 1:].replace("\\", os.sep))
                if os.path.isfile(p):
                    return p
        return None

    def _file(self, path, out, depth):
        if depth > 32:
            raise RuntimeError("include depth > 32 at " + path)
        self.files.append(path)
        with open(path, encoding="utf-8-sig", errors="replace") as f:
            text = f.read()
        def strip(m):
            t = m.group(0)
            if t[0] == '"':
                return t
            return "\n" * t.count("\n") or " "
        text = _PP_STRIP.sub(strip, text)
        lines = text.split("\n")
        cond = []                     # stack of (parent active, branch taken)
        active = True
        i, n = 0, len(lines)
        cur_dir = os.path.dirname(path)
        while i < n:
            line = lines[i].rstrip("\r")
            i += 1
            if line.lstrip().startswith("#") and _DIRECTIVE.match(line):
                while line.endswith("\\") and i < n:
                    line = line[:-1] + "\n" + lines[i].rstrip("\r")
                    i += 1
                m = _DIRECTIVE.match(line)
                kind, rest = m.group(1), m.group(2).strip()
                if kind == "ifdef" or kind == "ifndef":
                    name = _IDENT.match(rest)
                    hit = bool(name) and (name.group(0) in self.macros)
                    if kind == "ifndef":
                        hit = not hit
                    cond.append((active, hit))
                    active = active and hit
                elif kind == "else":
                    if cond:
                        active = cond[-1][0] and not cond[-1][1]
                elif kind == "endif":
                    if cond:
                        active = cond.pop()[0]
                elif not active:
                    pass
                elif kind == "include":
                    m2 = re.match(r'["<]([^">]+)[">]', rest)
                    if m2:
                        p = self._resolve(m2.group(1), cur_dir)
                        if p is None:
                            self.missing.append((path, m2.group(1)))
                        else:
                            self._file(p, out, depth + 1)
                            out.append("\n")
                elif kind == "define":
                    m2 = re.match(r"([A-Za-z_][A-Za-z0-9_]*)(\(([^)]*)\))?", rest)
                    if m2:
                        params = None
                        if m2.group(2) is not None:
                            params = [a.strip() for a in m2.group(3).split(",")] if m2.group(3).strip() else []
                        body = rest[m2.end():].replace("\n", " ").strip()
                        self.macros[m2.group(1)] = (params, body)
                elif kind == "undef":
                    name = _IDENT.match(rest)
                    if name:
                        self.macros.pop(name.group(0), None)
                continue
            if active:
                out.append(self._expand(line, ()) if self.macros else line)
                out.append("\n")

    def _expand(self, text, busy):
        macros = self.macros
        out, pos = [], 0
        while True:
            m = _PP_TOKEN.search(text, pos)
            if not m:
                out.append(text[pos:])
                break
            out.append(text[pos:m.start()])
            tok = m.group(0)
            pos = m.end()
            if tok[0] == '"' or tok not in macros or tok in busy:
                out.append(tok)
                continue
            params, body = macros[tok]
            if params is None:
                out.append(self._expand(body.replace("##", ""), busy + (tok,)))
                continue
            if pos >= len(text) or text[pos] != "(":
                out.append(tok)
                continue
            # arguments: split on commas at parenthesis depth 0, strings kept whole
            args, depth, j, cur = [], 0, pos + 1, []
            closed = False
            while j < len(text):
                ch = text[j]
                if ch == '"':
                    k = text.find('"', j + 1)
                    k = len(text) - 1 if k < 0 else k
                    cur.append(text[j:k + 1])
                    j = k + 1
                    continue
                if ch == "(":
                    depth += 1
                elif ch == ")":
                    if depth == 0:
                        closed = True
                        break
                    depth -= 1
                elif ch == "," and depth == 0:
                    args.append("".join(cur))
                    cur = []
                    j += 1
                    continue
                cur.append(ch)
                j += 1
            if not closed:
                out.append(tok)
                continue
            args.append("".join(cur))
            pos = j + 1
            args = [a.strip() for a in args]
            amap = dict(zip(params, args))

            def sub(mm):
                t = mm.group(0)
                c0 = t[0]
                if c0 == '"':
                    return t
                if t == "##":
                    return ""
                if c0 == "#":
                    name = t[1:]
                    return '"' + amap[name] + '"' if name in amap else t
                return amap.get(t, t)
            res = _MACRO_BODY.sub(sub, body)
            out.append(self._expand(res, busy + (tok,)))
        return "".join(out)


_MACRO_BODY = re.compile(r'"(?:[^"\n]|"")*"|##|#[A-Za-z_][A-Za-z0-9_]*|[A-Za-z_][A-Za-z0-9_]*')


# ----------------------------------------------------------------------------------------------- parser

_NAME = r"[A-Za-z0-9_]+"
_WS = r"(?:\s+|//[^\n]*|/\*.*?\*/)*"
_STMT = re.compile(
    _WS + r"(?:"
    r"(?P<close>\})\s*;?"
    r"|class\s+(?P<cname>" + _NAME + r")\s*(?::\s*(?P<cparent>" + _NAME + r")\s*)?(?P<copen>\{|;)"
    r"|delete\s+(?P<dname>" + _NAME + r")\s*;"
    r"|(?P<pname>" + _NAME + r")\s*(?P<parr>\[\s*\])?\s*(?P<pop>\+?=)\s*(?:"
    r'"(?P<pstr>(?:[^"]|"")*)"\s*;'
    r"|(?P<pnum>[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?)\s*;"
    r'|\{(?P<pflat>[^{};"/]*(?:"(?:[^"]|"")*"[^{};"/]*)*)\}\s*;'
    r"|(?P<pslow>)"
    r")"
    r"|(?P<semi>;)"
    r"|(?P<eof>\Z)"
    r")", re.S)
_VALUE_SCAN = re.compile(r'"(?:[^"]|"")*"|//[^\n]*|/\*.*?\*/|[{};]', re.S)
_FLAT_ITEM = re.compile(r'\s*(?:"((?:[^"]|"")*)"|([^",]*))\s*(?:,|\Z)', re.S)
_NUM = re.compile(r"[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?\Z")

_RECOVER = re.compile(r"[;}]")

# modes
M_SKIP, M_ROOT, M_FULL, M_ITEMS, M_ITEM, M_SUB = range(6)

ROOT_MODES = {
    "cfgpatches": M_FULL, "xtdgearmodels": M_FULL, "xtdgearinfos": M_FULL,
    "cfgweapons": M_ITEMS, "cfgvehicles": M_ITEMS, "cfgglasses": M_ITEMS,
}
ITEM_PROPS = frozenset("""scope scopearsenal scopehiddenarsenal scopecurator baseweapon displayname picture model
simulation type isbackpack ace_arsenal_hide ace_asitem ace_isunique mass author dlc""".split())
ITEM_SUBS = {"xtdgearinfo": M_FULL, "iteminfo": M_SUB, "weaponslotsinfo": M_SUB, "linkeditems": M_SUB}
SUB_PROPS = frozenset(("type", "mass"))


def _num(s):
    try:
        if re.match(r"[-+]?\d+\Z", s):
            return int(s)
        return float(s)
    except ValueError:
        return s


def _scalar(raw):
    raw = raw.strip()
    if _NUM.match(raw):
        return _num(raw)
    return raw


def _flat_array(inner):
    out = []
    pos, n = 0, len(inner)
    if not inner.strip():
        return out
    while pos < n:
        m = _FLAT_ITEM.match(inner, pos)
        if not m or m.end() == pos:
            break
        if m.group(1) is not None:
            out.append(m.group(1).replace('""', '"'))
        else:
            raw = m.group(2).strip()
            if raw == "" and m.end() >= n and inner[pos:].strip() == "":
                break                 # trailing comma / whitespace
            out.append(_scalar(raw))
        pos = m.end()
    return out


def _general_value(raw):
    """value text (comments already removed) -> str | number | nested list"""
    raw = raw.strip()
    if raw.startswith("{"):
        val, _ = _general_array(raw, 0)
        return val
    if raw.startswith('"'):
        parts = re.findall(r'"((?:[^"]|"")*)"', raw)
        rest = re.sub(r'"(?:[^"]|"")*"', "", raw).strip()
        if rest == "" and len(parts) == 1:
            return parts[0].replace('""', '"')
        return raw
    return _scalar(raw)


_STR = re.compile(r'"(?:[^"]|"")*"')


def _general_array(raw, pos):
    pos += 1
    out, cur, n = [], [], len(raw)

    def item():
        t = "".join(cur).strip()
        cur.clear()
        if not t:
            return
        if t[0] == '"' and _STR.fullmatch(t):
            out.append(t[1:-1].replace('""', '"'))
        else:
            out.append(_scalar(t))

    while pos < n:
        ch = raw[pos]
        if ch == '"':
            m = _STR.match(raw, pos)
            end = m.end() if m else n
            cur.append(raw[pos:end])
            pos = end
        elif ch == "{":
            sub, pos = _general_array(raw, pos)
            out.append(sub)
            cur.clear()
            while pos < n and raw[pos].isspace():
                pos += 1
            if pos < n and raw[pos] == ",":
                pos += 1
        elif ch == "}":
            item()
            return out, pos + 1
        elif ch == ",":
            item()
            pos += 1
        else:
            cur.append(ch)
            pos += 1
    item()
    return out, pos


class ParseStats:
    def __init__(self):
        self.dup_classes = []         # (file, class path)   second definition in one file, ignored
        self.dup_props = []           # (file, class path, prop)
        self.errors = []              # (file, offset, context)
        self.statements = 0


def parse_into(root, text, addon, stats, fname="", tok=None, modes=None):
    """Parse config text and apply it to the tree under `root` (the merged configFile)."""
    if tok is None:
        tok = object()
    root_modes = modes or ROOT_MODES
    match = _STMT.match
    pos, n = 0, len(text)
    # frame: [cls or None, mode, seen-props set or None]
    stack = [[root, M_ROOT, None]]
    cls, mode, seen = stack[-1]
    nst = 0
    while True:
        m = match(text, pos)
        if m is None:
            # not a statement we know: note it, continue behind the next ';' (or at the next '}')
            stats.errors.append((fname, pos, text[pos:pos + 80].strip()))
            m2 = _RECOVER.search(text, pos + 1)
            if not m2:
                break
            pos = m2.end() if m2.group(0) == ";" else m2.start()
            continue
        nst += 1
        lg = m.lastgroup
        if lg == "pstr" or lg == "pnum" or lg == "pflat" or lg == "pslow":
            if lg == "pslow":
                # general value: find the terminating ';' at brace depth 0, outside strings and comments
                p = m.end()
                depth, parts, last = 0, [], p
                while True:
                    m2 = _VALUE_SCAN.search(text, p)
                    if not m2:
                        p = n
                        parts.append(text[last:p])
                        break
                    t = m2.group(0)
                    c0 = t[0]
                    if c0 == "/":
                        parts.append(text[last:m2.start()])
                        last = m2.end()
                    elif c0 == "{":
                        depth += 1
                    elif c0 == "}":
                        if depth == 0:
                            # missing ';' before the end of the class
                            parts.append(text[last:m2.start()])
                            last = None
                            p = m2.start()
                            break
                        depth -= 1
                    elif c0 == ";" and depth == 0:
                        parts.append(text[last:m2.start()])
                        last = None
                        p = m2.end()
                        break
                    p = m2.end()
                pos = p
                rawval = "".join(parts)
            else:
                pos = m.end()
                rawval = None
            if cls is None:
                continue
            name = m.group("pname")
            key = name.lower()
            if mode == M_ITEM:
                if key not in ITEM_PROPS:
                    cls.extra += 1
                    continue
            elif mode == M_SUB:
                if key not in SUB_PROPS:
                    cls.extra += 1
                    continue
            elif mode != M_FULL:
                continue
            if key in seen:
                stats.dup_props.append((fname, cls.path(), name))
                continue
            seen.add(key)
            if lg == "pstr":
                v = m.group("pstr")
                if '""' in v:
                    v = v.replace('""', '"')
            elif lg == "pnum":
                v = _num(m.group("pnum"))
            elif lg == "pflat":
                v = _flat_array(m.group("pflat"))
            else:
                v = _general_value(rawval)
            if m.group("pop") == "+=" and isinstance(v, list):
                old = cls.get(key, None)
                if isinstance(old, list):
                    v = list(old) + v
            old = cls.props.get(key)
            cls.props[key] = (old[0] if old else name, v)
            continue
        pos = m.end()
        if lg == "copen":
            name = m.group("cname")
            body = m.group("copen") == "{"
            parent = m.group("cparent")
            if cls is None:
                if body:
                    stack.append([None, M_SKIP, None])
                    cls, mode, seen = None, M_SKIP, None
                continue
            key = name.lower()
            if mode == M_ROOT:
                cm = root_modes.get(key, M_SKIP)
            elif mode == M_FULL:
                cm = M_FULL
            elif mode == M_ITEMS:
                cm = M_ITEM
            elif mode == M_ITEM:
                cm = ITEM_SUBS.get(key, M_SKIP)
            else:
                cm = M_SKIP
            if cm == M_SKIP:
                if mode != M_ROOT:
                    cls.extra += 1
                if body:
                    stack.append([None, M_SKIP, None])
                    cls, mode, seen = None, M_SKIP, None
                continue
            c = cls.subs.get(key)
            if c is None:
                c = Cls(name, parent, cls, addon)
                cls.subs[key] = c
            if not body:
                continue
            if c.tok is tok:
                stats.dup_classes.append((fname, c.path()))
                stack.append([None, M_SKIP, None])
                cls, mode, seen = None, M_SKIP, None
                continue
            c.tok = tok
            if not c.defined:
                c.defined = True
                c.addon = addon
                c.name = name
                c.parent = parent
            elif parent is not None and (c.parent is None or c.parent.lower() != parent.lower()):
                c.parent = parent     # "Updating base class": the later addon wins
            stack.append([c, cm, set()])
            cls, mode, seen = c, cm, stack[-1][2]
            continue
        if lg == "close":
            if len(stack) > 1:
                stack.pop()
                cls, mode, seen = stack[-1]
            else:
                stats.errors.append((fname, pos, "unbalanced }"))
            continue
        if lg == "dname":
            if cls is not None and mode != M_ROOT:
                cls.subs.pop(m.group("dname").lower(), None)
            continue
        if lg == "eof":
            break
        # "semi": a stray ';'
    if len(stack) != 1:
        stats.errors.append((fname, n, "unclosed classes: %d" % (len(stack) - 1)))
    stats.statements += nst


def read_config_text(path, include_roots=None):
    """config text of a file, preprocessed when it has directives. Returns (text, preprocessor or None)."""
    with open(path, encoding="utf-8-sig", errors="replace") as f:
        text = f.read()
    if needs_preprocessor(text):
        pp = Preprocessor(include_roots)
        return pp.run(path), pp
    return text, None


# ----------------------------------------------------------------------------------------------- addons

class Addon:
    def __init__(self, name, path, group):
        self.name = name              # display name (pbo / folder)
        self.path = path              # config.cpp
        self.group = group            # dataset group it belongs to
        self.patches = []             # CfgPatches class names (lower)
        self.requires = []            # requiredAddons (lower)


_PATCH_RE = re.compile(r"class\s+CfgPatches\s*\{", re.I)


def scan_patches(addon, text):
    """CfgPatches names and requiredAddons of one config (cheap pre-scan for the load order)."""
    tmp = Cls("", None, None, addon.name)
    st = ParseStats()
    m = _PATCH_RE.search(text)
    if not m:
        return
    # CfgPatches is small and normally first: parse only up to the matching close brace
    depth, p = 0, m.end() - 1
    scan = re.compile(r'"(?:[^"]|"")*"|//[^\n]*|/\*.*?\*/|[{}]', re.S)
    end = len(text)
    while True:
        m2 = scan.search(text, p)
        if not m2:
            break
        t = m2.group(0)
        if t == "{":
            depth += 1
        elif t == "}":
            depth -= 1
            if depth == 0:
                end = m2.end()
                break
        p = m2.end()
    parse_into(tmp, text[m.start():end] + ";", addon.name, st, addon.path)
    cp = tmp.subs.get("cfgpatches")
    if cp:
        for k, c in cp.subs.items():
            addon.patches.append(k)
            req = c.props.get("requiredaddons")
            if req and isinstance(req[1], list):
                addon.requires.extend(str(x).lower() for x in req[1])


def load_order(addons):
    """Stable order: requiredAddons first, ties by position in `addons` (callers pass them sorted by name)."""
    by_patch = {}
    for a in addons:
        for p in a.patches:
            by_patch.setdefault(p, a)
    done, order, state = set(), [], {}

    def visit(a):
        st = state.get(id(a))
        if st == 2:
            return
        if st == 1:
            return                    # dependency loop: keep first-seen order
        state[id(a)] = 1
        for r in a.requires:
            b = by_patch.get(r)
            if b is not None and b is not a:
                visit(b)
        state[id(a)] = 2
        order.append(a)
    for a in addons:
        visit(a)
    return order
