#!/usr/bin/env python3
"""Offline check of the auto-detection (addons/core/functions/fn_autoBuild.sqf) against real configs.

    python -X utf8 -I tools/verify/auto_check.py [--groups base bwsk_weapons ...] [--strict] [--compare] [--out FILE]

Ports the detection rules to Python, runs them over the parsed configs and prints
  - the families found, per group of addons,
  - near misses: classes that look like colour variants of each other (same display name up to a
    trailing "(...)" part, or same class name up to one "_" token) but were not put together, with the reason.
Keep the rules here in step with fn_autoBuild.sqf (the SQF is the product, this is the measuring tool).
"""
import os
import re
import sys
from collections import Counter, defaultdict

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cfg                                                      # noqa: E402
import dataset as D                                             # noqa: E402
from cfg import MISSING, get_number, get_text                   # noqa: E402

REPO = D.REPO
ROOTS = ["CfgWeapons", "CfgVehicles", "CfgGlasses"]


def tokens_from_mod():
    """CfgAxrTokens of the mod: lower token -> label (string keys are left as they are)"""
    text = open(os.path.join(REPO, "addons", "core", "config.cpp"), encoding="utf-8").read()
    out = {}
    for m in re.finditer(r'TOKENL\((\w+),"([^"]*)"\)', text):
        out[m.group(1).lower()] = m.group(2)
    for m in re.finditer(r'TOKEN\((\w+)\)', text):
        out.setdefault(m.group(1).lower(), m.group(1))
    return out


def stringtables(folders):
    """key (lower, without STR_ prefix handling) -> text; German first, then Original / English"""
    out = {}
    for folder in folders:
        for dp, dn, fn in os.walk(folder):
            for f in fn:
                if f.lower() != "stringtable.xml":
                    continue
                try:
                    text = open(os.path.join(dp, f), encoding="utf-8", errors="replace").read()
                except OSError:
                    continue
                for m in re.finditer(r'<Key\s+ID="([^"]+)"\s*>(.*?)</Key>', text, re.S):
                    body = m.group(2)
                    val = None
                    for tag in ("Original", "English", "German"):
                        t = re.search(r"<%s>(.*?)</%s>" % (tag, tag), body, re.S)
                        if t:
                            val = t.group(1)
                            break
                    if val is not None:
                        out[m.group(1).lower()] = (val.replace("&amp;", "&").replace("&quot;", '"')
                                                   .replace("&lt;", "<").replace("&gt;", ">"))
    return out


def text_of(c, key, strings):
    v = c.get(key)
    if v is MISSING:
        return ""
    s = get_text(v)
    if s.startswith("$"):
        return strings.get(s[1:].lower(), s)
    return s


def num(c, key):
    v = c.get(key) if c is not None else MISSING
    return 0 if v is MISSING else get_number(v)


def txt(c, key):
    v = c.get(key) if c is not None else MISSING
    return "" if v is MISSING else get_text(v)


def arr(c, key):
    v = c.get(key) if c is not None else MISSING
    return v if isinstance(v, list) else []


def identity(root, c, vehicles, strict_model):
    """What must be equal for two classes to count as the same item (fn_autoBuild.sqf: _fnc_identity).
    strict_model: the rule before 2026-12-14, which also wanted the same model file."""
    info = c.sub("ItemInfo")
    parts = [num(c, "type")]
    if root == "CfgWeapons":
        wsi = c.sub("WeaponSlotsInfo")
        parts += [num(info, "type"), txt(info, "containerClass").lower(),
                  str(arr(c, "magazines")).lower(), str(arr(c, "muzzles")).lower(), num(info, "armor")]
    if root == "CfgVehicles":
        parts += [num(c, "maximumLoad"), txt(c, "vehicleClass").lower()]
    if strict_model:
        parts += [txt(c, "model").lower(), num(c, "mass")]
        if root == "CfgWeapons":
            parts += [num(info, "mass"), num(wsi, "mass")]
            parts.append(txt(info, "uniformModel").lower())
            b = info.base() if info is not None else None
            parts.append(b.name.lower() if b is not None else "")
            uc = txt(info, "uniformClass")
            if uc:
                u = vehicles.sub(uc) if vehicles is not None else None
                parts.append(txt(u, "model").lower() if u is not None else "")
    return str(parts)


_CAMEL = re.compile(r"^(.+[a-z0-9])([A-Z][A-Z0-9]*[a-z0-9]*)$")


