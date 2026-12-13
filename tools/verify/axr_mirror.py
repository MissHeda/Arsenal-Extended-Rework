"""Python mirror of the lookup logic of Arsenal Extended Rework (addons/core/functions), for compare.py.

Each method names the SQF it mirrors. The mirror is written from the mod's SQF, not from the oracle: it builds
the same index (fn_buildIndex.sqf) and answers through it. It shares two things with acex_port.py on purpose:
the dataset (the configs as the game would see them) and the plain reading of option / value definitions
(AcexEngine.model_options without allowed items == fn_modelDef.sqf, a line-by-line port in both).

NOT mirrored: auto-detected families (they only exist for classes without XtdGear data, where the oracle has
nothing to say), the blacklist settings (empty by default), texture options, the right panel.

known_differences() names the differences that are intended. They are listed in docs/compat.md.
"""
from acex_port import AcexEngine, _lc

_ROOTS = ["CfgWeapons", "CfgVehicles", "CfgGlasses"]
_STATE = {"engine": None, "allowed": None}     # the last question asked, for known_differences()


class _Rec:
    __slots__ = ("key", "root", "name", "defined", "options", "intern", "strings", "by_tuple", "hidden", "first",
                 "present", "n", "u", "md")


class AxrEngine:
    def __init__(self, dataset):
        self.ds = dataset
        self._def = AcexEngine(dataset)            # used ONLY for model_options(root, model): fn_modelDef.sqf
        self._cls = {}                             # root -> {lower class: dataset record}
        self._listed = {}                          # root -> [classes ACE lists] (ace_arsenal_configItems)
        self._listed_set = {}
        self._models = {}                          # "<root>/<lower model>" -> _Rec
        self._class_seq = {r: {} for r in _ROOTS}  # root -> {lower class: seq}
        self._seq_rec = []
        self._seq_key = []
        self._moddef = {}                          # root -> {lower model: (name, def)}
        self._infol = {}
        self.defects = []
        self._present_cache = {}
        for root in _ROOTS:
            recs = dataset.get("classes", {}).get(root, [])
            d = {}
            for r in recs:
                d.setdefault(_lc(r["name"]), r)
            self._cls[root] = d
            self._listed[root] = [r["name"] for r in recs if r["aceListed"]]
            self._listed_set[root] = set(self._listed[root])
            self._moddef[root] = {_lc(k): (k, v) for k, v in dataset.get("models", {}).get(root, {}).items()}
        self._build_index()

    # ---------------------------------------------------------------- config access (what getText / isClass see)

    def _text(self, info, key):
        if info is None:
            return ""
        d = self._infol.get(id(info))
        if d is None:
            d = {_lc(k): v for k, v in info["values"].items()}
            d["model"] = info["model"] if info.get("modelIsText", True) else ""
            self._infol[id(info)] = d
        v = d.get(_lc(key), "")
        return v if isinstance(v, str) else ""

    @staticmethod
    def _visible(rec, is_weapons):
        # scope == 2 && (!isNumber scopeArsenal || scopeArsenal == 2) && (not CfgWeapons || axr_fnc_validWeapon)
        return rec["scope"] == 2 and (rec["scopeArsenal"] is None or rec["scopeArsenal"] == 2) \
            and (not is_weapons or bool(rec["validWeapon"]))

    # ---------------------------------------------------------------- fn_buildIndex.sqf

    def _record(self, root, model):
        key = root + "/" + _lc(model)
        rec = self._models.get(key)
        if rec is None:
            nd = self._moddef[root].get(_lc(model))
            rec = _Rec()
            rec.key, rec.root = key, root
            rec.defined = nd is not None
            rec.name = nd[0] if nd else model
            rec.md = nd[1] if nd else None
            rec.options = [o for o in (rec.md["options"] if rec.md else []) if isinstance(o, str)]
            rec.intern, rec.strings, rec.first, rec.present = [], [], [], []
            optl = {_lc(k): v for k, v in (rec.md["optdefs"] if rec.md else {}).items()}
            for o in rec.options:
                od = optl.get(_lc(o))
                values = [v for v in (od["values"] if od else []) if isinstance(v, str)]
                m = {}
                for i, v in enumerate(values):
                    m.setdefault(v, i)                         # set [.., .., true]: insert only
                rec.intern.append(m)
                rec.strings.append(list(values))
                rec.first.append({})
                rec.present.append(set())
            rec.by_tuple, rec.hidden, rec.n, rec.u = {}, {}, 0, 0
            self._models[key] = rec
            if not rec.defined:
                self.defects.append(("model-undefined", root, model, ""))
        return rec

    def _add(self, rec, cls, info, listed, hidden, counted, seq_map, key_exact=True):
        ids = []
        for oi, o in enumerate(rec.options):
            value = self._text(info, o)
            i = rec.intern[oi].get(value)
            if i is None:
                i = len(rec.strings[oi])
                rec.strings[oi].append(value)
                rec.intern[oi][value] = i
            ids.append(i)
            if listed:
                rec.first[oi].setdefault(i, cls)
            if counted:
                rec.present[oi].add(i)
        key = tuple(ids)
        if hidden:
            rec.hidden[key] = cls
        if listed:
            old = rec.by_tuple.get(key)
            rec.by_tuple[key] = cls
            if old is not None:
                self.defects.append(("duplicate-values", rec.root, rec.name, cls))
                for oi, i in enumerate(ids):
                    if rec.first[oi].get(i) == old:
                        rec.first[oi][i] = cls
        rec.n += 1
        if not counted:
            rec.u += 1
        seq_map[_lc(cls)] = len(self._seq_rec)
        self._seq_rec.append(rec)
        self._seq_key.append(key if key_exact else None)

    def _build_index(self):
        for root in _ROOTS:
            recs = self.ds.get("classes", {}).get(root, [])
            is_weapons = root == "CfgWeapons"
            seq_map = self._class_seq[root]
            # 1. classes that carry (or inherit) an XtdGearInfo, config order
            for r in recs:
                if not r["exists"] or r["classInfo"] is None:
                    continue
                ri = r["rootInfo"]
                if ri is not None and ri.get("modelIsText", True):
                    continue
                if r.get("axr_noGroup") == 1:
                    continue
                model = self._text(r["classInfo"], "model")
                if model == "":
                    continue
                visible = self._visible(r, is_weapons)
                hidden = r["scopeHiddenArsenal"] >= 1
                self._add(self._record(root, model), r["name"], r["classInfo"], visible, hidden, visible or hidden, seq_map,
                          ri is None)
            # 2. root XtdGearInfos entries, in their own order
            with_ri = [r for r in recs if r["rootInfo"] is not None]
            with_ri.sort(key=lambda r: (r.get("rootInfoIndex") is None, r.get("rootInfoIndex") or 0))
            for r in with_ri:
                model = self._text(r["rootInfo"], "model")
                if model == "":
                    continue
                if not r["exists"]:
                    self.defects.append(("missing-class", root, model, r["name"]))
                    continue
                if r.get("axr_noGroup") == 1:
                    continue
                visible = self._visible(r, is_weapons)
                hidden = r["scopeHiddenArsenal"] >= 1
                self._add(self._record(root, model), r["name"], r["rootInfo"], True, hidden, visible or hidden, seq_map)

    # ---------------------------------------------------------------- fn_modelOf.sqf / fn_tupleOf.sqf

    def _model_rec(self, root, cls, deep=True):
        if cls == "":
            return None
        seq = self._class_seq.get(root, {}).get(_lc(cls))
        if seq is not None:
            return self._seq_rec[seq], seq
        if not deep:
            return None
        r = self._cls.get(root, {}).get(_lc(cls))
        if r is None or not r["exists"] or r.get("axr_noGroup") == 1:
            return None
        model = self._text(r["rootInfo"], "model")
        if model == "":
            model = self._text(r["classInfo"], "model")
        if model == "":
            return None
        rec = self._models.get(root + "/" + _lc(model))
        if rec is None:
            return None
        return rec, 10 ** 9

    def _info(self, root, cls):
        r = self._cls.get(root, {}).get(_lc(cls))
        if r is None:
            return None
        if r["rootInfo"] is not None:                 # isClass (XtdGearInfos >> root >> cls)
            return r["rootInfo"]
        return r["classInfo"] if r["exists"] else None

    def _tuple_of(self, rec, cls):
        seq = self._class_seq.get(rec.root, {}).get(_lc(cls))
        if seq is not None and self._seq_rec[seq] is rec and self._seq_key[seq] is not None:
            ids = list(self._seq_key[seq])
            return [rec.strings[oi][i] for oi, i in enumerate(ids)], ids
        info = self._info(rec.root, cls)
        values = [self._text(info, o) for o in rec.options]
        ids = [rec.intern[i].get(v, -1) for i, v in enumerate(values)]
        return values, ids

    # ---------------------------------------------------------------- fn_compat.sqf (public names)

    def model_of(self, root, cls):
        """aceax_gearinfo_fnc_getConfigModel"""
        m = self._model_rec(root, cls)
        if m is not None:
            return m[0].name
        r = self._cls.get(root, {}).get(_lc(cls))
        if r is None:
            return ""
        model = self._text(r["rootInfo"], "model")
        if model != "":
            return model
        return self._text(r["classInfo"], "model") if r["exists"] else ""

    def config_options(self, root, cls, model=""):
        """aceax_gearinfo_fnc_getConfigOptions"""
        info = self._info(root, cls)
        if model == "":
            model = info["model"] if info is not None else ""
        nd = self._moddef.get(root, {}).get(_lc(model))
        names = nd[1]["options"] if nd else []
        return [self._text(info, n) for n in names]

    # ---------------------------------------------------------------- fn_find.sqf

    def _find(self, rec, ids, opt, value, weak, allowed):
        """-> (class or "", exact)"""
        mode = allowed[0] if allowed else 0

        def ok(c):
            if mode == 0:
                return True
            if mode == 1:
                return (c not in allowed[1]) or (c in allowed[2])
            return c in allowed[1]

        i = rec.intern[opt].get(value, -1)
        probe = list(ids)
        probe[opt] = i
        key = tuple(probe)
        hit = rec.hidden.get(key, "")
        if hit != "" and ok(hit):
            return hit, True
        hit = rec.by_tuple.get(key, "")
        if hit != "" and ok(hit):
            return hit, True
        if weak == 0:
            return "", False
        found = ""
        if weak == 2 and i >= 0:
            for j, strings in enumerate(rec.strings):
                if j != opt:
                    orig = probe[j]
                    for k in range(len(strings)):
                        probe[j] = k
                        c = rec.by_tuple.get(tuple(probe), "")
                        if c != "" and ok(c):
                            found = c
                            break
                    probe[j] = orig
                if found != "":
                    break
        if found != "":
            return found, False
        first = rec.first[opt]
        if i >= 0:
            c = first.get(i, "")
            if c != "" and ok(c):
                found = c
        if found == "":
            vl = _lc(value)
            for k, s in enumerate(rec.strings[opt]):
                if _lc(s) == vl:
                    c = first.get(k, "")
                    if c != "" and ok(c):
                        found = c
                        break
        if found == "" and mode != 0:
            lst = allowed[3 if mode == 1 else 2]
            ck = ("firstA", rec.key, mode, len(lst), lst[0] if lst else "", id(lst))
            first_a = self._present_cache.get(ck)
            if first_a is None:
                first_a = [dict() for _ in rec.options]
                seq_map = self._class_seq[rec.root]
                for c in lst:
                    seq = seq_map.get(_lc(c))
                    if seq is None or self._seq_key[seq] is None or rec.by_tuple.get(self._seq_key[seq]) != c:
                        continue
                    for oi, k in enumerate(self._seq_key[seq]):
                        if k >= 0 and k not in first_a[oi] and k in rec.first[oi]:
                            first_a[oi][k] = c
                self._present_cache[ck] = first_a
            vl = _lc(value)
            for k, s in enumerate(rec.strings[opt]):
                if _lc(s) == vl and first_a[opt].get(k, "") != "" and ok(first_a[opt][k]):
                    found = first_a[opt][k]
                    break
        return found, False

    # ---------------------------------------------------------------- Arsenal state: fn_filterVirtual.sqf

    def _tab(self, root, allowed):
        """source (virtual items of the root, taken as one tab), cfgTab, allowed classes per model, full"""
        cfg_tab = self._listed_set[root]
        if allowed is None:
            return self._listed[root], cfg_tab, cfg_tab, {}, True
        key = (root, id(allowed))
        hit = self._present_cache.get(("tab",) + key)
        if hit is not None and hit[0] is allowed:
            return hit[1]
        source = sorted(allowed)
        source_set = set(source)
        full = len(source) > 0 and len(source) == len(cfg_tab)
        per_model = {}
        if not full:
            for c in source:
                seq = self._class_seq[root].get(_lc(c))
                if seq is not None:
                    per_model.setdefault(self._seq_rec[seq].key, []).append(c)
        out = (source, cfg_tab, source_set, per_model, full)
        self._present_cache[("tab",) + key] = (allowed, out)
        return out

    # ---------------------------------------------------------------- fn_uiBuild.sqf / fn_options.sqf / fn_uiRefresh.sqf / fn_uiClick.sqf

    def _present(self, rec, mode, lst, full):
        """per option: set of ids listed, or None = no restriction"""
        if mode == 1 and full:
            return rec.present
        if mode == 0:
            return None
        hidden_keys = list(rec.hidden.keys()) if mode == 1 else []
        if mode == 1 and len(lst) >= rec.n and rec.u == 0:
            return rec.present
        if len(lst) + len(hidden_keys) == 0:
            return rec.present
        present = [set() for _ in rec.options]
        for key in hidden_keys:
            for oi, i in enumerate(key):
                if i >= 0:
                    present[oi].add(i)
        for c in lst:
            for oi, i in enumerate(self._tuple_of(rec, c)[1]):
                if i >= 0:
                    present[oi].add(i)
        return present

    def _options(self, rec, present):
        """fn_options.sqf over fn_modelDef.sqf -> [(option dict, [value dicts])]"""
        out = []
        for oi, o in enumerate(self._def.model_options(rec.root, rec.name)):
            values = [v for v in o["values"] if isinstance(v["name"], str)]
            if present is not None and present != [] and not (o["ingame"] > 0):
                seen, kept = set(), []
                has = present[oi] if oi < len(present) else set()
                for v in values:
                    i = rec.intern[oi].get(v["name"], -1) if oi < len(rec.intern) else -1
                    if i >= 0 and i in has and v["name"] not in seen:
                        seen.add(v["name"])
                        kept.append(v)
                values = kept
            out.append((o, values))
        return out

    def panel(self, root, cls, allowed=None, faction=""):
        _STATE["engine"], _STATE["allowed"] = self, allowed
        m = self._model_rec(root, cls)                 # fn_leftSync.sqf
        if m is None:
            return []
        rec = m[0]
        source, cfg_tab, source_set, per_model, full = self._tab(root, allowed)
        lst = per_model.get(rec.key, [])
        alw = [1, cfg_tab, source_set, lst, full]
        values, ids = self._tuple_of(rec, cls)         # fn_uiShow.sqf
        cache_key = (rec.key, id(allowed) if allowed is not None else None)
        hit = self._present_cache.get(cache_key)
        if hit is not None and hit[0] is allowed:
            options = hit[1]
        else:
            options = self._options(rec, self._present(rec, 1, lst, full))
            self._present_cache[cache_key] = (allowed, options)
            if len(self._present_cache) > 64:
                self._present_cache.pop(next(iter(self._present_cache)))
        out = []
        overflow = 9700000
        for oi, (o, vals) in enumerate(options):
            always = bool(o["alwaysSelectable"])
            cur = values[oi] if oi < len(values) else ""
            res = []
            for vi, v in enumerate(vals):
                ff = v["faction"]
                shown = not (len(ff) != 0 and faction not in ("", "CIV_F") and faction not in ff)
                idc = 9900000 + oi * 1000 + vi * 4
                if shown and vi >= 250:
                    idc = overflow
                    overflow += 4
                name = v["name"]
                target, exact = self._find(rec, ids, oi, name, 1 if always else 0, alw)     # fn_uiRefresh.sqf
                checked = _lc(name) == _lc(cur)
                if checked:
                    target, exact = cls, True
                enabled = target != ""
                targets = []
                if shown and not checked:                                                    # fn_uiClick.sqf
                    t, _ = self._find(rec, ids, oi, name, 2 if always else 0, alw)
                    if t != "":
                        targets = [t]
                res.append({"name": name, "idc_index": vi, "idc": idc, "shown": shown, "checked": checked,
                            "enabled": enabled, "exact": exact, "targets": targets})
            out.append({"name": o["name"], "values": res})
        return out

    # ---------------------------------------------------------------- fn_filterVirtual.sqf / fn_leftFilled.sqf

    def list_rows(self, root, allowed=None, worn=""):
        _STATE["engine"], _STATE["allowed"] = self, allowed
        source, cfg_tab, source_set, per_model, full = self._tab(root, allowed)
        best, rep, plain = {}, {}, []
        seq_map = self._class_seq[root]
        for c in source:
            seq = seq_map.get(_lc(c))
            if seq is None:
                plain.append(c)
                continue
            rec = self._seq_rec[seq]
            if seq < best.get(rec.key, 10 ** 12):
                best[rec.key] = seq
                rep[rec.key] = c
        if worn != "":
            m = self._model_rec(root, worn)
            if m is not None:
                old = rep.get(m[0].key, "")
                if old != "" and old != worn and worn in source_set:
                    rep[m[0].key] = worn
        return {"models": {self._models[k].name: [c] for k, c in rep.items()}, "plain": sorted(set(plain))}

    # ---------------------------------------------------------------- fn_ingameActions.sqf

    def ingame_actions(self, root, cls):
        out = []
        m = self._model_rec(root, cls)
        if m is None:
            return out
        rec = m[0]
        values, ids = self._tuple_of(rec, cls)
        for oi, o in enumerate(self._def.model_options(rec.root, rec.name)):
            if not (o["ingame"] > 0):
                continue
            cur = values[oi] if oi < len(values) else ""
            acts, item_back = [], ""
            for v in o["values"]:
                if not (v["ingame"] > 0):
                    continue
                if _lc(v["name"]) != _lc(cur):
                    target, _ = self._find(rec, ids, oi, v["name"], 0, [])
                    if target != "":
                        acts.append((v, target))
                else:
                    item_back = v["itemingame"]
            for v, target in acts:
                iig = v["itemingame"]
                out.append({"option": o["name"], "value": v["name"], "target": target,
                            "label_source": {"from": v["action_from"], "text": v["action"],
                                             "optionLabel": o["label"], "valueLabel": v["label"]},
                            "icon": v["icon"], "delay": v["delay"], "itemingame": iig, "itemBack": item_back,
                            "needs_item": iig if (iig != "" and _lc(iig) != _lc(item_back)) else "",
                            "grouped": len(acts) > 1})
        return out


