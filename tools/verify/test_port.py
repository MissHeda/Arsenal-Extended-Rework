#!/usr/bin/env python3
"""Unit tests of the ACEX port on a tiny hand-made dataset.

    python -X utf8 -I tools/verify/test_port.py

Each test names the SQF behaviour it pins down. No test framework needed; exit code 1 on failure.
"""
import os
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cfg                                    # noqa: E402
from acex_port import AcexEngine              # noqa: E402

W, V, G = "CfgWeapons", "CfgVehicles", "CfgGlasses"


def info(model, **values):
    return {"model": model, "values": dict(values), "modelIsText": True}


def cls(name, ci=None, ri=None, ri_index=None, exists=True, scope=2, sa=None, hidden=0, valid=True, listed=True, own=5):
    return {"name": name, "exists": exists, "scope": scope, "scopeArsenal": sa, "scopeHiddenArsenal": hidden,
            "validWeapon": valid, "aceListed": listed, "classInfo": ci, "rootInfo": ri, "rootInfoIndex": ri_index,
            "ownEntries": own, "displayName": name, "picture": "", "model3d": "", "mass": None, "itemType": None,
            "parent": "", "addon": "test"}


def opt(values, changeingame=None, always=None, label=None, valuedefs=None, **raw):
    return {"values": list(values), "changeingame": changeingame, "alwaysSelectable": always, "label": label,
            "valuedefs": valuedefs or {}, "raw": dict(raw)}


def model(options, **optdefs):
    return {"options": list(options), "textureoptions": [], "optdefs": optdefs, "props": {"options": list(options)}}


def make():
    models = {W: {
        # last tuple wins / both infos / missing class
        "Helm": model(["camo", "size"], camo=opt(["blk", "grn", "tan"]), size=opt(["s", "l"])),
        # alwaysSelectable from Conventional, sparse combinations
        "Vest": model(["camo", "pouch"], camo=opt(["blk", "grn"]), pouch=opt(["none", "med", "radio"])),
        # hidden classes
        "Hid": model(["camo"], camo=opt(["blk", "grn"])),
        # case difference between info and values[]
        "Case": model(["camo"], camo=opt(["black", "green"])),
        # restricted Arsenal, changeingame, faction, duplicate values
        "Cap": model(["camo", "flip", "side"],
                     camo=opt(["blk", "grn", "tan", "grn"]),
                     flip=opt(["up", "down"], changeingame=1,
                              valuedefs={"down": {"itemingame": "ToolKit", "actionLabel": "Flip down"},
                                         "up": {"changeingame": 0}}),
                     side=opt(["all", "nato", "csat"], valuedefs={"nato": {"faction": ["BLU_F"]}, "csat": {"faction": ["OPF_F"]}})),
        "hid": model(["x"]),   # never reached: config lookup of "Hid" is case-insensitive, this key collides on purpose
    }, V: {
        "Hid": model(["camo"], camo=opt(["blk", "grn"])),
    }, G: {}}
    del models[W]["hid"]
    conv = {"pouch": opt([], always=1, label="Pouch"), "camo": opt(["never", "used"], label="Camo")}
    classes = {W: [
        # --- Helm
        cls("H_blk_s", ci=info("Helm", camo="blk", size="s")),
        cls("H_blk_s_dup", ci=info("Helm", camo="blk", size="s")),          # same tuple, later in config: wins
        cls("H_grn_s", ci=info("Helm", camo="grn", size="s")),
        cls("H_grn_s_root", ri=info("Helm", camo="grn", size="s"), ri_index=0),   # root info after class infos: wins
        cls("H_tan_s", ci=info("Helm", camo="tan", size="s")),
        cls("H_tan_s_ghost", ri=info("Helm", camo="tan", size="s"), ri_index=1, exists=False),   # configNull erases the tuple
        cls("H_blk_l_scope1", ci=info("Helm", camo="blk", size="l"), scope=1),    # CLASS_FILTER drops it
        cls("H_grn_l_sa0", ci=info("Helm", camo="grn", size="l"), sa=0),          # scopeArsenal number != 2
        cls("H_tan_l_invalid", ci=info("Helm", camo="tan", size="l"), valid=False),   # isValidCfgWeapon
        cls("H_both", ci=info("Vest", camo="grn", pouch="radio"), ri=info("Helm", camo="tan", size="l"), ri_index=2),
        cls("H_root_scope0", ri=info("Helm", camo="blk", size="l"), ri_index=3, scope=0),   # root infos are not filtered
        # --- Vest (alwaysSelectable pouch)
        cls("V_blk_none", ci=info("Vest", camo="blk", pouch="none")),
        cls("V_blk_med", ci=info("Vest", camo="blk", pouch="med")),
        cls("V_grn_none", ci=info("Vest", camo="grn", pouch="none")),
        cls("V_grn_med", ci=info("Vest", camo="grn", pouch="med")),
        # --- Hid
        cls("X_blk", ci=info("Hid", camo="blk")),
        cls("X_blk_hidden", ci=info("Hid", camo="blk"), hidden=1, scope=1, listed=False),
        cls("X_grn", ci=info("Hid", camo="grn")),
        cls("X_grn_hidden_empty", ci=info("Hid", camo="grn"), hidden=1, scope=1, own=0, listed=False),
        # --- Case
        cls("C_black", ci=info("Case", camo="Black")),
        cls("C_green", ci=info("Case", camo="green")),
        # --- Cap
        cls("Cap_blk_up", ci=info("Cap", camo="blk", flip="up", side="all")),
        cls("Cap_blk_down", ci=info("Cap", camo="blk", flip="down", side="all")),
        cls("Cap_grn_up", ci=info("Cap", camo="grn", flip="up", side="all")),
        cls("Cap_grn_down", ci=info("Cap", camo="grn", flip="down", side="all")),
        cls("Cap_tan_up", ci=info("Cap", camo="tan", flip="up", side="nato")),
        cls("Cap_tan_up_csat", ci=info("Cap", camo="tan", flip="up", side="csat")),
        cls("Plain", listed=True),
        cls("Cap_unlisted", ci=info("Cap", camo="tan", flip="down", side="nato"), listed=False),
        # model spelled in another case: separate HashMap bucket, same config model
        cls("Cap_other_case", ci=info("CAP", camo="tan", flip="up", side="all")),
    ], V: [
        cls("B_blk", ci=info("Hid", camo="blk")),
        cls("B_blk_hidden", ci=info("Hid", camo="blk"), hidden=2, scope=0, listed=False),
    ], G: []}
    return {"name": "unit", "models": models, "conventional": conv, "classes": classes}


