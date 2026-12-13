"""Data checks on a normalized dataset (used by compare.py --self and report.py). Oracle side only."""
from collections import Counter, OrderedDict

from acex_port import AcexEngine, _lc

ROOTS = ["CfgWeapons", "CfgVehicles", "CfgGlasses"]

DEFECTS = OrderedDict([
    ("undefined_model", "info naming an undefined model"),
    ("option_without_values", "option without values[] (missing option class or empty array)"),
    ("value_without_class", "value listed without a value class (neither in the model nor in Conventional)"),
    ("value_not_in_values", "class value not in values[]"),
    ("value_case_only", "class value differs from values[] only by case"),
    ("value_empty", "class has no / an empty value for an option of its model"),
    ("duplicate_tuple", "duplicate tuples (class loses its tuple to a later class)"),
    ("tuple_erased", "tuple erased by a root info whose class does not exist"),
    ("root_info_no_class", "root info for a class that does not exist"),
    ("both_infos_other_model", "class with rootInfo and classInfo naming different models"),
    ("both_infos_same_model", "class with rootInfo and classInfo naming the same model"),
    ("model_case_variants", "model name spelled in different case by its infos (separate HashMap buckets)"),
    ("values_duplicate", "values[] lists a value twice"),
    ("info_key_unused", "info key that is no option of its model"),
    ("filtered_class_info", "per-class info ignored: class fails CLASS_FILTER or isValidCfgWeapon"),
    ("hidden_empty_body", "scopeHiddenArsenal class with an empty body (hidden lookup falls through)"),
    ("idc_overflow", "model with > 40 options or an option with > 250 values (control ids collide)"),
    ("model_without_classes", "model without any class"),
])


class Findings:
    def __init__(self):
        self.count = Counter()
        self.examples = {}

    def add(self, kind, example, n=1):
        self.count[kind] += n
        ex = self.examples.setdefault(kind, [])
        if len(ex) < 3:
            ex.append(example)


