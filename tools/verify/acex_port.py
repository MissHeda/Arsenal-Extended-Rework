"""Offline oracle: a port of ACE3 Arsenal Extended 0.10.0 (ACEX) lookup logic, written from its SQF.

Every decision cites the SQF it rests on. Short names used in the comments:
  gi/  = aceax_gearinfo/functions/      ar/ = aceax_arsenal/functions/      ig/ = aceax_ingame/functions/
  arX  = aceax_arsenal/XEH_postInit.sqf / XEH_preInit.sqf
(all under reference/sources/acex/aceax_*/ACE3 Arsenal Extended - Core_debin/source/)

The port keeps ACEX's quirks. Where the SQF iterates a HashMap ("first match"), the order cannot be reproduced
offline, so the SET of possible results is returned (sorted).

SQF rules used throughout (checked against the BI wiki mirror, see README.md):
  * string == / != ignore case                  -> _lc() on both sides
  * HashMap keys (strings, arrays of strings), `in`, `find`, `arrayIntersect`, pushBackUnique are case-sensitive
  * config paths (`>>`) ignore case and follow class inheritance (already resolved by dataset.py)
  * getText of a missing entry is "", getNumber of a missing entry is 0
"""

_ROOTS = ["CfgWeapons", "CfgVehicles", "CfgGlasses"]          # arX postInit:26, ar/fnc_filterVirtualItems.sqf:24
_MISSING = object()


def _lc(s):
    """case folding of SQF string comparison / config lookup. ASSUMPTION: ASCII letters only."""
    if s.isascii():
        return s.lower()
    return "".join(c.lower() if c < "\x80" else c for c in s)


def _is_num(v):
    return isinstance(v, (int, float)) and not isinstance(v, bool)


class _Arsenal:
    """State ar/fnc_filterVirtualItems.sqf builds when an Arsenal opens: GVAR(itemsPerModel)."""

    def __init__(self, engine, allowed):
        self.allowed = allowed
        self.items = {}               # root -> [virtual item class names of that root]
        self.per_model = {}           # root -> {model (exact string): [class names]}
        self.options = {}             # (root, model exact) -> getModelOptions result
        e = engine
        for root in _ROOTS:
            if allowed is None:
                # full Arsenal: every class ACE itself lists in a tab ACEX handles (dataset "aceListed")
                names = [r["name"] for r in e._order.get(root, ()) if r["aceListed"]]
            else:
                names = None
            self.items[root] = names

    def names(self, engine, root):
        names = self.items.get(root)
        if names is None:
            # a restricted Arsenal: the caller's list is taken as this root's virtual items
            names = list(self.allowed)
            self.items[root] = names
        return names

    def items_per_model(self, engine, root):
        ipm = self.per_model.get(root)
        if ipm is None:
            # ar/fnc_filterVirtualItems.sqf:10  GVAR(itemsPerModel) = +GVAR(itemsPerModelHidden)
            ipm = {m: list(v) for m, v in engine._hidden_items.get(root, {}).items()}
            for name in self.names(engine, root):
                model = engine.model_of(root, name)                  # :30
                if model != "":                                       # :31
                    ipm.setdefault(model, []).append(name)            # :40 (key is the exact model string: HashMap)
            self.per_model[root] = ipm
        return ipm


