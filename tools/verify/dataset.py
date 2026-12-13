#!/usr/bin/env python3
"""Build and cache the normalized datasets for the offline oracle.

    python -X utf8 -I tools/verify/dataset.py [--rebuild] [NAME ...]

Datasets: acex_core, compat_rhs, compat_acebi, compat_usp, bwsk_weapons, bwsk_gear, bwsk_vehicles.
They are cached as pickles in local/datasets/. See README.md for the shape and the assumptions.
Nothing here looks at the mod under test (addons/, docs/).
"""
import glob
import os
import pickle
import subprocess
import sys
import time
import zlib
from collections import Counter

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cfg                                                      # noqa: E402
from cfg import MISSING, get_number, get_text, is_num            # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
LOCAL = os.path.join(REPO, "local")
UNPACKED = os.path.join(LOCAL, "unpacked")
CACHE = os.path.join(LOCAL, "datasets")

ENV = os.environ.get
HOME = os.path.expanduser("~")
DEBIN_DIR = ENV("VERIFY_DEBIN_DIR", os.path.join(HOME, "Desktop", "Arma stuff", "debin (neu)"))
ARMA_DIR = ENV("VERIFY_ARMA_DIR", r"C:\SteamLibrary\steamapps\common\Arma 3")
WORKSHOP = os.path.join(ARMA_DIR, "!Workshop")
BWSK = {
    "bwsk_weapons": ENV("VERIFY_BWSK_WEAPONS", os.path.join(HOME, "GitHub Repos", "Bundeswehr-Spezialkraefte")),
    "bwsk_gear": ENV("VERIFY_BWSK_GEAR", os.path.join(HOME, "GitHub Repos", "Bundeswehr-Spezialkraefte-gear")),
    "bwsk_vehicles": ENV("VERIFY_BWSK_VEHICLES", os.path.join(HOME, "GitHub Repos", "Bundeswehr-Spezialkraefte-vehicles")),
}
COMPAT_PBOS = {
    "compat_rhs": os.path.join(WORKSHOP, "@ACE3 Arsenal Extended - RHS All-in-One", "addons", "aceax_compat_rhs.pbo"),
    "compat_acebi": os.path.join(WORKSHOP, "@ACE3 Arsenal Extended - Vanilla (and ACE)", "addons", "aceax_compat_acebi.pbo"),
    "compat_usp": os.path.join(WORKSHOP, "@ACE3 Arsenal Extended for USP AIO - UPDATED", "addons", "aceax_compat_usp.pbo"),
}
BASE_SOURCES = {                       # config-only extracts used ONLY to resolve inherited values of BWSK classes
    "a3dta": os.path.join(ARMA_DIR, "Dta"),      # bin.pbo: the engine's own config (Default, RifleCore, ...)
    "a3": os.path.join(ARMA_DIR, "Addons"),
    "cba": os.path.join(WORKSHOP, "@CBA_A3", "addons"),
    "ace": os.path.join(WORKSHOP, "@ace", "addons"),
}
CORE_GLOB = os.path.join(REPO, "reference", "sources", "acex", "aceax_*", "*", "source", "aceax_*", "config.cpp")

ALL = ["acex_core", "compat_rhs", "compat_acebi", "compat_usp", "bwsk_weapons", "bwsk_gear", "bwsk_vehicles"]
ROOTS = ["CfgWeapons", "CfgVehicles", "CfgGlasses"]
VALUE_KEYS = ["label", "image", "icon", "description", "changeingame", "itemingame", "changedelay", "actionLabel", "faction"]
_VALUE_KEYS_L = {k.lower(): k for k in VALUE_KEYS}