def name_parts(name, tokens, camel=True):
    """class name -> lower-case tokens; "ChalkRed" gives chalk, red when red is a variant word"""
    out = []
    for part in name.split("_"):
        m = _CAMEL.match(part) if camel and part != part.lower() else None
        if m and len(m.group(1)) >= 2 and m.group(2).lower() in tokens:
            out += [m.group(1).lower(), m.group(2).lower()]
        else:
            out.append(part.lower())
    if len(out) > 2 and out[0] == "ace":
        del out[0]
    return out


def detect(L, tokens, strings, strict_model=True, camel=True):
    """-> families: list of dict(root, key, label, members=[(class, token, addon group)]), candidates per root"""
    families = []
    cand_all = {}
    vehicles = L.root.sub("CfgVehicles")
    infos_root = L.root.sub("XtdGearInfos")
    for root in ROOTS:
        rc = L.root.sub(root)
        if rc is None:
            continue
        ri = infos_root.sub(root) if infos_root is not None else None
        cands = []
        by_name = {}
        for lc, c in rc.subs.items():
            if not c.defined or num(c, "scope") != 2:
                continue
            if c.sub("XtdGearInfo") is not None or (ri is not None and ri.sub(lc) is not None):
                continue
            if root == "CfgVehicles" and num(c, "isBackpack") != 1:
                continue
            v = c.get("scopeArsenal")
            if v is not MISSING and cfg.is_num(v) and get_number(v) != 2:
                continue
            v = c.get("axr_autoDetect")
            if v is not MISSING and cfg.is_num(v) and get_number(v) == 0:
                continue
            if num(c, "axr_noGroup") == 1:
                continue
            parts = name_parts(c.name, tokens, camel and not strict_model)
            by_name.setdefault("_".join(parts), len(cands))
            cands.append((c.name, parts, c, len(cands)))
        cand_all[root] = cands

        buckets = {}
        for name, parts, c, ci in cands:
            for p in range(1, len(parts)):
                if parts[p] in tokens:
                    pattern = list(parts)
                    token = pattern[p]
                    pattern[p] = "*"
                    key = "_".join(pattern)
                    b = buckets.setdefault(key, (p, []))
                    b[1].append((ci, token))
                    if len(b[1]) == 1:
                        del pattern[p]
                        base = by_name.get("_".join(pattern))
                        if base is not None:
                            b[1].append((base, ""))
        found = []
        for key, (pos, members) in buckets.items():
            if len(members) < 2:
                continue
            by_id = {}
            for ci, token in members:
                c = cands[ci][2]
                if root == "CfgWeapons" and not D.is_valid_cfg_weapon(c):
                    continue
                ident = identity(root, c, vehicles, strict_model)
                g = by_id.setdefault(ident, ({}, []))
                if token not in g[0]:
                    g[0][token] = True
                    g[1].append((ci, token))
            for ident, (_, lst) in by_id.items():
                if len(lst) >= 2:
                    found.append((-len(lst), -pos, key + "~" + ident, lst))
        found.sort(key=lambda f: (f[0], f[1], f[2]))
        taken = set()
        for _, _, key, lst in found:
            free = sorted(m for m in lst if m[0] not in taken)
            if len(free) < 2:
                continue
            for ci, _t in free:
                taken.add(ci)
            names = [text_of(cands[ci][2], "displayName", strings) for ci, _t in free]
            label = family_label(names)
            families.append({
                "root": root, "key": key.split("~")[0], "label": label,
                "members": [(cands[ci][0], t, names[i], L.group_of.get(cands[ci][2].addon, "?")) for i, (ci, t) in enumerate(free)],
            })
    return families, cand_all


_SEP = r"[\s\(\)\[\]\-,:/+|]"
_WORD = r"[^\s\(\)\[\]\-,:/+|]"


def family_label(names):
    """what the display names have in common at the start, cut back to whole words and closed brackets"""
    label = os.path.commonprefix(names)
    n = len(label)
    if n and not re.fullmatch(_SEP, label[-1]) and any(len(x) > n and not re.fullmatch(_SEP, x[n]) for x in names):
        label = re.sub(_WORD + "+$", "", label)
    label = re.sub(_SEP + "+$", "", label)
    label = re.sub(r"[\(\[][^\)\]]*$", "", label)
    label = re.sub(_SEP + "+$", "", label)
    return label if len(label) >= 3 else names[0]


_PAREN = re.compile(r"\s*[\(\[][^\(\)\[\]]*[\)\]]\s*$")


