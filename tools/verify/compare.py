#!/usr/bin/env python3
"""Compare the ACEX oracle with a second engine, or check the oracle alone.

    python -X utf8 -I tools/verify/compare.py [--dataset NAME ...] [--full] [--mirror tools/verify/axr_mirror.py] [--self]

The mirror module must offer
    class AxrEngine(dataset):  model_of, config_options, panel, list_rows, ingame_actions   (same signatures as AcexEngine;
                               `targets` holds zero or one class, values may carry an extra "why")
    def known_differences(root, cls, optname, value, acex_value_dict, axr_value_dict, context) -> str | None
If the module does not exist (or --self is given) the oracle runs alone: consistency checks and statistics.

Exit code 1 when there are unexplained differences (compare mode) or oracle inconsistencies (--self).
"""
import argparse
import importlib.util
import json
import os
import random
import sys
import time
from collections import Counter

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dataset as dataset_mod                 # noqa: E402
import analysis                               # noqa: E402
from acex_port import AcexEngine, _lc         # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
LOCAL = os.path.join(REPO, "local")
ROOTS = analysis.ROOTS
SAMPLE = 3000            # classes per model in the full-Arsenal scenario
SAMPLE_RESTRICTED = 300  # worn classes per model and restricted scenario
SAMPLE_INGAME = 300


def sample(recs, n, seed):
    """deterministic sample that keeps config order"""
    if n is None or len(recs) <= n:
        return list(recs)
    rng = random.Random("sample:" + seed)
    keep = sorted(rng.sample(range(len(recs)), n))
    return [recs[i] for i in keep]