# ACE 3.21.4 addons/main/script_macros.hpp
TYPE_WEAPON_PRIMARY, TYPE_WEAPON_HANDGUN, TYPE_WEAPON_SECONDARY, TYPE_BINOCULAR_AND_NVG = 1, 2, 4, 4096
TYPE_MUZZLE, TYPE_OPTICS, TYPE_FLASHLIGHT, TYPE_BIPOD = 101, 201, 301, 302
TYPE_FIRST_AID_KIT, TYPE_MEDIKIT, TYPE_TOOLKIT = 401, 619, 620
TYPE_HEADGEAR, TYPE_VEST, TYPE_UNIFORM, TYPE_UAV_TERMINAL = 605, 701, 801, 621


# ----------------------------------------------------------------------------------------------- unpacking

def _node():
    exe = os.path.join(DEBIN_DIR, "node.exe")
    return exe if os.path.isfile(exe) else "node"


def _extract(out_dir, sources, text=False):
    cmd = [_node(), os.path.join(HERE, "extract_configs.mjs"), DEBIN_DIR, out_dir] + list(sources)
    if text:
        cmd.append("--text")
    r = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", errors="replace")
    tail = (r.stdout or "").strip().splitlines()[-1:] or [""]
    print("  extract -> %s: %s" % (os.path.relpath(out_dir, REPO), tail[0]))
    if r.returncode not in (0, 1):
        raise RuntimeError("extract_configs.mjs failed:\n" + (r.stderr or r.stdout))


def ensure_unpacked(names):
    """Unpack / de-rapify what the requested datasets need into local/unpacked (config files only)."""
    missing = []
    for name, pbo in COMPAT_PBOS.items():
        if name in names and not os.path.isfile(os.path.join(UNPACKED, "compat", os.path.basename(pbo)[:-4], "config.cpp")):
            if os.path.isfile(pbo):
                _extract(os.path.join(UNPACKED, "compat"), [pbo], text=True)
            else:
                missing.append(pbo)
    if any(n.startswith("bwsk_") for n in names):
        for key, src in BASE_SOURCES.items():
            if not os.path.isdir(os.path.join(UNPACKED, key)):
                if os.path.isdir(src):
                    _extract(os.path.join(UNPACKED, key), [src])
                else:
                    missing.append(src)
    return missing


# ----------------------------------------------------------------------------------------------- loading

class Loaded:
    def __init__(self):
        self.root = cfg.Cls("", None, None, "")
        self.stats = cfg.ParseStats()
        self.addons = []              # in load order
        self.group_of = {}            # addon name -> group
        self.missing_includes = []
        self.notes = []
        self.seconds = 0.0
        self.bytes = 0


def _addon(name, path, group):
    return cfg.Addon(name, path, group)


def _find_configs(folder):
    out = []
    for dp, dn, fn in os.walk(folder):
        low = {f.lower(): f for f in fn}
        if "config.cpp" in low:
            out.append(os.path.join(dp, low["config.cpp"]))
        elif "config.bin" in low:
            out.append(os.path.join(dp, low["config.bin"]))
    return sorted(out, key=lambda p: p.lower())


def _derap(path):
    """config.bin without a config.cpp next to it -> text in local/unpacked/derap (via debin's rap.mjs)"""
    dst = os.path.join(UNPACKED, "derap", "%08x" % (zlib.crc32(os.path.abspath(path).lower().encode("utf-8")) & 0xffffffff), "config.cpp")
    if not os.path.isfile(dst) or os.path.getmtime(dst) < os.path.getmtime(path):
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        js = ("import fs from 'fs'; import {pathToFileURL} from 'url'; import path from 'path';"
              "const [d,i,o]=process.argv.slice(2); const {derapify}=await import(pathToFileURL(path.join(d,'rap.mjs')).href);"
              "fs.writeFileSync(o, derapify(fs.readFileSync(i)));")
        subprocess.run([_node(), "--input-type=module", "-e", js, DEBIN_DIR, path, dst], check=True)
    return dst


def core_addons():
    out = []
    for p in sorted(glob.glob(CORE_GLOB)):
        out.append(_addon("acex/" + os.path.basename(os.path.dirname(p)), p, "acex_core"))
    return out


