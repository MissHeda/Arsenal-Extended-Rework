"""Checks the blocker hint (addons/core/functions/fn_blocker.sqf) against the panels it talks about.

    python -X utf8 -I tools/verify/blocker_check.py [--dataset NAME ...] [--classes 40] [--samples 3]

The search is mirrored line by line. Its answers are then replayed through AxrEngine.panel(), the mirror of what
the player sees: every button a hint names must be clickable at that moment, and after the last one the wanted value
must be free. For models with up to EXHAUSTIVE items a second, plain search over panel() says whether the way
is the shortest one and whether "no way" is true. Exit code 1 when a hint is wrong.
"""
import argparse
import os
import random
import sys
import time
from collections import Counter

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dataset as dataset_mod                                  # noqa: E402
from axr_mirror import AxrEngine, _lc                          # noqa: E402
from compare import whitelists                                 # noqa: E402

LIMIT = 6000
WAYS = 16
EXHAUSTIVE = 400
ROOTS = ["CfgWeapons", "CfgVehicles", "CfgGlasses"]


def blocker(e, rec, ids, cells, always, opt, value, allowed, goals=None):
    """fn_blocker.sqf -> (kind, data, missing, lookups); goals: texture mode [(option index, value), ...]"""
    mode = allowed[0] if allowed else 0

    def ok(c):
        if mode == 0:
            return True
        if mode == 1:
            return (c not in allowed[1]) or (c in allowed[2])
        return c in allowed[1]

    def exists(t):
        c = rec.hidden.get(t, "")
        if c != "" and ok(c):
            return True
        c = rec.by_tuple.get(t, "")
        return c != "" and ok(c)

    start = tuple(ids)
    put = lambda t, o, v: t[:o] + (v,) + t[o + 1:]             # noqa: E731
    gids = None
    if goals is not None:
        gids = [(ri, next((k for k, s in enumerate(rec.strings[ri]) if _lc(s) == _lc(rv)), -1)) for ri, rv in goals]
        if any(g < 0 for _, g in gids):
            return "none", [], False, 0
        opt, want, missing = -1, -1, False
    else:
        want = rec.intern[opt].get(value, -1)
        if want < 0:
            return "none", [], False, 0
        direct = put(start, opt, want)
        missing = direct in rec.by_tuple or direct in rec.hidden

    def goal(to):
        if gids is not None:
            return all(to[ri] == g for ri, g in gids)
        return exists(put(to, opt, want))
    clicks = [(oi, rec.intern[oi].get(v, -1), v, always[oi]) for oi, v in cells]
    clicks = [c for c in clicks if c[1] >= 0 and (c[0] != opt or c[1] != want)]
    jump_cost = max(30, sum(len(s) for s in rec.strings))
    left = LIMIT
    seen, level, ways = {start}, [(start, [])], []
    exhausted = False
    for depth in range(1, 6):
        nxt = []
        for jump in (False, True):
            for t, path in level:
                for oi, i, v, alw in clicks:
                    if left <= 0 or (depth > 1 and len(ways) >= WAYS):
                        break
                    if t[oi] == i or (jump and not alw):
                        continue
                    to = put(t, oi, i)
                    left -= 1
                    exact = exists(to)
                    if jump:
                        if exact:
                            to = None
                        left -= jump_cost
                        c = e._find(rec, list(t), oi, v, 2, allowed)[0]
                        to = tuple(e._tuple_of(rec, c)[1]) if c != "" else None
                    elif not exact:
                        to = None
                    if to is None or to in seen:
                        continue
                    seen.add(to)
                    changes = [(k, rec.strings[k][x]) for k, x in enumerate(to) if jump and k != oi and x >= 0 and x != t[k]]
                    way = path + [(oi, v, changes)]
                    left -= 1
                    if goal(to):
                        ways.append(way)
                    else:
                        nxt.append((to, way))
            if ways:
                break
        if not ways and not nxt and left > 0:
            exhausted = True
        if ways or not nxt or left <= 0:
            break
        level = nxt
    if ways:
        if len(ways[0]) > 1:
            def score(w):
                s, seen_o = 0, []
                for oi, _, ch in w:
                    s += (30 if seen_o[-1] == oi else 100) if oi in seen_o else 0
                    seen_o.append(oi)
                    s += (10 + len(ch)) if ch else 0
                return s
            ways = [min(ways, key=score)]      # first of the lowest score, as the SQF
        return "path", ways, missing, LIMIT - left
    if gids is not None:
        return ("none" if exhausted else "limit"), [], False, LIMIT - left
    c = e._find(rec, list(start), opt, value, 2, allowed)[0]
    if c == "":
        known = want in rec.first[opt]
        return ("absent" if mode != 0 and known else "none"), [], missing, LIMIT - left
    near = list(e._tuple_of(rec, c)[1])
    again = True
    while again:
        again = False
        for oi, v in enumerate(start):
            if oi != opt and v >= 0 and near[oi] != v:
                old, near[oi] = near[oi], v
                if exists(tuple(near)):
                    again = True
                else:
                    near[oi] = old
    differ = [(oi, rec.strings[oi][v]) for oi, v in enumerate(near) if oi != opt and v != start[oi] and v >= 0]
    return "apart", (exhausted, differ, tuple(near)), missing, LIMIT - left


