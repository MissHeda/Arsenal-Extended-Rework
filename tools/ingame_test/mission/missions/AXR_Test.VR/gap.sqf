// Phase gap: the space between an item list and its option panel (Mia 2026-12-21), measured in grid units, and a
// picture of the same place before / after. Facewear first (her report), then a helmet, then a weapon optic (right).
private _gw = pixelW * pixelGridNoUIScale * 0.25;
private _gh = pixelH * pixelGridNoUIScale * 0.25;
format ["gap grid %1 x %2, resolution %3, ui size %4", _gw, _gh, getResolution select [0, 2], getResolution select 5] call axrtest_log;

// a class of the root with an option panel: author but no label first (as Mia's cloak), else any
private _fnc_pick = {
    params ["_root", "_cands"];
    private _best = "";
    private _any = "";
    {
        private _m = [_root, _x, false] call axr_fnc_modelOf;
        if (!isNil "_m") then {
            private _rec = _m select 0;
            if (!(_rec get "auto")) then {
                private _cfg = configFile >> "XtdGearModels" >> _root >> (_rec get "name");
                if (_any == "") then {_any = _x};
                if (getText (_cfg >> "label") == "" && {getText (_cfg >> "author") != ""}) exitWith {_best = _x};
            };
        };
    } forEach _cands;
    [_best, _any] select (_best == "")
};
private _goggles = ["CfgGlasses", ("getNumber (_x >> 'scope') == 2" configClasses (configFile >> "CfgGlasses")) apply {configName _x}] call _fnc_pick;
private _helmet = ["CfgWeapons", ("getNumber (_x >> 'scope') == 2 && {getNumber (_x >> 'ItemInfo' >> 'type') == 605}" configClasses (configFile >> "CfgWeapons")) apply {configName _x}] call _fnc_pick;
format ["gap picks: goggles %1, helmet %2", _goggles, _helmet] call axrtest_log;

private _fnc_measure = {
    params ["_tag", "_side"];
    private _st = axr_ars get _side;
    private _list = _st get "list";
    private _group = _st get "group";
    private _pl = ctrlPosition _list;
    private _pg = ctrlPosition _group;
    private _sep = _st getOrDefault ["sep", controlNull];
    private _ps = ctrlPosition _sep;
    private _idc = _st get "idcGroup";
    private _label = _group controlsGroupCtrl (_idc + 1);
    private _author = _group controlsGroupCtrl (_idc + 2);
    private _blocks = _st getOrDefault ["blocks", []];
    private _title = (_blocks param [0, []]) param [0, controlNull];
    private _listBottom = ((_pl select 1) + (_pl select 3)) / _gh;
    private _groupTop = (_pg select 1) / _gh;
    private _firstTitle = if (isNull _title) then {-1} else {_groupTop + ((ctrlPosition _title) select 1) / _gh};
    format ["gap %1: list bottom %2, panel top %3 (gap %4), line %5 shown %6 (h %7 px), label '%8' %9 shown %10, author '%11' %12 shown %13, first title '%14' at %15 h %16, first title - list bottom %17 grid",
        _tag, _listBottom toFixed 1, _groupTop toFixed 1, (_groupTop - _listBottom) toFixed 1,
        if (isNull _sep) then {"-"} else {(((_ps select 1) + 0.5 * (_ps select 3)) / _gh) toFixed 1}, ctrlShown _sep, round ((_ps param [3, 0]) / pixelH),
        ctrlText _label, (ctrlPosition _label) apply {(_x / _gh) toFixed 1}, ctrlShown _label,
        ctrlText _author, (ctrlPosition _author) apply {(_x / _gh) toFixed 1}, ctrlShown _author,
        ctrlText _title, (((ctrlPosition _title) select 1) / _gh) toFixed 1, (((ctrlPosition _title) select 3) / _gh) toFixed 1,
        (_firstTitle - _listBottom) toFixed 1] call axrtest_log;
    if (!isNil "axrtest_gapNew") then {
        [isNull _sep || {ctrlShown _sep}, format ["%1: line between list and panel shown", _tag]] call axrtest_check;
        [_firstTitle < 0 || {_firstTitle - _listBottom <= 4 + 13 + 0.01}, format ["%1: first title at most 17 grid below the list", _tag], (_firstTitle - _listBottom) toFixed 1] call axrtest_check;
        [isNull _title || {((ctrlPosition _title) select 3) / _gh > 5.5}, format ["%1: title taller than its font", _tag]] call axrtest_check;
        if (ctrlText _label == "") then {
            [_firstTitle - _listBottom <= 4 + 6 + 0.01, format ["%1: no room for an empty label", _tag], (_firstTitle - _listBottom) toFixed 1] call axrtest_check;
        };
    };
};
axrtest_gapNew = if (isNil {(axr_ars getOrDefault ["left", createHashMap]) get "sep"}) then {nil} else {true};