def compat_addons(name):
    pbo = COMPAT_PBOS[name]
    p = os.path.join(UNPACKED, "compat", os.path.basename(pbo)[:-4], "config.cpp")
    return [_addon(name, p, name)] if os.path.isfile(p) else []


def base_addons():
    out = []
    for key in BASE_SOURCES:
        for p in _find_configs(os.path.join(UNPACKED, key)):
            rel = os.path.relpath(os.path.dirname(p), UNPACKED).replace(os.sep, "/")
            out.append(_addon(rel, p, "base"))
    return out


def bwsk_addons(group):
    out = []
    folder = os.path.join(BWSK[group], "addons")
    for p in _find_configs(folder):
        rel = os.path.relpath(os.path.dirname(p), folder).replace(os.sep, "/")
        if p.lower().endswith(".bin"):
            p = _derap(p)             # only a config.bin in that folder
        out.append(_addon(group + "/" + rel, p, group))
    return out


def load(addon_lists, verbose=True):
    """Parse the addons (lists are concatenated, each list sorted by its requiredAddons) into one merged tree."""
    L = Loaded()
    t0 = time.time()
    texts = {}
    order = []
    for addons in addon_lists:
        for a in addons:
            text, pp = cfg.read_config_text(a.path)
            if pp is not None:
                L.missing_includes.extend(pp.missing)
            texts[id(a)] = text
            L.bytes += len(text)
            cfg.scan_patches(a, text)
        order.extend(cfg.load_order(addons))
    # a later list may be required by an earlier one only by mistake; keep list order as the outer order
    for a in order:
        tok = object()
        cfg.parse_into(L.root, texts.pop(id(a)), a.name, L.stats, a.path, tok)
        L.addons.append(a)
        L.group_of[a.name] = a.group
    L.seconds = time.time() - t0
    if verbose:
        print("  parsed %d addons, %.1f MB, %d statements in %.1f s (%d parse errors, %d duplicate classes, %d duplicate properties)" % (
            len(order), L.bytes / 1e6, L.stats.statements, L.seconds, len(L.stats.errors), len(L.stats.dup_classes), len(L.stats.dup_props)))
    return L


# ----------------------------------------------------------------------------------------------- ACE / ACEX class predicates

def class_filter(c):
    """ACEX helpers.hpp:1 CLASS_FILTER: scope == 2 && (!isNumber scopeArsenal || scopeArsenal == 2)"""
    if c is None:
        return False
    if get_number(c.get("scope", 0)) != 2:
        return False
    sa = c.get("scopeArsenal", MISSING)
    return (not is_num(sa)) or sa == 2


def _not_class_filter_as_written(c):
    """`!CLASS_FILTER(_config)` as the macro expands (isValidCfgWeapon.sqf:17): the `!` binds only to the first
    bracket: (!(scope == 2)) && (!isNumber scopeArsenal || scopeArsenal == 2)."""
    scope = get_number(c.get("scope", 0)) if c is not None else 0
    sa = c.get("scopeArsenal", MISSING) if c is not None else MISSING
    return (scope != 2) and ((not is_num(sa)) or sa == 2)


def _linked_count(c):
    li = c.sub("LinkedItems") if c is not None else None
    return li.count() if li is not None else 0


def is_valid_cfg_weapon(c):
    """ACEX gearinfo fnc_isValidCfgWeapon.sqf (whole file)"""
    result = True
    if c.sub("WeaponSlotsInfo") is not None and _linked_count(c) != 0:           # :7
        bw = c.get("baseWeapon", MISSING)
        if isinstance(bw, str):                                                     # :8 isText
            if bw.lower() != c.name.lower():                                        # :10 string != is case-insensitive
                result = False
        else:
            cur, guard = c, 0
            while cur is not None and cur.defined and guard < 64:                   # :15 isClass _config
                cur = cur.base()                                                    # :16 inheritsFrom
                if cur is not None and not cur.defined:
                    cur = None                                                      # external class without a body: configNull
                if _not_class_filter_as_written(cur):                               # :17
                    break
                if _linked_count(cur) == 0:                                         # :18
                    result = False
                    break
                guard += 1
    return result