class AcexEngine:
    def __init__(self, dataset):
        self.ds = dataset
        self._order = {}              # root -> class records in config order
        self._cls = {}                # root -> {lower class name: record}
        self._by_ci_model = {}        # root -> {lower model: [records with that per-class info model, config order]}
        self._by_ri_model = {}        # root -> {lower model: [records with that root info model, XtdGearInfos order]}
        self._models = {}             # root -> {lower model name: model definition}
        self._conv = {_lc(k): v for k, v in dataset.get("conventional", {}).items()}
        self._optl = {}               # id(model def) -> {lower option class name: option def}
        self._vall = {}               # id(option def) -> {lower value class name: value def}
        self._rawl = {}               # id(option def) -> {lower key: value}
        self._infol = {}              # id(info) -> {lower key: text}
        self._var = {}                # (root, lower model) -> variations {tuple: class name | None}
        self._weak = {}               # (root, lower model, option index) -> {lower value: [class names]}
        self._arsenals = []           # small cache of _Arsenal objects
        for root in _ROOTS:
            recs = dataset.get("classes", {}).get(root, [])
            self._order[root] = recs
            d = {}
            for r in recs:
                d.setdefault(_lc(r["name"]), r)
            self._cls[root] = d
            ci, ri = {}, {}
            for r in recs:
                if r["exists"] and r["classInfo"] is not None:
                    ci.setdefault(_lc(r["classInfo"]["model"]), []).append(r)
            with_ri = [r for r in recs if r["rootInfo"] is not None]
            with_ri.sort(key=lambda r: (r.get("rootInfoIndex") is None, r.get("rootInfoIndex") or 0))
            for r in with_ri:
                ri.setdefault(_lc(r["rootInfo"]["model"]), []).append(r)
            self._by_ci_model[root] = ci
            self._by_ri_model[root] = ri
            self._models[root] = {_lc(k): v for k, v in dataset.get("models", {}).get(root, {}).items()}
        self._build_hidden()

    # ------------------------------------------------------------------ config access helpers

    def _rec(self, root, cls):
        return self._cls.get(root, {}).get(_lc(cls))

    def _model_def(self, root, model):
        return self._models.get(root, {}).get(_lc(model))

    def _option_names(self, root, model):
        md = self._model_def(root, model)
        return md["options"] if md is not None else []       # getArray of a missing entry is []

    def _info_text(self, info, key):
        """getText (_gearinfo >> key)"""
        if info is None:
            return ""
        d = self._infol.get(id(info))
        if d is None:
            d = {_lc(k): v for k, v in info["values"].items()}
            d["model"] = info["model"]
            self._infol[id(info)] = d
        return d.get(_lc(key), "")

    def _opt1(self, md, optname):
        if md is None:
            return None
        d = self._optl.get(id(md))
        if d is None:
            d = {_lc(k): v for k, v in md["optdefs"].items()}
            self._optl[id(md)] = d
        return d.get(_lc(optname))

    def _opt_prop(self, od, key):
        """raw typed value of an option class property, _MISSING when absent"""
        if od is None:
            return _MISSING
        if key in ("label", "changeingame", "alwaysSelectable") and od.get(key) is not None:
            return od[key]
        d = self._rawl.get(id(od))
        if d is None:
            d = {_lc(k): v for k, v in od["raw"].items()}
            self._rawl[id(od)] = d
        return d.get(_lc(key), _MISSING)

    def _val_def(self, od, valname):
        if od is None:
            return None
        d = self._vall.get(id(od))
        if d is None:
            d = {_lc(k): v for k, v in od["valuedefs"].items()}
            self._vall[id(od)] = d
        return d.get(_lc(valname))

    @staticmethod
    def _typed(v, kind):
        if kind == "n":
            return _is_num(v)
        if kind == "t":
            return isinstance(v, str)
        return isinstance(v, list)

    def _read_opt(self, od1, od2, key, kind, default):
        """helpers.hpp:23-30 READ_TYPE on option classes: model's option class first, then Conventional"""
        for od in (od1, od2):
            v = self._opt_prop(od, key)
            if v is not _MISSING and self._typed(v, kind):
                return v
        return default

    def _read_val(self, vd1, vd2, key, kind, default):
        """helpers.hpp:23-30 READ_TYPE on value classes"""
        for vd in (vd1, vd2):
            if vd is not None:
                v = vd.get(key, _MISSING)
                if v is not _MISSING and self._typed(v, kind):
                    return v
        return default

    # ------------------------------------------------------------------ gearinfo

    def model_of(self, root, cls):
        """gi/fnc_getConfigModel.sqf"""
        rec = self._rec(root, cls)
        if rec is None:
            return ""
        ri = rec["rootInfo"]
        if ri is not None and ri.get("modelIsText", True):               # :5-6  isText (XtdGearInfos >> root >> cls >> "model")
            return ri["model"]
        ci = rec["classInfo"] if rec["exists"] else None                  # :8   BIS_fnc_returnConfigEntry [.. >> "XtdGearInfo", "model", ""]
        return ci["model"] if ci is not None else ""

    def _gearinfo(self, root, cls):
        """gi/fnc_getConfigOptions.sqf:5-9: the root entry whenever it is a class (even without `model`),
        otherwise the per-class XtdGearInfo"""
        rec = self._rec(root, cls)
        if rec is None:
            return None
        if rec["rootInfo"] is not None:
            return rec["rootInfo"]
        return rec["classInfo"] if rec["exists"] else None

    def config_options(self, root, cls, model=""):
        """gi/fnc_getConfigOptions.sqf"""
        info = self._gearinfo(root, cls)
        if model == "":                                                   # :11-13
            model = info["model"] if info is not None else ""
        names = self._option_names(root, model)                           # :15-17
        return [self._info_text(info, n) for n in names]                  # :19

    def _build_hidden(self):
        """arX XEH_postInit.sqf:3-26: itemsPerModelHidden per root, hiddenOptions keyed by model name ONLY"""
        self._hidden_items = {r: {} for r in _ROOTS}
        self._hidden_options = {}
        for root in _ROOTS:
            for rec in self._order[root]:
                if not rec["exists"] or not (rec["scopeHiddenArsenal"] >= 1):         # :25
                    continue
                ci = rec["classInfo"]
                model = ci["model"] if ci is not None else ""                          # :13 getText (cls >> XtdGearInfo >> model)
                if model == "":                                                        # :14
                    continue
                lst = self._hidden_items[root].setdefault(model, [])                   # :16 pushBackUnique
                if rec["name"] not in lst:
                    lst.append(rec["name"])
                opts = tuple(self._info_text(ci, n) for n in self._option_names(root, model))   # :17-21
                self._hidden_options.setdefault(model, {})[opts] = rec                 # :22-23 last one wins

    def variations(self, root, model):
        """gi/fnc_getVariations.sqf + gi/fnc_getModelConfigs.sqf: {options tuple: class name, None = configNull}.
        `_variations set [tuple, config]`: the LAST config with a tuple wins."""
        key = (root, _lc(model))
        var = self._var.get(key)
        if var is not None:
            return var
        names = self._option_names(root, model)                           # getModelConfigs:5
        var = {}
        is_weapons = _lc(root) == "cfgweapons"                            # gi/fnc_filterConfigEntries.sqf:5
        for rec in self._by_ci_model[root].get(key[1], ()):               # :9 model text == (case-insensitive), config order
            # :9 CLASS_FILTER (helpers.hpp:1): scope == 2 && (!isNumber scopeArsenal || scopeArsenal == 2)
            if rec["scope"] != 2 or not (rec["scopeArsenal"] is None or rec["scopeArsenal"] == 2):
                continue
            if is_weapons and not rec["validWeapon"]:                     # :10 filterConfigEntries -> isValidCfgWeapon
                continue
            var[tuple(self._info_text(rec["classInfo"], n) for n in names)] = rec["name"]     # :13
        for rec in self._by_ri_model[root].get(key[1], ()):               # :16 no scope filter, no existence check
            # :19 configFile >> root >> configName: configNull when the class does not exist
            var[tuple(self._info_text(rec["rootInfo"], n) for n in names)] = rec["name"] if rec["exists"] else None
        self._var[key] = var
        return var

    def find_config(self, root, model, options):
        """gi/fnc_findConfig.sqf -> class name or None (configNull)"""
        options = tuple(options)
        hid = self._hidden_options.get(model)                             # :5 HashMap get: exact model string
        # :5-6 when the model has no hidden map, `nil getOrDefault` is nil, `if (nil) exitWith` does not exit
        if hid is not None:
            h = hid.get(options)
            # :6 `count _hiddenOption != 0` on a Config counts its direct entries; an empty class body falls through
            if h is not None and h.get("ownEntries", 1) != 0:
                return h["name"]
        return self.variations(root, model).get(options)                  # :10 (setDefault only stores configNull)

    def find_config_by_value(self, root, model, option_index, value):
        """gi/fnc_findConfigByValue.sqf -> sorted list of every class the HashMap iteration could return first"""
        key = (root, _lc(model), option_index)
        d = self._weak.get(key)
        if d is None:
            d = {}
            for tup, name in self.variations(root, model).items():
                if name is not None and option_index < len(tup):          # :17 not isNull
                    d.setdefault(_lc(tup[option_index]), set()).add(name)  # :17 `==` ignores case
            d = {k: sorted(v) for k, v in d.items()}
            self._weak[key] = d
        return d.get(_lc(value), [])

    # ------------------------------------------------------------------ model options

    def _arsenal(self, allowed):
        if isinstance(allowed, _Arsenal):
            return allowed
        for key, ars in self._arsenals:
            if key is allowed:
                return ars
        if allowed is not None and not isinstance(allowed, (frozenset, tuple)):
            return _Arsenal(self, list(allowed))          # one-off iterable: not cached
        ars = _Arsenal(self, allowed)
        self._arsenals.append((allowed, ars))             # keeps `allowed` alive, so `is` stays valid
        if len(self._arsenals) > 16:
            self._arsenals.pop(0)
        return ars

    def arsenal(self, allowed=None):
        """Reusable Arsenal state; pass it as `allowed` to panel()/list_rows() to avoid rebuilding it."""
        return self._arsenal(allowed)

    def model_options(self, root, model, allowed_items=(), kind="options"):
        """gi/fnc_getModelOptions.sqf. Returns a list of dicts (one per option)."""
        md = self._model_def(root, model)                                 # :4-6
        names = (md[kind] if md is not None else [])                      # :10
        restrict = kind == "options"
        allowed_values = []
        if restrict:                                                      # :15-17
            allowed_values = [self._config_options_named(root, item, names) for item in allowed_items]
        out = []
        for oi, oname in enumerate(names):
            od1 = self._opt1(md, oname)                                   # :22
            od2 = self._conv.get(_lc(oname))                              # :23
            olabel = self._read_opt(od1, od2, "label", "t", oname)        # :25
            oicon = self._read_opt(od1, od2, "icon", "t", "")             # :26
            oingame = self._read_opt(od1, od2, "changeingame", "n", 0)    # :27
            odelay = self._read_opt(od1, od2, "changedelay", "n", 2)      # :28
            always = self._read_opt(od1, od2, "alwaysSelectable", "n", 0) == 1    # :29
            values = list(od1["values"]) if od1 is not None else []      # :41 model's option class only
            if len(allowed_items) != 0 and oingame <= 0 and restrict:     # :43
                # :45 arrayIntersect: unique common elements in the order of the left array, case-sensitive
                have = {v[oi] for v in allowed_values}
                seen, kept = set(), []
                for v in values:
                    if v in have and v not in seen:
                        seen.add(v)
                        kept.append(v)
                values = kept
            vals = []
            for vname in values:
                vd1 = self._val_def(od1, vname)                           # :51
                vd2 = self._val_def(od2, vname)                           # :52
                vlabel = self._read_val(vd1, vd2, "label", "t", vname)    # :54
                has_action = self._read_val(vd1, vd2, "actionLabel", "t", None)
                vals.append({
                    "name": vname, "label": vlabel,
                    "image": self._read_val(vd1, vd2, "image", "t", ""),
                    "icon": self._read_val(vd1, vd2, "icon", "t", ""),
                    "description": self._read_val(vd1, vd2, "description", "t", ""),
                    "faction": self._read_val(vd1, vd2, "faction", "a", []),            # :58
                    "action": has_action if has_action is not None else "%s %s" % (olabel, vlabel),   # :59
                    "action_from": "actionLabel" if has_action is not None else "format",
                    "ingame": self._read_val(vd1, vd2, "changeingame", "n", oingame),   # :60
                    "delay": self._read_val(vd1, vd2, "changedelay", "n", odelay),      # :61
                    "itemingame": self._read_val(vd1, vd2, "itemingame", "t", ""),      # :62
                })
            out.append({"name": oname, "label": olabel, "icon": oicon, "ingame": oingame, "values": vals,
                        "alwaysSelectable": always})
        return out

    def _config_options_named(self, root, cls, names):
        """gi/fnc_getConfigOptions.sqf with _optionsNames given (called from getModelOptions:16)"""
        info = self._gearinfo(root, cls)
        return [self._info_text(info, n) for n in names]

    def _panel_options(self, root, model, ars):
        key = (root, model)
        opts = ars.options.get(key)
        if opts is None:
            # ar/fnc_generateOptionsUI.sqf:6 and ar/fnc_refreshCheckboxes.sqf:10: HashMap lookup by the exact model string
            allowed_items = ars.items_per_model(self, root).get(model, [])
            opts = self.model_options(root, model, allowed_items)
            ars.options[key] = opts
        return opts

    # ------------------------------------------------------------------ Arsenal panel

    def panel(self, root, cls, allowed=None, faction=""):
        """Buttons of ar/fnc_generateOptionsUI.sqf + ar/fnc_refreshCheckboxes.sqf for kind "options" when `cls`
        is the worn item and the panel was generated for it. Texture options are not modelled."""
        model = self.model_of(root, cls)                                  # ar/fnc_onSelChangedLeft.sqf:20-23
        if model == "":                                                   # :31 / generateOptionsUI:15
            return []
        ars = self._arsenal(allowed)
        # generateOptionsUI:31 and refreshCheckboxes:13 give the same list: the typo `_modelDefition` (:12) leaves
        # `_modelDefinition` undefined, params turns nil into configNull and getModelOptions:4-6 rebuilds the same path
        opts = self._panel_options(root, model, ars)
        current = self.config_options(root, cls, model)                   # onSelChangedLeft:33
        cur_lc = [_lc(v) for v in current]
        find = self.find_config
        # idc -> data, as generateOptionsUI:75-81 registers it (a later value with the same idc replaces the entry)
        idc_owner = {}
        rows = []
        for oi, o in enumerate(opts):
            vals_out = []
            for vi, v in enumerate(o["values"]):
                ff = v["faction"]
                shown = True
                # generateOptionsUI:68-72: hidden when a faction filter exists, the player has a faction other than
                # "" / "CIV_F" and it is not in the filter (`in` is case-sensitive); the index still counts
                if len(ff) != 0 and faction not in ("", "CIV_F") and faction not in ff:
                    shown = False
                idc = 9900000 + oi * 1000 + vi * 4                        # :75 (kind "options": _idcShift 0)
                if shown:
                    idc_owner.setdefault(idc, []).append((oi, v["name"]))
                vals_out.append([v["name"], vi, idc, shown])
            rows.append(vals_out)
        out = []
        for oi, o in enumerate(opts):
            always = o["alwaysSelectable"]
            cur = current[oi] if oi < len(current) else ""
            vals = []
            for name, vi, idc, shown in rows[oi]:
                preview = list(current)                                   # refreshCheckboxes:25-26
                preview[oi] = name
                exact = find(root, model, preview) is not None            # :31
                if always and not exact:                                  # :34-38
                    enabled = len(self.find_config_by_value(root, model, oi, name)) != 0
                else:
                    enabled = exact
                checked = _lc(name) == cur_lc[oi]                         # :50
                targets = []
                owners = idc_owner.get(idc, [])
                if shown and enabled:
                    # A disabled button cannot be clicked (refreshCheckboxes:47 ctrlEnable), a hidden one does not exist.
                    # ar/fnc_onValueButton.sqf:6 reads idcToConfig by idc: with an idc collision that is the LAST value
                    # registered under it (generateOptionsUI:81).
                    toi, tname = owners[-1]
                    targets = self._click(root, model, current, cur_lc, toi, tname)
                d = {"name": name, "idc_index": vi, "idc": idc, "shown": shown, "checked": checked,
                     "enabled": enabled, "exact": exact, "targets": targets}
                if len(owners) > 1:
                    d["idc_collision"] = True     # two controls share one idc: what the UI shows is undefined
                vals.append(d)
            out.append({"name": o["name"], "values": vals})
        return out

    def _click(self, root, model, current, cur_lc, oi, name):
        """ar/fnc_changeCurrentConfig.sqf:12-25 -> possible class names"""
        if cur_lc[oi] == _lc(name):                                       # :12 already selected: nothing happens
            return []
        options = list(current)                                           # :14-15
        options[oi] = name
        match = self.find_config(root, model, options)                    # :17
        if match is not None:
            return [match]
        return list(self.find_config_by_value(root, model, oi, name))     # :19-21 (empty: :23 "Nothing found")

    # ------------------------------------------------------------------ Arsenal list

    def list_rows(self, root, allowed=None, worn=""):
        """ar/fnc_filterVirtualItems.sqf for one root taken as ONE tab: which class stands for each model in the
        left list. The first item of a model in HashMap order wins (:32-38) -> all candidates are returned."""
        ars = self._arsenal(allowed)
        current_model = self.model_of(root, worn) if worn != "" else ""  # :21-22
        models, plain = {}, []
        for name in ars.names(self, root):                                # :27 forEach _source
            model = self.model_of(root, name)                             # :30
            if model != "":
                models.setdefault(model, []).append(name)                 # :32 `in _done`: exact model string
            else:
                plain.append(name)                                        # :42
        out = {}
        for model, names in models.items():
            if _lc(current_model) == _lc(model):                          # :34 `==` ignores case
                out[model] = [worn]                                       # :35 the worn class, even if it is not a virtual item
            else:
                out[model] = sorted(set(names))                           # :37
        return {"models": out, "plain": sorted(set(plain))}

    # ------------------------------------------------------------------ in game

    def ingame_actions(self, root, cls):
        """ig/fnc_aceSelfActions.sqf:22-83 for one worn item. NOT modelled: ig/fnc_generateActions.sqf:11 hides an
        action unless itemingame is "", equals the item given back, or is in the player's inventory
        (see "needs_item")."""
        out = []
        if cls == "":                                                     # :22
            return out
        model = self.model_of(root, cls)                                  # :23
        if model == "":                                                   # :24
            return out
        opts = self.model_options(root, model)                            # :26 no allowed items: nothing is filtered
        current = self.config_options(root, cls, model)                   # :27
        for oi, o in enumerate(opts):
            if not (o["ingame"] > 0):                                     # :34
                continue
            cur = current[oi]                                             # :36
            acts, item_back = [], ""
            for v in o["values"]:
                if not (v["ingame"] > 0):                                 # :43
                    continue
                if _lc(v["name"]) != _lc(cur):                            # :45
                    preview = list(current)                               # :46-47
                    preview[oi] = v["name"]
                    target = self.find_config(root, model, preview)       # :48 findConfigName ("" when null)
                    if target is not None:                                # :49
                        acts.append((v, target))
                else:
                    item_back = v["itemingame"]                           # :53
            for v, target in acts:
                iig = v["itemingame"]
                out.append({
                    "option": o["name"], "value": v["name"], "target": target,
                    "label_source": {"from": v["action_from"], "text": v["action"],
                                     "optionLabel": o["label"], "valueLabel": v["label"]},
                    "icon": v["icon"], "delay": v["delay"], "itemingame": iig, "itemBack": item_back,
                    "needs_item": iig if (iig != "" and _lc(iig) != _lc(item_back)) else "",   # generateActions:11
                    "grouped": len(acts) > 1,                             # :61-78 one action: direct, more: sub menu
                })
        return out

    # ------------------------------------------------------------------ helpers for the driver

    def classes_of_model(self, root, model):
        """records whose getConfigModel is `model` (case-insensitive), config order"""
        ml = _lc(model)
        return [r for r in self._order[root] if _lc(self.model_of(root, r["name"])) == ml]

    def model_index(self, root):
        """{lower model: [records]} by getConfigModel, for the whole root"""
        idx = {}
        for r in self._order[root]:
            m = self.model_of(root, r["name"])
            if m != "":
                idx.setdefault(_lc(m), []).append(r)
        return idx