def analyse(ds, engine=None):
    """-> (stats dict, Findings)"""
    e = engine or AcexEngine(ds)
    f = Findings()
    stats = {"models": {}, "classes": {}, "with_model": {}, "largest": [], "unreachable": 0}
    assume = ds.get("meta", {}).get("assumeClasses", False)
    for root in ROOTS:
        models = ds["models"].get(root, {})
        recs = ds["classes"].get(root, [])
        stats["models"][root] = len(models)
        stats["classes"][root] = len(recs)
        idx = e.model_index(root)
        stats["with_model"][root] = sum(len(v) for v in idx.values())
        models_l = {_lc(k): (k, v) for k, v in models.items()}
        # infos
        spellings = {}
        for r in recs:
            ci, ri = r["classInfo"], r["rootInfo"]
            for kind, info in (("classInfo", ci), ("rootInfo", ri)):
                if info is None or info["model"] == "":
                    continue
                ml = _lc(info["model"])
                spellings.setdefault(ml, Counter())[info["model"]] += 1
                if ml not in models_l:
                    f.add("undefined_model", "%s %s (%s): model \"%s\"" % (root, r["name"], kind, info["model"]))
                    continue
                md = models_l[ml][1]
                opts_l = {_lc(o) for o in md["options"]} | {_lc(o) for o in md["textureoptions"]}
                vals_l = {_lc(k): v for k, v in info["values"].items()}
                for k in info["values"]:
                    if _lc(k) not in opts_l:
                        f.add("info_key_unused", "%s %s (%s): %s (model %s)" % (root, r["name"], kind, k, models_l[ml][0]))
                for o in md["options"]:
                    od = e._opt1(md, o)
                    values = od["values"] if od is not None else []
                    v = vals_l.get(_lc(o), "")
                    if v == "":
                        f.add("value_empty", "%s %s (%s): option %s (model %s)" % (root, r["name"], kind, o, models_l[ml][0]))
                    elif v not in values:
                        if _lc(v) in {_lc(x) for x in values}:
                            f.add("value_case_only", "%s %s (%s): %s = \"%s\" (model %s)" % (root, r["name"], kind, o, v, models_l[ml][0]))
                        else:
                            f.add("value_not_in_values", "%s %s (%s): %s = \"%s\" (model %s)" % (root, r["name"], kind, o, v, models_l[ml][0]))
            if ri is not None and not r["exists"]:
                f.add("root_info_no_class", "%s %s (model %s)" % (root, r["name"], ri["model"]))
            if ri is not None and ci is not None and r["exists"]:
                if _lc(ri["model"]) != _lc(ci["model"]):
                    f.add("both_infos_other_model", "%s %s: root \"%s\" / class \"%s\"" % (root, r["name"], ri["model"], ci["model"]))
                else:
                    f.add("both_infos_same_model", "%s %s: \"%s\"" % (root, r["name"], ri["model"]))
            if r["exists"] and r["scopeHiddenArsenal"] >= 1 and ci is not None and ci["model"] != "" and r.get("ownEntries", 1) == 0:
                f.add("hidden_empty_body", "%s %s" % (root, r["name"]))
        for ml, c in spellings.items():
            if len(c) > 1:
                f.add("model_case_variants", "%s %s" % (root, dict(c)))
        # models
        for mname, md in models.items():
            ml = _lc(mname)
            n_cls = len(idx.get(ml, ()))
            names = md["options"]
            if n_cls == 0 and not e._by_ci_model[root].get(ml) and not e._by_ri_model[root].get(ml):
                f.add("model_without_classes", "%s %s" % (root, mname))
            if len(names) > 40:
                f.add("idc_overflow", "%s %s: %d options" % (root, mname, len(names)))
            for o in names:
                od1 = e._opt1(md, o)
                od2 = e._conv.get(_lc(o))
                if od1 is None or not od1["values"]:
                    f.add("option_without_values", "%s %s >> %s (%s)" % (root, mname, o, "no option class" if od1 is None else "values[] empty"))
                    continue
                if len(od1["values"]) > 250:
                    f.add("idc_overflow", "%s %s >> %s: %d values" % (root, mname, o, len(od1["values"])))
                seen = set()
                for v in od1["values"]:
                    if v in seen:
                        f.add("values_duplicate", "%s %s >> %s: \"%s\"" % (root, mname, o, v))
                    seen.add(v)
                    if e._val_def(od1, v) is None and e._val_def(od2, v) is None:
                        f.add("value_without_class", "%s %s >> %s >> %s" % (root, mname, o, v))
            # tuples: replay getModelConfigs to see who loses
            var = e.variations(root, mname)
            winners = set(v for v in var.values() if v is not None)
            entries = []
            for r in e._by_ci_model[root].get(ml, ()):
                ok = r["scope"] == 2 and (r["scopeArsenal"] is None or r["scopeArsenal"] == 2) and (root != "CfgWeapons" or r["validWeapon"])
                if not ok:
                    f.add("filtered_class_info", "%s %s (model %s, scope %s, scopeArsenal %s, validWeapon %s)" % (
                        root, r["name"], mname, r["scope"], r["scopeArsenal"], r["validWeapon"]))
                    continue
                entries.append((tuple(e._info_text(r["classInfo"], n) for n in names), r["name"], True))
            for r in e._by_ri_model[root].get(ml, ()):
                entries.append((tuple(e._info_text(r["rootInfo"], n) for n in names), r["name"], r["exists"]))
            last = {}
            for tup, name, exists in entries:
                last[tup] = (name, exists)
            for tup, name, exists in entries:
                w = last[tup]
                if w[0] != name or not exists:
                    if not w[1] and exists:
                        f.add("tuple_erased", "%s %s: %s %s erased by missing class %s" % (root, mname, name, list(tup), w[0]))
                    elif exists and w[0] != name:
                        f.add("duplicate_tuple", "%s %s: %s loses %s to %s" % (root, mname, name, list(tup), w[0]))
            n_opts = len(names)
            stats["largest"].append((n_cls, n_opts, root, mname, len(var)))
            # reachability: a class of the model that no click can select
            hid = set()
            for m_exact, hmap in e._hidden_options.items():
                if _lc(m_exact) == ml:
                    hid.update(h["name"] for h in hmap.values() if h.get("ownEntries", 1) != 0)
            for r in idx.get(ml, ()):
                if r["name"] not in winners and r["name"] not in hid:
                    stats["unreachable"] += 1
    stats["largest"].sort(key=lambda t: (-t[0] * max(t[1], 1), -t[0], t[3]))
    stats["assumeClasses"] = assume
    return stats, f


def unreachable_classes(ds, e, limit=None):
    """[(root, model, class, reason)] classes with a model that are not the winner of any tuple (nor a hidden winner)"""
    out = []
    for root in ROOTS:
        idx = e.model_index(root)
        models_l = {_lc(k) for k in ds["models"].get(root, {})}
        for ml, recs in idx.items():
            var = e.variations(root, ml)
            winners = set(v for v in var.values() if v is not None)
            hid = set()
            for m_exact, hmap in e._hidden_options.items():
                if _lc(m_exact) == ml:
                    hid.update(h["name"] for h in hmap.values() if h.get("ownEntries", 1) != 0)
            for r in recs:
                if r["name"] in winners or r["name"] in hid:
                    continue
                if ml not in models_l:
                    reason = "model undefined (all its classes share the empty tuple)"
                elif not r["exists"]:
                    reason = "class does not exist"
                elif r["rootInfo"] is None and not (r["scope"] == 2 and (r["scopeArsenal"] is None or r["scopeArsenal"] == 2)):
                    reason = "fails CLASS_FILTER"
                elif r["rootInfo"] is None and root == "CfgWeapons" and not r["validWeapon"]:
                    reason = "fails isValidCfgWeapon"
                else:
                    reason = "tuple taken by a later class or erased"
                out.append((root, ml, r["name"], reason))
                if limit and len(out) >= limit:
                    return out
    return out