def ace_filter(c):
    """ACE fnc_scanConfig.sqf:32-34 _filterFunction"""
    sa = c.get("scopeArsenal", MISSING)
    scope = get_number(c.get("scope", 0))
    ok = (sa == 2 and scope > 0) if is_num(sa) else (scope == 2)
    return ok and get_number(c.get("ace_arsenal_hide", 0)) != 1


def ace_is_misc_item(c, weapons, is_weapon_class=True):
    """ACE fnc_isMiscItem.sqf:34-51 (not a magazine)"""
    as_item = get_number(c.get("ACE_asItem", 0))
    if as_item == 2:
        return 2
    wc = c if is_weapon_class else (weapons.subs.get(c.name.lower()) if weapons is not None else None)
    if wc is not None and wc.defined and wc.is_kind_of("CBA_MiscItem"):
        return 1
    ii = c.sub("ItemInfo")
    item_type = get_number(ii.get("type", 0)) if ii is not None else 0
    if item_type in (TYPE_FIRST_AID_KIT, TYPE_MEDIKIT, TYPE_TOOLKIT):
        return 1
    if item_type in (TYPE_MUZZLE, TYPE_OPTICS, TYPE_FLASHLIGHT, TYPE_BIPOD):
        return 1 if (as_item > 0 or get_number(c.get("ACE_isUnique", 0)) == 1) else 0
    if wc is not None and wc.defined and get_text(wc.get("simulation", "")).lower() == "itemminedetector":
        return 1
    return 0


def ace_base_weapon(name, weapons):
    """ACE fnc_baseWeapon.sqf:23-52"""
    c = weapons.subs.get(name.lower())
    if c is None or not c.defined:
        return name
    base = weapons.subs.get(get_text(c.get("baseWeapon", "")).lower())
    if base is not None and base.defined:
        return base.name
    result, cur, guard = name, c, 0
    while cur is not None and cur.defined and guard < 64:
        sa = cur.get("scopeArsenal", MISSING)
        if not (get_number(cur.get("scope", 0)) > 0 and ((sa == 2) if is_num(sa) else True)
                and get_number(cur.get("ace_arsenal_hide", 0)) != 1):
            break
        if _linked_count(cur) == 0:
            result = cur.name
            break
        cur = cur.base()
        guard += 1
    return result