def visible(v):
    """fn_uiHint.sqf: _fnc_visible"""
    text = v["label"] or v.get("description") or ""
    end = text.find("\\n")
    if end > 0:
        text = text[:end]
    short = ""
    for w in text.split():
        if len(short) + len(w) > 48:
            short += " ..."
            break
        short = (short + " " + w) if short else w
    return short or v["name"]


def names(defs):
    def option(i):
        return defs[i][0]["label"] or defs[i][0]["name"]

    def value(i, n):
        vals = defs[i][1]
        hit = [v for v in vals if _lc(v["name"]) == _lc(n)]
        if not hit:
            return n
        text = visible(hit[0])
        return "%s (%s)" % (text, n) if sum(_lc(visible(v)) == _lc(text) for v in vals) > 1 else text
    return option, value


def hint(defs, values, kind, data, missing, opt):
    """the German text of fn_uiHint.sqf"""
    option, value = names(defs)
    pairs = lambda l: ", ".join("%s: %s" % (option(i), value(i, n)) for i, n in l if n != "")     # noqa: E731
    out = ["Diese Kombination gibt es in diesem Arsenal nicht"] if missing else []
    if kind == "path":
        if len(data[0]) == 1:
            groups = {}
            for ((i, n, _),) in data:
                groups.setdefault(i, []).append(n)
            groups = list(groups.items())[:3]
            if not missing:
                out.append("Nicht mit %s" % pairs([(i, values[i]) for i, _ in groups]))
            for k, (i, ns) in enumerate(groups):
                out.append("%s %s auf %s stellen" % ("Oder" if k else "Erst", option(i),
                                                      " oder ".join(value(i, n) for n in ns[:4]) + (" ..." if len(ns) > 4 else "")))
        else:
            if not missing:
                now = pairs([(i, values[i]) for i in dict.fromkeys(i for i, _, _ in data[0] if i != opt)])
                if now:
                    out.append("Nicht mit %s" % now)
            runs = []
            for i, n, ch in data[0]:
                if runs and runs[-1][0] == i:
                    runs[-1][1].append(n)
                    runs[-1][2].extend(ch)
                else:
                    runs.append([i, [n], list(ch)])
            for k, (i, ns, ch) in enumerate(runs):
                if len(ns) == 1:
                    line = "%d. %s auf %s stellen" % (k + 1, option(i), value(i, ns[0]))
                else:
                    line = "%d. %s nacheinander auf %s stellen" % (k + 1, option(i), ", ".join(value(i, n) for n in ns))
                also = {}
                for o, v in ch:
                    if o != i:
                        also[o] = v
                also = list(also.items())
                if also:
                    line += " (ändert dabei %s%s)" % (pairs(also[:2]), ", ..." if len(also) > 2 else "")
                out.append(line)
    elif kind == "apart":
        out.append("Gibt es zum Beispiel mit %s" % (pairs(data[1][:4]) + (", ..." if len(data[1]) > 4 else "")))
        if data[0]:
            out.append("Nicht erreichbar, indem man eine Option nach der anderen umstellt")
    else:
        out = [kind]
    return out