removeAllWeapons player;
removeGoggles player;
removeHeadgear player;
if (_goggles != "") then {player addGoggles _goggles};
if (_helmet != "") then {player addHeadgear _helmet};
player addWeapon "arifle_MX_F";
player addPrimaryWeaponItem "optic_Aco";
call axrtest_open;
axrtest_gapNew = if (isNil {(axr_ars get "left") get "sep"}) then {nil} else {true};
[] call axr_fnc_layoutReset;
sleep 0.5;
format ["gap build: %1", ["old (no line)", "new"] select (!isNil "axrtest_gapNew")] call axrtest_log;
private _d = call axrtest_display;
private _fnc_tab = {
    params ["_idc"];
    private _code = "";
    private _walk = {
        params ["_cfg"];
        {
            if (getNumber (_x >> "idc") == _idc && {isText (_x >> "onButtonClick")}) exitWith {_code = getText (_x >> "onButtonClick")};
            if (isClass (_x >> "controls")) then {[_x >> "controls"] call _walk};
            if (_code != "") exitWith {};
        } forEach ("true" configClasses _cfg);
    };
    [configFile >> "ace_arsenal_display" >> "controls"] call _walk;
    private _ctrl = (call axrtest_display) displayCtrl _idc;
    if (_code == "") then {ctrlActivate _ctrl} else {isNil {[_ctrl] call compile _code}};
};
private _fnc_vis = {
    params ["_tag", "_side"];
    private _st = axr_ars get _side;
    format ["gap vis %1 %2: group shown %3, list shown %4 fade %5, rec %6, loadouts %7, group pos %8", _tag, _side, ctrlShown (_st get "group"), ctrlShown (_st get "list"), ctrlFade (_st get "list"), !isNil {_st get "rec"}, axr_ars getOrDefault ["loadouts", false], ctrlPosition (_st get "group")] call axrtest_log;
};
{
    _x params ["_tag", "_idc", "_cls"];
    if (_cls != "") then {
        [_idc] call _fnc_tab;
        sleep 1.5;
        format ["gap tab %1: ACE left panel %2, model %3", _tag, ace_arsenal_currentLeftPanel, ((axr_ars get "left") getOrDefault ["rec", createHashMap]) getOrDefault ["name", "-"]] call axrtest_log;
        [_tag, "left"] call _fnc_vis;
        [_tag, "left"] call _fnc_measure;
        (format ["50_gap_%1", _tag]) call axrtest_shot;
    };
} forEach [["facewear", 2016, _goggles], ["helmet", 2008, _helmet]];
// weapon with the optic tab: the right panel
[2002] call _fnc_tab;
sleep 1;
isNil {[_d, _d displayCtrl 22] call ace_arsenal_fnc_fillRightPanel};
sleep 1;
["weapon", "left"] call _fnc_measure;
["optic", "right"] call _fnc_measure;
"52_gap_weapon" call axrtest_shot;
// folded panel: the line stays, the header holds the fold button
if (!isNil "axrtest_gapNew" && {_goggles != ""}) then {
    [2016] call _fnc_tab;
    sleep 1;
    [(axr_ars get "left") get "headFold"] call axr_fnc_uiFold;
    sleep 0.5;
    ["facewear folded", "left"] call _fnc_measure;
    private _h = (axr_ars get "left") get "height";
    [_h >= 5 && {_h <= 13}, "folded panel keeps its header (5-13 grid)", str _h] call axrtest_check;
    "53_gap_folded" call axrtest_shot;
    [(axr_ars get "left") get "headFold"] call axr_fnc_uiFold;
    sleep 0.5;
};
call axrtest_close;