def ace_listed_names(L):
    """Names ACE 3.21.4 scanConfig puts into the tabs ACEX handles (aceax_arsenal XEH_preInit.sqf:10-21).
    Returns {root: {name: tab}}. Weapons and binoculars are inserted under their baseWeapon name."""
    out = {r: {} for r in ROOTS}
    weapons = L.root.subs.get("cfgweapons")
    if weapons is not None:
        for c in weapons.subs.values():
            if not c.defined or not ace_filter(c):
                continue
            sim = get_text(c.get("simulation", "")).lower()
            ii = c.sub("ItemInfo")
            has_ii = ii is not None
            ii_type = get_number(ii.get("type", 0)) if has_ii else 0
            misc = ace_is_misc_item(c, weapons)
            wtype = get_number(c.get("type", 0))
            if misc == 2:                                                            # scanConfig:58
                continue
            if has_ii and misc == 0 and ii_type in (TYPE_OPTICS, TYPE_FLASHLIGHT, TYPE_MUZZLE, TYPE_BIPOD):   # :63
                continue
            if ii_type == TYPE_HEADGEAR:                                             # :72
                out["CfgWeapons"].setdefault(c.name, "Headgear")
            elif ii_type == TYPE_UNIFORM:                                            # :76
                out["CfgWeapons"].setdefault(c.name, "Uniform")
            elif ii_type == TYPE_VEST:                                               # :80
                out["CfgWeapons"].setdefault(c.name, "Vest")
            elif sim == "nvgoggles":                                                 # :84
                out["CfgWeapons"].setdefault(c.name, "Nvg")
            elif sim == "binocular" or (sim == "weapon" and wtype == TYPE_BINOCULAR_AND_NVG):   # :88
                out["CfgWeapons"].setdefault(ace_base_weapon(c.name, weapons), "Binoculars")
            elif sim in ("itemmap", "itemcompass", "itemradio", "itemwatch", "itemgps") or ii_type == TYPE_UAV_TERMINAL:  # :95-115
                continue
            elif c.sub("WeaponSlotsInfo") is not None and wtype != TYPE_BINOCULAR_AND_NVG:      # :118
                tab = {TYPE_WEAPON_PRIMARY: "PrimaryWeapon", TYPE_WEAPON_HANDGUN: "Handgun",
                       TYPE_WEAPON_SECONDARY: "SecondaryWeapon"}.get(wtype)
                if tab:
                    out["CfgWeapons"].setdefault(ace_base_weapon(c.name, weapons), tab)
    vehicles = L.root.subs.get("cfgvehicles")
    if vehicles is not None:
        for c in vehicles.subs.values():
            if c.defined and ace_filter(c) and get_number(c.get("isBackpack", 0)) == 1:   # :202-206
                out["CfgVehicles"].setdefault(c.name, "Backpack")
    glasses = L.root.subs.get("cfgglasses")
    if glasses is not None:
        for c in glasses.subs.values():
            if c.defined and ace_filter(c) and ace_is_misc_item(c, weapons, False) == 0:   # :209-216
                out["CfgGlasses"].setdefault(c.name, "Goggles")
    return out


# ----------------------------------------------------------------------------------------------- normalizing

def _info(c, odd=None):
    """XtdGearInfo / XtdGearInfos entry -> {"model", "values", "modelIsText"} (values: every other scalar, as getText gives it)"""
    fp = c.flat_props()
    m = fp.get("model")
    out = {"model": get_text(m[1]) if m else "", "values": {}, "modelIsText": bool(m) and isinstance(m[1], str)}
    for k, (name, v) in fp.items():
        if k != "model" and not isinstance(v, list):
            out["values"][name] = get_text(v)
        if odd is not None and not isinstance(v, str):
            odd.append((c.path(), name, v if not isinstance(v, list) else "<array>"))
    return out


def _optdef(c):
    fp = c.flat_props()
    d = {"values": [], "changeingame": None, "alwaysSelectable": None, "label": None, "valuedefs": {}, "raw": {}}
    v = fp.get("values")
    if v is not None:
        if isinstance(v[1], list):
            d["values"] = [x if isinstance(x, str) else get_text(x) for x in v[1]]
        else:
            d["raw"]["values"] = v[1]
    for key, typ in (("changeingame", "n"), ("alwaysselectable", "n"), ("label", "t")):
        p = fp.get(key)
        if p is None:
            continue
        ok = is_num(p[1]) if typ == "n" else isinstance(p[1], str)
        canon = {"changeingame": "changeingame", "alwaysselectable": "alwaysSelectable", "label": "label"}[key]
        if ok:
            d[canon] = p[1]
        else:
            d["raw"][p[0]] = p[1]     # present with the wrong type: isNumber / isText is false, the READ_ macro skips it
    for k, (name, val) in fp.items():
        if k not in ("values", "changeingame", "alwaysselectable", "label"):
            d["raw"][name] = val
    for k, sc in c.flat_subs().items():
        if not sc.defined:
            continue
        vd = {}
        for pk, (pname, pval) in sc.flat_props().items():
            canon = _VALUE_KEYS_L.get(pk)
            if canon:
                vd[canon] = pval
        d["valuedefs"][sc.name] = vd
    return d