def whitelists(engine, root, model_l, recs):
    """three deterministic restricted Arsenals of one model -> [(scenario name, frozenset of class names)]"""
    names = [r["name"] for r in recs]
    rng = random.Random("whitelist:" + model_l)
    k = max(1, len(names) // 10)
    out = [("wl_random10", frozenset(rng.sample(names, k))), ("wl_first5", frozenset(names[:5]))]
    # all classes with one option value: the first option that has more than one value among the classes,
    # the value of the first class
    tuples = [engine.config_options(root, n, model_l) for n in names]
    pick = None
    if tuples and tuples[0]:
        for oi in range(len(tuples[0])):
            if len({t[oi] for t in tuples}) > 1:
                pick = oi
                break
        if pick is None:
            pick = 0
        v0 = tuples[0][pick]
        out.append(("wl_one_value", frozenset(n for n, t in zip(names, tuples) if t[pick] == v0)))
    else:
        out.append(("wl_one_value", frozenset(names[:1])))
    return out


def model_factions(engine, root, model):
    out = []
    for o in engine.model_options(root, model):
        for v in o["values"]:
            for fct in v["faction"]:
                if isinstance(fct, str) and fct not in out:
                    out.append(fct)
    return out


# ----------------------------------------------------------------------------------------------- self mode

def run_self(ds, full, verbose=True):
    """Oracle alone: statistics, data checks, and invariants of its own answers. Returns number of inconsistencies."""
    t0 = time.time()
    e = AcexEngine(ds)
    stats, f = analysis.analyse(ds, e)
    name = ds["name"]
    problems = []
    n_panels = n_values = n_targets_exact = n_targets_weak = n_weak_multi = n_collisions = 0
    n_models = 0
    states = Counter()
    for root in ROOTS:
        idx = e.model_index(root)
        full_rows = e.list_rows(root)
        listed_models = Counter()
        for m, reps in full_rows["models"].items():
            listed_models[_lc(m)] += 1
            if not reps:
                problems.append("list_rows: model %s %s without representative" % (root, m))
        for ml, recs in idx.items():
            n_models += 1
            var = e.variations(root, ml)
            winners = {v for v in var.values() if v is not None}
            scen = [("full", None, "")]
            for fct in model_factions(e, root, ml)[:1]:
                scen.append(("faction:" + fct, None, fct))
            for wname, wl in whitelists(e, root, ml, recs):
                scen.append((wname, wl, ""))
            for sname, allowed, faction in scen:
                worn = sample(recs, None if full else (SAMPLE if sname == "full" else SAMPLE_RESTRICTED), ml + sname)
                for r in worn:
                    try:
                        panel = e.panel(root, r["name"], allowed, faction)
                    except Exception as ex:      # the oracle must never fail on data
                        problems.append("panel(%s, %s, %s) raised %r" % (root, r["name"], sname, ex))
                        continue
                    n_panels += 1
                    model = e.model_of(root, r["name"])
                    current = e.config_options(root, r["name"], model)
                    if len(panel) != len(current):
                        problems.append("panel/options length differ: %s %s" % (root, r["name"]))
                        continue
                    for oi, o in enumerate(panel):
                        for v in o["values"]:
                            n_values += 1
                            states[(v["shown"], v["checked"], v["enabled"], v["exact"])] += 1
                            if v.get("idc_collision"):
                                n_collisions += 1
                            t = v["targets"]
                            if not t:
                                continue
                            if not (v["shown"] and v["enabled"]):
                                problems.append("target on a hidden/disabled button: %s %s %s=%s" % (root, r["name"], o["name"], v["name"]))
                            if v.get("idc_collision"):
                                continue
                            if v["exact"]:
                                n_targets_exact += 1
                                preview = list(current)
                                preview[oi] = v["name"]
                                if len(t) != 1 or e.find_config(root, model, preview) != t[0]:
                                    problems.append("exact target mismatch: %s %s %s=%s -> %s" % (root, r["name"], o["name"], v["name"], t))
                            else:
                                n_targets_weak += 1
                                if len(t) > 1:
                                    n_weak_multi += 1
                                for cand in t:
                                    if cand not in winners:
                                        problems.append("weak target is no variation: %s %s -> %s" % (root, r["name"], cand))
                                        break
            for r in sample(recs, None if full else SAMPLE_INGAME, ml + "ingame"):
                try:
                    e.ingame_actions(root, r["name"])
                except Exception as ex:
                    problems.append("ingame_actions(%s, %s) raised %r" % (root, r["name"], ex))
    if verbose:
        print("== %s  (oracle alone, %.1f s)" % (name, time.time() - t0))
        print("   models %d (%s)   classes %d (%s)   classes with a model %d" % (
            sum(stats["models"].values()), ", ".join("%s %d" % (r[3:], stats["models"][r]) for r in ROOTS),
            sum(stats["classes"].values()), ", ".join("%s %d" % (r[3:], stats["classes"][r]) for r in ROOTS),
            sum(stats["with_model"].values())))
        print("   models with classes %d, panels %d, buttons %d, exact clicks %d, weak clicks %d (%d with several candidates), idc collisions %d" % (
            n_models, n_panels, n_values, n_targets_exact, n_targets_weak, n_weak_multi, n_collisions))
        reasons = Counter(x[3] for x in analysis.unreachable_classes(ds, e))
        print("   classes with a model that no click can select: %d" % sum(reasons.values()))
        for reason, n in reasons.most_common():
            print("      %-55s %d" % (reason, n))
        for kind, label in analysis.DEFECTS.items():
            if f.count[kind]:
                print("   %-78s %d" % (label, f.count[kind]))
                for ex in f.examples[kind]:
                    print("        " + ex)
        meta = ds.get("meta", {})
        for key, label in (("dupClasses", "class defined twice in one source file (first kept)"),
                           ("debinDuplicates", "member twice in the binarized config (first kept by debin)"),
                           ("missingIncludes", "#include not found"), ("parseErrors", "parse errors")):
            if meta.get(key):
                print("   %-78s %d" % (label, len(meta[key])))
        if meta.get("nonTextInfoValues", {}).get("count"):
            print("   %-78s %d" % ("info property that is not text", meta["nonTextInfoValues"]["count"]))
        if problems:
            print("   ORACLE INCONSISTENCIES: %d" % len(problems))
            for p in problems[:20]:
                print("      " + p)
        else:
            print("   oracle invariants: ok")
    return len(problems)


# ----------------------------------------------------------------------------------------------- compare mode

class Tally:
    def __init__(self, ds_name, known):
        self.ds = ds_name
        self.known = known
        self.comparisons = 0
        self.equal = 0
        self.intentional = Counter()
        self.unexplained = []
        self.by_kind = Counter()

    def same(self, n=1):
        self.comparisons += n
        self.equal += n

    def diff(self, root, cls, optname, value, a, b, context, what):
        self.comparisons += 1
        name = None
        try:
            name = self.known(root, cls, optname, value, a, b, context)
        except Exception as ex:
            name = None
            context = dict(context, known_differences_error=repr(ex))
        if name:
            self.intentional[name] += 1
        else:
            self.by_kind[what] += 1
            self.unexplained.append({"dataset": self.ds, "what": what, "root": root, "class": cls, "option": optname,
                                     "value": value, "acex": a, "axr": b, "context": context})


def _ctx(ds, model, scenario, allowed, faction, kind):
    return {"dataset": ds, "model": model, "scenario": scenario, "faction": faction, "kind": kind,
            "allowed": None if allowed is None else (sorted(allowed) if len(allowed) <= 50 else "%d classes" % len(allowed))}


def compare_panel(t, root, cls, pa, pb, ctx):
    na, nb = [o["name"] for o in pa], [o["name"] for o in pb]
    if na != nb:
        t.diff(root, cls, None, None, na, nb, ctx, "option list")
        return
    t.same()
    for oa, ob in zip(pa, pb):
        va, vb = [v["name"] for v in oa["values"]], [v["name"] for v in ob["values"]]
        if va != vb:
            t.diff(root, cls, oa["name"], None, va, vb, ctx, "value list")
            # still compare the values both sides have, by name (first occurrence)
            bmap = {}
            for v in ob["values"]:
                bmap.setdefault(v["name"], v)
            pairs = [(v, bmap[v["name"]]) for v in oa["values"] if v["name"] in bmap]
        else:
            t.same()
            pairs = zip(oa["values"], ob["values"])
        for a, b in pairs:
            bad = []
            for key in ("shown", "checked", "enabled", "exact"):
                if bool(a.get(key)) != bool(b.get(key)):
                    bad.append(key)
            ta, tb = a.get("targets") or [], b.get("targets") or []
            if not ((not ta and not tb) or (len(tb) == 1 and tb[0] in ta)):
                bad.append("target")
            if va == vb and a.get("idc_index") != b.get("idc_index", a.get("idc_index")):
                bad.append("idc_index")
            if bad:
                t.diff(root, cls, oa["name"], a["name"], a, b, dict(ctx, differs=bad), "value: " + "+".join(bad))
            else:
                t.same()


def compare_rows(t, root, worn, ra, rb, ctx):
    ma, mb = ra["models"], rb["models"]
    # A model spelled with different case on the two sides (the mod under test names a model by the class name in
    # XtdGearModels, ACEX by the text in the info) is the same row when each side has ONE spelling of it:
    # compare the row under ACEX's spelling. Several spellings on one side stay separate (ACEX: separate rows).
    la, lb = {}, {}
    for k in ma:
        la.setdefault(_lc(k), []).append(k)
    for k in mb:
        lb.setdefault(_lc(k), []).append(k)
    mb = dict(mb)
    for low, ks in lb.items():
        if len(ks) == 1 and len(la.get(low, ())) == 1 and ks[0] != la[low][0]:
            mb[la[low][0]] = mb.pop(ks[0])
    for m in sorted(set(ma) | set(mb)):
        a, b = ma.get(m), mb.get(m)
        if a is None or b is None:
            t.diff(root, worn, None, None, a, b, dict(ctx, model=m), "list row: model only on one side")
            continue
        b = [b] if isinstance(b, str) else list(b)
        if len(b) == 1 and b[0] in a:
            t.same()
        else:
            t.diff(root, worn, None, None, a, b, dict(ctx, model=m), "list row: representative")
    pa, pb = sorted(ra["plain"]), sorted(rb["plain"])
    if pa == pb:
        t.same()
    else:
        only_a, only_b = sorted(set(pa) - set(pb)), sorted(set(pb) - set(pa))
        t.diff(root, worn, None, None, only_a[:50], only_b[:50], dict(ctx, onlyAcex=len(only_a), onlyAxr=len(only_b)), "list rows: plain")


def compare_ingame(t, root, cls, aa, ab, ctx):
    ka = [(a["option"], a["value"], a["target"]) for a in aa]
    kb = [(a["option"], a["value"], a["target"]) for a in ab]
    if ka != kb:
        t.diff(root, cls, None, None, aa, ab, ctx, "ingame actions")
        return
    t.same()
    for a, b in zip(aa, ab):
        if "label_source" in b and a["label_source"] != b["label_source"]:
            t.diff(root, cls, a["option"], a["value"], a, b, ctx, "ingame label")
        else:
            t.same()


def run_compare(ds, mirror, full, verbose=True):
    t0 = time.time()
    name = ds["name"]
    oracle = AcexEngine(ds)
    other = mirror.AxrEngine(ds)
    known = getattr(mirror, "known_differences", lambda *a, **k: None)
    t = Tally(name, known)
    n_models = n_classes = 0
    for root in ROOTS:
        idx = oracle.model_index(root)
        # list rows: full Arsenal, nothing worn
        compare_rows(t, root, "", oracle.list_rows(root), other.list_rows(root), _ctx(name, None, "full", None, "", "list_rows"))
        for ml, recs in idx.items():
            n_models += 1
            n_classes += len(recs)
            scen = [("full", None, "")]
            for fct in model_factions(oracle, root, ml)[:1]:
                scen.append(("faction:" + fct, None, fct))
            wls = whitelists(oracle, root, ml, recs)
            for wname, wl in wls:
                scen.append((wname, wl, ""))
            for sname, allowed, faction in scen:
                worn = sample(recs, None if full else (SAMPLE if sname == "full" else SAMPLE_RESTRICTED), ml + sname)
                ctx = _ctx(name, ml, sname, allowed, faction, "panel")
                for r in worn:
                    c = r["name"]
                    ma, mb = oracle.model_of(root, c), other.model_of(root, c)
                    if ma != mb:
                        t.diff(root, c, None, None, ma, mb, dict(ctx, kind="model_of"), "model_of")
                        if _lc(ma) != _lc(mb):
                            continue
                        # same model, other spelling: the panel is still compared
                    ca, cb = oracle.config_options(root, c, ma), other.config_options(root, c, mb)
                    if ca != cb:
                        t.diff(root, c, None, None, ca, cb, dict(ctx, kind="config_options"), "config_options")
                    else:
                        t.same()
                    compare_panel(t, root, c, oracle.panel(root, c, allowed, faction), other.panel(root, c, allowed, faction), ctx)
            # list rows: worn = first class of the model, full Arsenal and the first whitelist
            first = recs[0]["name"]
            for sname, allowed in [("full", None)] + [(w[0], w[1]) for w in wls[:1]]:
                compare_rows(t, root, first, oracle.list_rows(root, allowed, first), other.list_rows(root, allowed, first),
                             _ctx(name, ml, sname, allowed, "", "list_rows"))
            for r in sample(recs, None if full else SAMPLE_INGAME, ml + "ingame"):
                c = r["name"]
                compare_ingame(t, root, c, oracle.ingame_actions(root, c), other.ingame_actions(root, c),
                               _ctx(name, ml, "ingame", None, "", "ingame_actions"))
    path = os.path.join(LOCAL, "verify_diff_%s.jsonl" % name)
    os.makedirs(LOCAL, exist_ok=True)
    with open(path, "w", encoding="utf-8") as fh:
        for d in t.unexplained:
            fh.write(json.dumps(d, ensure_ascii=False, default=str) + "\n")
    if verbose:
        print("== %s  (%.1f s)" % (name, time.time() - t0))
        print("   models %d   classes %d   comparisons %d   equal %d   intentional %d   UNEXPLAINED %d" % (
            n_models, n_classes, t.comparisons, t.equal, sum(t.intentional.values()), len(t.unexplained)))
        for k, n in t.intentional.most_common():
            print("      intentional  %-50s %d" % (k, n))
        for k, n in t.by_kind.most_common():
            print("      unexplained  %-50s %d" % (k, n))
        for d in t.unexplained[:20]:
            print("      " + json.dumps(d, ensure_ascii=False, default=str))
        if t.unexplained:
            print("   all unexplained differences: " + os.path.relpath(path, REPO))
    return len(t.unexplained)


def load_mirror(path):
    spec = importlib.util.spec_from_file_location("axr_mirror", path)
    mod = importlib.util.module_from_spec(spec)
    sys.modules["axr_mirror"] = mod
    spec.loader.exec_module(mod)
    return mod


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--dataset", nargs="+", default=None, help="dataset names (default: all)")
    ap.add_argument("--full", action="store_true", help="every class of every model instead of the samples")
    ap.add_argument("--mirror", default=os.path.join(HERE, "axr_mirror.py"), help="module with AxrEngine and known_differences")
    ap.add_argument("--self", dest="self_mode", action="store_true", help="run the oracle alone even if the mirror exists")
    ap.add_argument("--rebuild", action="store_true", help="rebuild the datasets first")
    args = ap.parse_args(argv)
    names = args.dataset or dataset_mod.ALL
    bad = [n for n in names if n not in dataset_mod.ALL]
    if bad:
        print("unknown dataset(s): " + ", ".join(bad))
        return 2
    mirror = None
    if not args.self_mode:
        if os.path.isfile(args.mirror):
            mirror = load_mirror(args.mirror)
        else:
            print("mirror %s not found: running the oracle alone (--self)" % os.path.relpath(args.mirror, REPO))
    if args.rebuild:
        dataset_mod.build(names)
    bad_total = 0
    for n in names:
        try:
            ds = dataset_mod.load_dataset(n)
        except FileNotFoundError:
            print("== %s: not built (source missing?)" % n)
            bad_total += 1
            continue
        bad_total += run_self(ds, args.full) if mirror is None else run_compare(ds, mirror, args.full)
    print("\n%s: %d" % ("oracle inconsistencies" if mirror is None else "UNEXPLAINED differences", bad_total))
    return 1 if bad_total else 0


if __name__ == "__main__":
    sys.exit(main())