def near_misses(L, families, cand_all, tokens, strings, groups):
    """clusters of candidates outside every family that share a display-name stem or a class-name pattern"""
    in_family = {(f["root"], m[0].lower()) for f in families for m in f["members"]}
    out = []
    unknown = Counter()
    for root, cands in cand_all.items():
        free = [(n, p, c) for n, p, c, _ in cands if (root, n.lower()) not in in_family
                and L.group_of.get(c.addon, "?") in groups]
        # A: same display name once a trailing "(...)" is cut off
        by_stem = defaultdict(list)
        for n, p, c in free:
            if root == "CfgWeapons" and not D.is_valid_cfg_weapon(c):
                continue
            dn = text_of(c, "displayName", strings)
            stem = _PAREN.sub("", dn)
            if stem != dn and len(stem) >= 3:
                by_stem[stem.lower()].append((n, dn, c))
        for stem, lst in sorted(by_stem.items()):
            if len(lst) >= 2:
                out.append((root, "name", stem, lst))
        # B: class names equal except one token, token not a known word
        by_pat = defaultdict(list)
        for n, p, c in free:
            for i in range(1, len(p)):
                q = list(p)
                q[i] = "*"
                by_pat["_".join(q)].append((n, p[i], c))
        for pat, lst in by_pat.items():
            if len(lst) >= 2:
                for n, t, c in lst:
                    if t not in tokens:
                        unknown[t] += 1
    return out, unknown


def main(argv):
    groups = ["base", "bwsk_weapons"]
    out_path = None
    strict = False
    i = 0
    while i < len(argv):
        a = argv[i]
        if a == "--groups":
            groups = []
            i += 1
            while i < len(argv) and not argv[i].startswith("--"):
                groups.append(argv[i])
                i += 1
            continue
        if a == "--out":
            out_path = argv[i + 1]
            i += 1
        if a == "--strict":
            strict = True
        i += 1
    lists = []
    folders = []
    if "base" in groups:
        lists.append(D.base_addons())
    for g in groups:
        if g in D.BWSK:
            lists.append(D.bwsk_addons(g))
            folders.append(os.path.join(D.BWSK[g], "addons"))
    L = D.load(lists)
    strings = stringtables(folders)
    tokens = tokens_from_mod()
    families, cand_all = detect(L, tokens, strings, strict_model=strict)
    lines = []
    w = lines.append
    w("auto-detection, %s; groups: %s" % ("old rule (same model file)" if strict else "current rule", " ".join(groups)))
    for root, cands in cand_all.items():
        per = Counter(L.group_of.get(c.addon, "?") for _, _, c, _ in cands)
        w("  %s: %d candidates %s" % (root, len(cands), dict(per)))
    per_group = Counter()
    for f in families:
        gs = {m[3] for m in f["members"]}
        for g in gs:
            per_group[g] += 1
    w("families: %d  %s" % (len(families), dict(per_group)))
    for g in groups:
        if g == "base":
            continue
        w("")
        w("== families with classes of %s" % g)
        for f in families:
            if any(m[3] == g for m in f["members"]):
                w("  %-11s %-34s %s" % (f["root"], f["key"], f["label"]))
                for m in f["members"]:
                    w("      %-44s %-8s %s" % (m[0], m[1] or "(base)", m[2]))
    if "--compare" in argv:
        strict_f, _ = detect(L, tokens, strings, strict_model=strict, camel=False)
        known = {tuple(sorted(m[0] for m in f["members"])) for f in strict_f}
        w("")
        w("== families that only splitting at a capitalised variant word finds (ACE_ChalkRed)")
        for f in families:
            if tuple(sorted(m[0] for m in f["members"])) not in known:
                w("  %-11s %-34s %s" % (f["root"], f["key"], f["label"]))
                for m in f["members"]:
                    w("      %-44s %-8s %s" % (m[0], m[1] or "(base)", m[2]))
    own = groups if "--near-base" in argv else ([g for g in groups if g != "base"] or groups)
    misses, unknown = near_misses(L, families, cand_all, tokens, strings, own)
    w("")
    w("== near misses (same display name up to a trailing bracket, not grouped): %d" % len(misses))
    vehicles = L.root.sub("CfgVehicles")
    for root, kind, stem, lst in misses:
        w("  %-11s %s" % (root, stem))
        for n, dn, c in lst:
            w("      %-44s %-40s model=%s mass=%s/%s" % (
                n, dn, txt(c, "model").lower()[-38:], num(c, "mass"), num(c.sub("ItemInfo"), "mass")))
    w("")
    w("== tokens that are not known words but distinguish classes with otherwise equal names (top 60)")
    for t, n in unknown.most_common(60):
        w("  %-20s %d" % (t, n))
    text = "\n".join(lines) + "\n"
    if out_path:
        with open(out_path, "w", encoding="utf-8", newline="\n") as fh:
            fh.write(text)
        print("written: %s (%d lines)" % (out_path, len(lines)))
    else:
        sys.stdout.write(text)


if __name__ == "__main__":
    main(sys.argv[1:])