def _census(L, groups):
    """Occurrences of every config key inside XtdGearModels model / option / value classes and XtdGearInfo(s)."""
    cen = {"model": Counter(), "option": Counter(), "value": Counter(), "rootInfo": Counter(), "classInfo": Counter()}
    go = L.group_of

    def mine(c):
        return go.get(c.addon) in groups

    def add(kind, c):
        if mine(c):
            for k, (name, _) in c.props.items():
                cen[kind][name] += 1

    def option(c):
        add("option", c)
        for v in c.subs.values():
            if v.defined:
                add("value", v)

    M = L.root.subs.get("xtdgearmodels")
    if M is not None:
        roots_l = {r.lower() for r in ROOTS}
        for k, top in M.subs.items():
            if not top.defined:
                continue
            if k in roots_l:
                for m in top.subs.values():
                    if not m.defined:
                        continue
                    add("model", m)
                    for o in m.subs.values():
                        if o.defined:
                            option(o)
            elif k == "conventional":
                for o in top.subs.values():
                    if o.defined:
                        option(o)
            else:
                option(top)           # shared option base classes (CamoBase, usp_flags, ...)
    I = L.root.subs.get("xtdgearinfos")
    if I is not None:
        for r in I.subs.values():
            for e in r.subs.values():
                if e.defined:
                    add("rootInfo", e)
    for r in ROOTS:
        R = L.root.subs.get(r.lower())
        if R is None:
            continue
        for c in R.subs.values():
            x = c.subs.get("xtdgearinfo")
            if x is not None and x.defined:
                add("classInfo", x)
    return {k: dict(v) for k, v in cen.items()}