# --------------------------------------------------------------------------------------------- intended differences

def known_differences(root, cls, optname, value, a, b, context):
    """Name of the intended difference (docs/compat.md), or None. Each rule checks the condition that makes
    the difference the documented one; anything else stays unexplained."""
    eng, allowed = _STATE["engine"], _STATE["allowed"]
    scenario = context.get("scenario") or ""
    kind = context.get("kind")
    restricted = scenario.startswith("wl_") and allowed is not None
    listed = eng._listed_set.get(root, set()) if eng else set()

    def inside(c):                      # a class a restricted Arsenal may hand out (fn_find.sqf, mode 1)
        return c in allowed or c not in listed

    if kind == "model_of":
        if isinstance(a, str) and isinstance(b, str) and _lc(a) == _lc(b):
            return "model-case"
        return None
    r = eng._cls.get(root, {}).get(_lc(cls)) if (eng and cls) else None

    # a root info for a class that does not exist: no panel, no row, nothing to click
    if r is not None and not r["exists"]:
        return "missing-class"

    if kind == "list_rows":
        # a restricted Arsenal that does not hold the worn class: ACEX lists the worn class anyway
        if restricted and isinstance(a, list) and a == [cls] and cls not in allowed and b and all(c in allowed for c in b):
            return "whitelist"
        return None

    if kind == "panel" and optname is not None and value is None:
        # value list: ACEX lists all of values[] when the Arsenal holds no class of the model (also values no
        # class has); this mod never lists a value without a class
        m = eng._model_rec(root, cls)
        if m is None or not isinstance(a, list) or not isinstance(b, list):
            return None
        rec = m[0]
        if optname not in rec.options:
            return None
        oi = rec.options.index(optname)
        extra = [v for v in a if v not in b]
        if [v for v in b if v not in a]:
            return None
        if all(rec.intern[oi].get(v, -1) not in rec.present[oi] for v in extra):
            return "unused-values"
        return None

    if kind == "panel" and isinstance(a, dict) and isinstance(b, dict) and a.get("checked") and b.get("checked") \
            and not (a.get("targets") or b.get("targets")) and b.get("exact") and b.get("enabled"):
        # the value of the item itself: ACEX greys it when the item cannot find itself (its values belong to a
        # later class with the same values, or the Arsenal does not hold it); this mod never greys it
        return "checked-never-grey"

    if kind == "panel" and isinstance(a, dict) and isinstance(b, dict) and restricted:
        # ACEX ignores the whitelist when it looks for the class behind a button. Intended when ACEX gives
        # the answer this mod gives for an unrestricted Arsenal, and this mod's own answer stays inside.
        free = None
        for o in eng.panel(root, cls, None, context.get("faction") or ""):
            if o["name"] == optname:
                for v in o["values"]:
                    if v["name"] == value:
                        free = v
                        break
        _STATE["allowed"] = allowed
        if free is None:
            return None
        ta, tf, tb = a.get("targets") or [], free.get("targets") or [], b.get("targets") or []
        same_free = bool(a.get("exact")) == bool(free["exact"]) and bool(a.get("enabled")) == bool(free["enabled"]) \
            and ((not ta and not tf) or (len(tf) == 1 and tf[0] in ta))
        # the defining condition: the class this mod would pick without the whitelist is not in the Arsenal
        outside = bool(tf) and not inside(tf[0])
        if same_free and outside and all(inside(c) for c in tb):
            return "whitelist"
        return None
    return None