def field(panel, oi, value):
    return next((v for v in panel[oi]["values"] if v["name"] == value and v["shown"]), None)


def shortest(e, root, cls, oi, value, allowed, depth):
    """plain search over what the panels offer: clicks until the field is free (None = not within depth)"""
    seen, level = {cls}, [cls]
    for d in range(1, depth + 1):
        nxt = []
        for c in level:
            for o, opt in enumerate(e.panel(root, c, allowed)):
                for v in opt["values"]:
                    if (o == oi and v["name"] == value) or not v["shown"] or not v["targets"] or v["targets"][0] in seen:
                        continue
                    to = v["targets"][0]
                    seen.add(to)
                    f = field(e.panel(root, to, allowed), oi, value)
                    if f and f["enabled"]:
                        return d
                    nxt.append(to)
        if not nxt:
            return None
        level = nxt
    return None


def run(name, n_classes, n_samples):
    ds = dataset_mod.load_dataset(name)
    e = AxrEngine(ds)
    count, wrong, samples, most, t0 = Counter(), [], [], 0, time.time()
    for key, rec in e._models.items():
        if len(rec.by_tuple) < 2:
            continue
        root = rec.root
        listed = [c for c in rec.by_tuple.values()]
        scen = [("full", None)]
        if len(listed) <= 20000:
            scen += whitelists(e, root, _lc(rec.name), [{"name": c} for c in sorted(listed)])
        for sname, allowed in scen:
            pool = sorted(listed if allowed is None else allowed)
            rng = random.Random(key + sname)
            some = rng.sample(pool, min(n_classes if allowed is None else max(4, n_classes // 4), len(pool)))
            if allowed is not None and len(allowed) < len(listed):
                some += rng.sample(sorted(set(listed) - set(allowed)), 1)      # wearing something foreign
            for cls in some:
                m = e._model_rec(root, cls)
                if m is None or m[0] is not rec:
                    continue
                values, ids = e._tuple_of(rec, cls)
                panel = e.panel(root, cls, allowed)
                source, cfg_tab, source_set, per_model, full = e._tab(root, allowed)
                lst = per_model.get(rec.key, [])
                alw = [1, cfg_tab, source_set, lst, full]
                defs = e._options(rec, e._present(rec, 1, lst, full))
                always = [bool(d["alwaysSelectable"]) for d, _ in defs]
                cells = [(oi, v["name"]) for oi, o in enumerate(panel) for v in o["values"] if v["shown"]]
                # texture mode: two values of two options as requires[] (no real data in the datasets)
                if len(panel) >= 2:
                    for _ in range(3):
                        o1, o2 = rng.sample(range(len(panel)), 2)
                        c1 = [v["name"] for v in panel[o1]["values"] if v["shown"]]
                        c2 = [v["name"] for v in panel[o2]["values"] if v["shown"]]
                        if not c1 or not c2:
                            continue
                        req = [(o1, rng.choice(c1)), (o2, rng.choice(c2))]
                        gids = [(ri, rec.intern[ri].get(rv, -1)) for ri, rv in req]
                        if all(ids[ri] == g for ri, g in gids):
                            continue
                        kind, data, _, _ = blocker(e, rec, ids, cells, always, -1, "", alw, req)
                        count["tex " + kind] += 1
                        if kind == "path":
                            cur = cls
                            for so, sv, _ in data[0]:
                                f = field(e.panel(root, cur, allowed), so, sv)
                                if not f or not f["targets"]:
                                    wrong.append(("tex step not clickable", sname, cls, req, data[0]))
                                    break
                                cur = f["targets"][0]
                            else:
                                got = e._tuple_of(rec, cur)[1]
                                if not all(got[ri] == g for ri, g in gids):
                                    wrong.append(("tex goal not reached", sname, cls, req, data[0]))
                        elif kind == "none" and len(listed) <= EXHAUSTIVE:
                            seen_c, level_c, found = {cls}, [cls], False
                            for _d in range(12):
                                nxt_c = []
                                for c in level_c:
                                    for o, op in enumerate(e.panel(root, c, allowed)):
                                        for v in op["values"]:
                                            if v["shown"] and v["targets"] and v["targets"][0] not in seen_c:
                                                tc = v["targets"][0]
                                                seen_c.add(tc)
                                                got = e._tuple_of(rec, tc)[1]
                                                if all(got[ri] == g for ri, g in gids):
                                                    found = True
                                                nxt_c.append(tc)
                                level_c = nxt_c
                                if found or not level_c:
                                    break
                            if found:
                                wrong.append(("tex there is a way", sname, cls, req))
                for oi, o in enumerate(panel):
                    for v in o["values"]:
                        if not v["shown"] or v["enabled"]:
                            continue
                        kind, data, missing, used = blocker(e, rec, ids, cells, always, oi, v["name"], alw)
                        most = max(most, used)
                        tag = kind if kind != "path" else "path %d" % len(data[0])
                        if kind == "path" and len({s[0] for s in data[0]}) < len(data[0]):
                            count["option twice"] += 1
                            merged = [s[0] for k, s in enumerate(data[0]) if k == 0 or s[0] != data[0][k - 1][0]]
                            if len(set(merged)) < len(merged):
                                count["option twice, not in a row"] += 1
                        count[tag] += 1
                        count[("full " if allowed is None else "restricted ") + tag.split()[0]] += 1
                        where = (sname, cls, o["name"], v["name"], kind, data)
                        if kind == "path":
                            for way in data:
                                cur = cls
                                for so, sv, _ in way:
                                    f = field(e.panel(root, cur, allowed), so, sv)
                                    if not f or not f["targets"]:
                                        wrong.append(("step not clickable",) + where)
                                        break
                                    cur = f["targets"][0]
                                else:
                                    f = field(e.panel(root, cur, allowed), oi, v["name"])
                                    if not f or not f["enabled"]:
                                        wrong.append(("still grey",) + where)
                        elif kind == "apart":
                            c = rec.hidden.get(data[2]) or rec.by_tuple.get(data[2])
                            if not c or e._tuple_of(rec, c)[0][oi] != v["name"]:
                                wrong.append(("no such item",) + where)
                        if len(listed) <= EXHAUSTIVE and count["checked"] < 4000:
                            count["checked"] += 1
                            best = shortest(e, root, cls, oi, v["name"], allowed, 12)
                            mine = len(data[0]) if kind == "path" else None
                            if kind == "path" and best != mine:
                                wrong.append(("not the shortest (%s)" % best,) + where)
                            if kind != "path" and best is not None and not (kind == "apart" and not data[0]):
                                wrong.append(("there is a way (%s)" % best,) + where)
                        samples.append((tag, cls, o["label"] if "label" in o else defs[oi][0]["label"], visible(
                            next(x for x in defs[oi][1] if x["name"] == v["name"])), hint(defs, values, kind, data, missing, oi)))
    print("== %s: %s, most lookups %d, WRONG %d (%.0f s)" % (name, dict(sorted(count.items())), most, len(wrong), time.time() - t0))
    rng = random.Random(1)
    for tag in sorted({s[0] for s in samples}):
        part = [s for s in samples if s[0] == tag]
        for s in rng.sample(part, min(n_samples, len(part))):
            print("   [%s] %s | %s -> %s\n        %s" % (s[0], s[1], s[2], s[3], "\n        ".join(s[4])))
    for w in wrong[:10]:
        print("   WRONG", w)
    return len(wrong)


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--dataset", nargs="*", default=["bwsk_weapons", "compat_rhs", "compat_acebi", "compat_usp", "bwsk_gear"])
    ap.add_argument("--classes", type=int, default=40)
    ap.add_argument("--samples", type=int, default=3)
    ap.add_argument("--ways", type=int, default=16)
    a = ap.parse_args()
    WAYS = a.ways
    sys.exit(1 if sum(run(n, a.classes, a.samples) for n in a.dataset) else 0)