def normalize(L, name, groups, assume_classes):
    """One dataset out of a loaded tree. groups: addon groups that belong to it."""
    go = L.group_of

    def mine(c):
        return c is not None and go.get(c.addon) in groups

    listed = ace_listed_names(L) if not assume_classes else None
    ds = {"name": name, "models": {}, "conventional": {}, "classes": {}}
    M = L.root.subs.get("xtdgearmodels")
    I = L.root.subs.get("xtdgearinfos")
    conv = M.sub("Conventional") if M is not None else None
    if conv is not None:
        for sc in conv.flat_subs().values():
            if sc.defined:
                ds["conventional"][sc.name] = _optdef(sc)
    used_models = {r: set() for r in ROOTS}
    odd = []                          # info properties that are not text (getText of a number is an assumption)
    totals = {}
    n_exists_false = 0
    for r in ROOTS:
        R = L.root.subs.get(r.lower())
        IR = I.sub(r) if I is not None else None
        root_infos = {}
        if IR is not None:
            for idx, (k, e) in enumerate(IR.flat_subs().items()):
                if e.defined:
                    root_infos[k] = (idx, e)
        recs, seen = [], set()

        def record(cname, c, ri):
            rec = {"name": cname, "exists": c is not None or assume_classes, "scope": 2, "scopeArsenal": None, "scopeHiddenArsenal": 0,
                   "validWeapon": True, "aceListed": True, "classInfo": None, "rootInfo": None,
                   "displayName": "", "picture": "", "model3d": "", "mass": None, "itemType": None, "parent": "", "addon": "",
                   "rootInfoIndex": None, "ownEntries": 0, "aceTab": None, "weaponType": None, "assumed": c is None and assume_classes}
            if ri is not None:
                rec["rootInfoIndex"] = ri[0]
                rec["rootInfo"] = _info(ri[1], odd)
                rec["addon"] = ri[1].addon
            if c is not None:
                sa = c.get("scopeArsenal", MISSING)
                rec["scope"] = get_number(c.get("scope", 0))
                rec["scopeArsenal"] = sa if is_num(sa) else None
                rec["scopeHiddenArsenal"] = get_number(c.get("scopeHiddenArsenal", 0))
                rec["validWeapon"] = is_valid_cfg_weapon(c) if r == "CfgWeapons" else True
                tab = listed[r].get(c.name) if listed is not None else None
                rec["aceListed"] = tab is not None if listed is not None else True
                rec["aceTab"] = tab
                x = c.sub("XtdGearInfo")
                rec["classInfo"] = _info(x, odd) if x is not None else None
                rec["displayName"] = get_text(c.get("displayName", ""))
                rec["picture"] = get_text(c.get("picture", ""))
                rec["model3d"] = get_text(c.get("model", ""))
                ii, ws = c.sub("ItemInfo"), c.sub("WeaponSlotsInfo")
                mass = None
                for holder in (ii, ws, c):
                    if holder is not None and is_num(holder.get("mass", MISSING)):
                        mass = holder.get("mass")
                        break
                rec["mass"] = mass
                t = ii.get("type", MISSING) if ii is not None else MISSING
                rec["itemType"] = t if is_num(t) else None
                wt = c.get("type", MISSING)
                rec["weaponType"] = wt if is_num(wt) else None
                rec["parent"] = c.parent or ""
                rec["addon"] = c.addon
                rec["ownEntries"] = c.count()
            elif not assume_classes:
                rec["scope"] = 0
                rec["aceListed"] = False
            for info in (rec["classInfo"], rec["rootInfo"]):
                if info and info["model"]:
                    used_models[r].add(info["model"].lower())
            return rec

        if R is not None:
            for k, c in R.subs.items():
                if not c.defined:
                    continue
                ri = root_infos.get(k)
                x = c.sub("XtdGearInfo")
                take = (ri is not None and mine(ri[1])) or (x is not None and mine(x)) or \
                       (mine(c) and (x is not None or ri is not None or get_number(c.get("scope", 0)) == 2))
                if take:
                    recs.append(record(c.name, c, ri))
                    seen.add(k)
        for k, (idx, e) in root_infos.items():
            if k in seen or not mine(e):
                continue
            recs.append(record(e.name, None, (idx, e)))
            if not assume_classes:
                n_exists_false += 1
        ds["classes"][r] = recs
        totals[r] = sum(1 for c in R.subs.values() if c.defined and mine(c)) if R is not None else 0
        # models
        MR = M.sub(r) if M is not None else None
        ds["models"][r] = {}
        if MR is not None:
            for k, m in MR.flat_subs().items():
                if not m.defined:
                    continue
                if not (mine(m) or any(mine(s) for s in m.subs.values()) or k in used_models[r]):
                    continue
                fp = m.flat_props()
                opts = fp.get("options")
                tex = fp.get("textureoptions")
                md = {"options": [x if isinstance(x, str) else get_text(x) for x in opts[1]] if opts and isinstance(opts[1], list) else [],
                      "textureoptions": [x if isinstance(x, str) else get_text(x) for x in tex[1]] if tex and isinstance(tex[1], list) else [],
                      "optdefs": {}, "props": {name: v for _, (name, v) in fp.items()},
                      "addon": m.addon}
                for sk, sc in m.flat_subs().items():
                    if sc.defined:
                        md["optdefs"][sc.name] = _optdef(sc)
                ds["models"][r][m.name] = md
    ds["meta"] = {
        "assumeClasses": assume_classes,
        "census": _census(L, groups),
        "addons": [a.name for a in L.addons if a.group in groups],
        "loadOrder": [a.name for a in L.addons if a.group != "base"],
        "dupClasses": [(os.path.relpath(f, REPO) if f.startswith(REPO) else f, p) for f, p in L.stats.dup_classes],
        "dupProps": [(os.path.relpath(f, REPO) if f.startswith(REPO) else f, p, n) for f, p, n in L.stats.dup_props],
        "parseErrors": L.stats.errors[:50],
        "missingIncludes": L.missing_includes,
        "rootInfoWithoutClass": n_exists_false,
        "nonTextInfoValues": {"count": len(odd), "examples": odd[:20]},
        "classesDefinedByGroup": totals,    # every class body of the group in that root (the dataset lists a subset)
        "built": time.strftime("%Y-%m-%d %H:%M:%S"),
    }
    return ds


# ----------------------------------------------------------------------------------------------- build / cache