def by_name(panel):
    return {o["name"]: {v["name"]: v for v in o["values"]} for o in panel}


FAILED = []


def check(name, got, want):
    if got != want:
        FAILED.append(name)
        print("FAIL %s\n   got:  %r\n   want: %r" % (name, got, want))
    else:
        print("ok   " + name)


def main():
    e = AcexEngine(make())

    # gi/fnc_getVariations.sqf:13 last tuple wins: per-class infos in config order, then root XtdGearInfos entries
    var = e.variations(W, "Helm")
    check("last class with a tuple wins", var[("blk", "s")], "H_blk_s_dup")
    check("root info wins over class info", var[("grn", "s")], "H_grn_s_root")
    check("root info of a missing class stores configNull", var[("tan", "s")], None)
    check("CLASS_FILTER / isValidCfgWeapon drop class infos, root infos are unfiltered",
          (var.get(("blk", "l")), var.get(("grn", "l")), var.get(("tan", "l"))), ("H_root_scope0", None, "H_both"))
    check("model name lookup ignores case", e.variations(W, "helm") is e.variations(W, "HELM"), True)

    p = by_name(e.panel(W, "H_blk_s"))
    check("exact target", p["camo"]["grn"]["targets"], ["H_grn_s_root"])
    check("tuple erased by a missing class: disabled, no target",
          (p["camo"]["tan"]["enabled"], p["camo"]["tan"]["exact"], p["camo"]["tan"]["targets"]), (False, False, []))
    check("checked value has no target", (p["camo"]["blk"]["checked"], p["camo"]["blk"]["targets"]), (True, []))
    check("the worn class itself is not the tuple's winner", p["camo"]["blk"]["exact"], True)
    check("idc", (p["size"]["l"]["idc"], p["size"]["l"]["idc_index"]), (9900000 + 1000 + 4, 1))

    # class with both infos: gi/fnc_getConfigModel.sqf:5-6 and gi/fnc_getConfigOptions.sqf:5-9 prefer the root entry
    check("both infos: model from root info", e.model_of(W, "H_both"), "Helm")
    check("both infos: options from root info", e.config_options(W, "H_both", "Helm"), ["tan", "l"])
    check("both infos: still a variation of the class-info model", e.variations(W, "Vest")[("grn", "radio")], "H_both")
    check("class lookup ignores case", e.model_of(W, "h_BOTH"), "Helm")

    # alwaysSelectable: ar/fnc_refreshCheckboxes.sqf:34-38, ar/fnc_changeCurrentConfig.sqf:17-21
    p = by_name(e.panel(W, "V_blk_none"))
    check("full Arsenal: a value no listed item of the model has is not offered", sorted(p["pouch"]), ["med", "none"])
    none = frozenset()                # no virtual item of the model: getModelOptions.sqf:43 does not restrict
    p = by_name(e.panel(W, "V_blk_none", allowed=none))
    check("alwaysSelectable read from Conventional, weak match enabled",
          (p["pouch"]["radio"]["exact"], p["pouch"]["radio"]["enabled"], p["pouch"]["radio"]["targets"]),
          (False, True, ["H_both"]))
    p2 = by_name(e.panel(W, "H_both", allowed=frozenset(["H_both", "V_blk_none", "V_grn_med"])))
    check("panel of the both-infos class is the root-info model", sorted(p2), ["camo", "size"])
    # option camo is not alwaysSelectable: (grn, radio) exists only through H_both's class info -> exact from V_grn_none
    p = by_name(e.panel(W, "V_grn_none", allowed=none))
    check("exact through class info of a both-infos class", p["pouch"]["radio"]["targets"], ["H_both"])
    p = by_name(e.panel(W, "V_blk_none", allowed=none))
    check("not alwaysSelectable (camo): no weak fallback needed here, exact", p["camo"]["grn"]["targets"], ["V_grn_none"])
    check("weak set = every class with that value", e.find_config_by_value(W, "Vest", 1, "MED"), ["V_blk_med", "V_grn_med"])
    check("values[] has no Conventional fallback", [v["name"] for v in e.model_options(W, "Vest")[0]["values"]], ["blk", "grn"])
    check("label falls back to Conventional", e.model_options(W, "Vest")[1]["label"], "Pouch")

    # hidden options: arX XEH_postInit.sqf, gi/fnc_findConfig.sqf:5-6
    check("hidden class wins over the visible one", e.find_config(W, "Hid", ["blk"]), "B_blk_hidden")
    check("hiddenOptions is keyed by model only (CfgVehicles entry overwrote CfgWeapons)",
          e._hidden_options["Hid"][("blk",)]["name"], "B_blk_hidden")
    check("hidden class with an empty body falls through", e.find_config(W, "Hid", ["grn"]), "X_grn")
    check("hidden lookup uses the exact model string", e.find_config(W, "hid", ["blk"]), "X_blk")
    p = by_name(e.panel(W, "X_grn"))
    check("click lands on the hidden class", p["camo"]["blk"]["targets"], ["B_blk_hidden"])
    check("hidden items join itemsPerModel", sorted(e.arsenal(None).items_per_model(e, W)["Hid"]),
          ["X_blk", "X_blk_hidden", "X_grn", "X_grn_hidden_empty"])

    # case-different value: checked (==) but no exact match (HashMap key)
    p = by_name(e.panel(W, "C_green"))
    check("values[] restricted case-sensitively by arrayIntersect", sorted(p["camo"]), ["green"])
    p = by_name(e.panel(W, "C_green", allowed=frozenset()))   # no virtual items of the model: unrestricted
    check("case-different value: disabled", (p["camo"]["black"]["enabled"], p["camo"]["black"]["targets"]), (False, []))
    p = by_name(e.panel(W, "C_black", allowed=frozenset()))
    check("case-different value: checked by ==, but its own tuple is no exact match",
          (p["camo"]["black"]["checked"], p["camo"]["black"]["exact"], p["camo"]["green"]["targets"]), (True, False, ["C_green"]))

    # restricted Arsenal: gi/fnc_getModelOptions.sqf:43-46
    allowed = frozenset(["Cap_blk_up", "Cap_grn_down"])
    pl = e.panel(W, "Cap_blk_up", allowed=allowed)
    p = by_name(pl)
    check("restricted: values of other items only", [v["name"] for v in pl[0]["values"]], ["blk", "grn"])
    check("restricted: changeingame > 0 keeps every value", [v["name"] for v in pl[1]["values"]], ["up", "down"])
    check("restricted: side", [v["name"] for v in pl[2]["values"]], ["all"])
    check("restricted: targets are not limited to the whitelist", p["flip"]["down"]["targets"], ["Cap_blk_down"])
    pl = e.panel(W, "Cap_blk_up")
    check("full Arsenal still intersects and de-duplicates values[]", [v["name"] for v in pl[0]["values"]], ["blk", "grn", "tan"])
    check("full Arsenal: other-case model spelling is another bucket (tan/all not offered)",
          [v["name"] for v in pl[2]["values"]], ["all", "nato", "csat"])
    pl = e.panel(W, "Cap_other_case")
    check("other-case spelling: own bucket restricts to its own values",
          [[v["name"] for v in o["values"]] for o in pl], [["tan"], ["up", "down"], ["all"]])
    # faction filter: ar/fnc_generateOptionsUI.sqf:68-72
    p = by_name(e.panel(W, "Cap_tan_up", faction="BLU_F"))
    check("faction filter hides, index kept",
          (p["side"]["csat"]["shown"], p["side"]["csat"]["targets"], p["side"]["csat"]["idc_index"], p["side"]["nato"]["shown"]),
          (False, [], 2, True))
    p = by_name(e.panel(W, "Cap_tan_up", faction="CIV_F"))
    check("CIV_F sees everything", p["side"]["csat"]["shown"], True)
    p = by_name(e.panel(W, "Cap_tan_up", faction="blu_f"))
    check("faction `in` is case-sensitive", p["side"]["nato"]["shown"], False)

    # list rows: ar/fnc_filterVirtualItems.sqf
    rows = e.list_rows(W, allowed=frozenset(["Cap_blk_up", "Cap_grn_down", "Plain", "Cap_other_case"]), worn="Cap_tan_up")
    check("list rows", rows, {"models": {"Cap": ["Cap_tan_up"], "CAP": ["Cap_tan_up"]}, "plain": ["Plain"]})
    rows = e.list_rows(W, allowed=frozenset(["Cap_blk_up", "Cap_grn_down", "Plain"]), worn="")
    check("list rows without worn item", rows, {"models": {"Cap": ["Cap_blk_up", "Cap_grn_down"]}, "plain": ["Plain"]})
    full = e.list_rows(W)
    check("full Arsenal lists only aceListed classes", "Cap_unlisted" in full["models"]["Cap"], False)

    # in game: ig/fnc_aceSelfActions.sqf
    acts = e.ingame_actions(W, "Cap_blk_up")
    check("ingame: only values with changeingame > 0",
          [(a["option"], a["value"], a["target"], a["label_source"]["text"], a["needs_item"], a["grouped"]) for a in acts],
          [("flip", "down", "Cap_blk_down", "Flip down", "ToolKit", False)])
    check("ingame: value-level changeingame 0 removes the way back", e.ingame_actions(W, "Cap_blk_down"), [])
    check("no model: no panel", (e.panel(W, "Plain"), e.panel(W, "nope"), e.ingame_actions(W, "")), ([], [], []))

    # ---- config reader
    d = tempfile.mkdtemp(prefix="verify_test_")
    with open(os.path.join(d, "inc.hpp"), "w", encoding="utf-8") as f:
        f.write('#define CAMO(N) class N { texture = \\a\\b_##N##_co.paa; description=#N; };\n#define ALL "x", \\\n "y"\n')
    with open(os.path.join(d, "config.cpp"), "w", encoding="utf-8") as f:
        f.write('#include "inc.hpp"\nclass XtdGearModels { class Base { values[] = { ALL }; CAMO(blk) CAMO(grn) }\n'
                ' class CfgWeapons { class M : Base { options[] = {"a"}; class a: Base { label = "A"; }; }; class M { label = "second"; }; }; };\n')
    text, pp = cfg.read_config_text(os.path.join(d, "config.cpp"))
    root, st = cfg.Cls("", None, None, "t"), cfg.ParseStats()
    cfg.parse_into(root, text, "t", st, "config.cpp")
    m = root.subs["xtdgearmodels"].subs["cfgweapons"].subs["m"]
    check("preprocessor: ## and # and continuation",
          (m.get("values"), m.sub("blk").get("texture"), m.sub("grn").get("description")),
          (["x", "y"], "\\a\\b_blk_co.paa", "grn"))
    check("duplicate class in one file: first kept, counted", (m.get("label", None), len(st.dup_classes)), (None, 1))
    check("nested inheritance from the enclosing scope", m.sub("a").sub("blk").get("description"), "blk")

    print("\n%d failed" % len(FAILED) if FAILED else "\nall passed")
    return 1 if FAILED else 0


if __name__ == "__main__":
    sys.exit(main())