def _debin_dupes(path):
    """`// debin: second class "X" ...` notes of the de-rapifier (a binarized config held a member twice)"""
    out = []
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            for i, line in enumerate(f, 1):
                if "// debin: second " in line:
                    out.append((i, line.strip()))
    except OSError:
        pass
    return out


def build(names, verbose=True):
    names = [n for n in ALL if n in names]
    out = {}
    missing = ensure_unpacked(names)
    for m in missing:
        print("  NOT FOUND: " + m)
    os.makedirs(CACHE, exist_ok=True)

    def save(ds, seconds, bytes_):
        ds["meta"]["loadSeconds"] = round(seconds, 2)
        ds["meta"]["sourceBytes"] = bytes_
        with open(os.path.join(CACHE, ds["name"] + ".pkl"), "wb") as f:
            pickle.dump(ds, f, protocol=pickle.HIGHEST_PROTOCOL)
        out[ds["name"]] = ds
        if verbose:
            nm = sum(len(v) for v in ds["models"].values())
            nc = sum(len(v) for v in ds["classes"].values())
            print("  %-14s models %-5d classes %-7d  %.1f s, cache %.1f MB" % (
                ds["name"], nm, nc, seconds, os.path.getsize(os.path.join(CACHE, ds["name"] + ".pkl")) / 1e6))

    for n in names:
        if n == "acex_core" or n.startswith("compat_"):
            t0 = time.time()
            if verbose:
                print(n + ":")
            lists = [core_addons()]
            if n != "acex_core":
                ca = compat_addons(n)
                if not ca:
                    print("  SKIPPED: no unpacked config for " + n)
                    continue
                lists.append(ca)
            L = load(lists, verbose)
            ds = normalize(L, n, {n}, assume_classes=True)
            ds["meta"]["debinDuplicates"] = [d for a in L.addons if a.group == n for d in _debin_dupes(a.path)]
            save(ds, time.time() - t0, sum(os.path.getsize(a.path) for a in L.addons if a.group == n))
    bw = [n for n in names if n.startswith("bwsk_")]
    if bw:
        t0 = time.time()
        if verbose:
            print("bwsk (one merged tree: base a3+cba+ace, acex core, all three BWSK repos):")
        lists = [base_addons(), core_addons()] + [bwsk_addons(g) for g in BWSK if os.path.isdir(BWSK[g])]
        L = load(lists, verbose)
        t_load = time.time() - t0
        for n in bw:
            t1 = time.time()
            ds = normalize(L, n, {n}, assume_classes=False)
            ds["meta"]["debinDuplicates"] = []
            share = sum(os.path.getsize(a.path) for a in L.addons if a.group == n)
            total = sum(os.path.getsize(a.path) for a in L.addons) or 1
            save(ds, time.time() - t1 + t_load * share / total, share)
    return out


def load_dataset(name, rebuild=False):
    p = os.path.join(CACHE, name + ".pkl")
    if rebuild or not os.path.isfile(p):
        build([name])
    with open(p, "rb") as f:
        return pickle.load(f)


def main(argv):
    rebuild = "--rebuild" in argv
    names = [a for a in argv if not a.startswith("--")] or ALL
    bad = [n for n in names if n not in ALL]
    if bad:
        print("unknown dataset(s): %s (known: %s)" % (", ".join(bad), ", ".join(ALL)))
        return 2
    todo = [n for n in names if rebuild or not os.path.isfile(os.path.join(CACHE, n + ".pkl"))]
    if todo:
        build(todo)
    for n in names:
        p = os.path.join(CACHE, n + ".pkl")
        if not os.path.isfile(p):
            print("%-14s NOT BUILT" % n)
            continue
        ds = load_dataset(n)
        print("%-14s models %s  classes %s  built %s (%.1f s)" % (
            n, {r: len(v) for r, v in ds["models"].items()}, {r: len(v) for r, v in ds["classes"].items()},
            ds["meta"]["built"], ds["meta"].get("loadSeconds", 0)))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
