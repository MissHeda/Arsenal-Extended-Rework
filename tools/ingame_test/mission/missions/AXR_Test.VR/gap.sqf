// Phase gap: list / option panel (Mia 2026-12-21): header bar right below the list, the list ending on a whole row,
// one inner margin, values not under the scroll bar, tick not over the text, labels in the attachment list.
// Pictures: cloak (author, no label), helmet (two rows), weapon, attachment (right), folded, scrolled to the end.
private _gw = pixelW * pixelGridNoUIScale * 0.25;
private _gh = pixelH * pixelGridNoUIScale * 0.25;
format ["gap grid %1 x %2, resolution %3, ui size %4", _gw, _gh, getResolution select [0, 2], getResolution select 5] call axrtest_log;
private _newBuild = !isNil "axr_fnc_rowLabels";
format ["gap build: %1", ["old", "new"] select _newBuild] call axrtest_log;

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
private _cloak = ["MH_UNSC_Cloak_Helm_Down_Green", "MH_UNSC_Cloak_Helm_Down_Black"] select {isClass (configFile >> "CfgGlasses" >> _x)};
private _goggles = if (_cloak isNotEqualTo []) then {_cloak select 0} else {
    ["CfgGlasses", ("getNumber (_x >> 'scope') == 2" configClasses (configFile >> "CfgGlasses")) apply {configName _x}] call _fnc_pick
};
private _helmet = "H_HelmetB";
private _rifle = ["bwsk_mcc_HK416A8_556_11_BLK_HK", "arifle_MX_F"] select {isClass (configFile >> "CfgWeapons" >> _x)} select 0;
private _optic = ["bwsk_ZO4x30I_Black", "optic_Aco"] select {isClass (configFile >> "CfgWeapons" >> _x)} select 0;
format ["gap picks: goggles %1, helmet %2, rifle %3, optic %4", _goggles, _helmet, _rifle, _optic] call axrtest_log;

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

private _fnc_measure = {
    params ["_tag", "_side"];
    private _st = axr_ars get _side;
    private _list = _st get "list";
    private _group = _st get "group";
    private _pl = ctrlPosition _list;
    private _pg = ctrlPosition _group;
    private _listBottom = (_pl select 1) + (_pl select 3);
    if (!_newBuild) exitWith {
        format ["gap %1 (old): list bottom %2, panel top %3, gap %4 grid", _tag, _listBottom / _gh, (_pg select 1) / _gh, ((_pg select 1) - _listBottom) / _gh] call axrtest_log;
    };
    (_st get "chrome") params ["_plate", "_bar", "_barTitle", "_barAuthor", "_barArrow"];
    private _pb = ctrlPosition _bar;
    private _rowH = ([ctrlIDC _list] call axr_fnc_listMetrics) select 2;
    private _rows = if (_rowH > 0) then {(_pl select 3) / _rowH} else {-1};
    private _wg = (_pg select 2) / _gw;
    private _cells = [];
    {
        {
            _x params ["_pic", "_check", "_button", ["_text", controlNull]];
            if (ctrlShown _pic) then {_cells pushBack [ctrlPosition _pic, ctrlPosition _check, ctrlPosition _text, _text getVariable ["axr_width", 0]]};
        } forEach (_x select 1);
    } forEach (_st get "blocks");
    private _right = 0;
    private _overlap = 0;
    {
        _x params ["_pp", "_pc", "_pt", "_tw"];
        _right = _right max (((_pp select 0) + (_pp select 2)) / _gw);
        // the tick's box against the text's glyphs: centred text of width _tw in the text box
        private _tx0 = ((_pt select 0) + 0.5 * ((_pt select 2) - _tw * _gw)) / _gw;
        private _ty0 = ((_pt select 1) + 0.5 * (_pt select 3) - 1.3 * _gh) / _gh;   // top of the letters, not of the line
        private _cx1 = ((_pc select 0) + (_pc select 2)) / _gw;
        private _cy1 = ((_pc select 1) + (_pc select 3)) / _gh;
        if (_tx0 < _cx1 && {_ty0 < _cy1}) then {_overlap = _overlap + 1};
    } forEach _cells;
    format ["gap %1: list bottom %2, bar top %3 (diff %4 px), list rows %5 (row %6), bar title '%7' author '%8' (shown %9), arrow shown %10, panel height %11, group h %12, values %13 (rightmost %14 of %15 grid), tick over text %16",
        _tag, (_listBottom / _gh) toFixed 1, ((_pb select 1) / _gh) toFixed 1, round (((_pb select 1) - _listBottom) / pixelH), _rows toFixed 2, _rowH,
        ctrlText _barTitle, ctrlText _barAuthor, ctrlShown _barAuthor, ctrlShown _barArrow, (_st get "height") toFixed 1, ((_pg select 3) / _gh) toFixed 1,
        count _cells, _right toFixed 1, _wg toFixed 1, _overlap] call axrtest_log;
    [abs ((_pb select 1) - _listBottom) < 1.5 * pixelH, format ["%1: header bar right below the list", _tag]] call axrtest_check;
    [ctrlShown _bar && {ctrlText _barTitle != ""}, format ["%1: header bar shown with a name", _tag], ctrlText _barTitle] call axrtest_check;
    if (_rowH > 0) then {[abs (_rows - round _rows) < 0.02, format ["%1: list ends on a whole row", _tag], _rows toFixed 3] call axrtest_check};
    private _bottom = 0;
    {private _p = _x select 0; _bottom = _bottom max ((_p select 1) + (_p select 3))} forEach _cells;
    private _scrolls = _bottom > (_pg select 3);
    [_right <= _wg - ([2.4, 5.6] select _scrolls), format ["%1: values clear of the scroll bar", _tag], format ["%1 of %2", _right toFixed 1, _wg toFixed 1]] call axrtest_check;
    [_overlap == 0, format ["%1: tick never over a value's text", _tag], str _overlap] call axrtest_check;
    // every option title's arrow stands exactly below the arrow of the header bar
    if (ctrlShown _barArrow && {(_pg select 0) > safeZoneX}) then {
        private _off = ((_st get "blocks") select {ctrlShown (_x param [4, controlNull])}) apply {
            round (((_pg select 0) + ((ctrlPosition (_x select 4)) select 0) - ((ctrlPosition _barArrow) select 0)) / pixelW)
        };
        [_off findIf {abs _x > 1} == -1, format ["%1: arrows in one column", _tag], str _off] call axrtest_check;
    };
};

removeAllWeapons player;
removeGoggles player;
removeHeadgear player;
if (_goggles != "") then {player addGoggles _goggles};
player addHeadgear _helmet;
player addWeapon _rifle;
player addPrimaryWeaponItem _optic;
call axrtest_open;
[] call axr_fnc_layoutReset;
sleep 0.5;
private _d = call axrtest_display;
{
    _x params ["_tag", "_idc"];
    [_idc] call _fnc_tab;
    sleep 1.5;
    format ["gap tab %1: ACE left panel %2, model %3", _tag, ace_arsenal_currentLeftPanel, ((axr_ars get "left") getOrDefault ["rec", createHashMap]) getOrDefault ["name", "-"]] call axrtest_log;
    [_tag, "left"] call _fnc_measure;
    (format ["50_gap_%1", _tag]) call axrtest_shot;
} forEach [["facewear", 2016], ["helmet", 2008], ["weapon", 2002]];

// attachment list: optic tab, labels on the right
isNil {[_d, _d displayCtrl 22] call ace_arsenal_fnc_fillRightPanel};
sleep 1.5;
["optic", "right"] call _fnc_measure;
if (_newBuild) then {
    private _l14 = _d displayCtrl 14;
    private _withLabel = 0;
    for "_i" from 0 to (lbSize _l14) - 1 do {if ((_l14 lbTextRight _i) != "") then {_withLabel = _withLabel + 1}};
    format ["gap right list: %1 rows, %2 with a label (row 1: '%3' / '%4')", lbSize _l14, _withLabel, _l14 lbText 1, _l14 lbTextRight 1] call axrtest_log;
    [_withLabel > 0 || {!axr_rowLabel}, "labels in the attachment list", str _withLabel] call axrtest_check;
    format ["gap list font height %1 grid (config row %2 grid)", (ctrlFontHeight _l14) / _gh, (([14] call axr_fnc_listMetrics) select 2) / _gh] call axrtest_log;
};
"52_gap_optic" call axrtest_shot;

// cloak again: scrolled to the end, then folded
[2016] call _fnc_tab;
sleep 1.5;
private _grp = (axr_ars get "left") get "group";
_grp ctrlSetScrollValues [1, -1];
sleep 0.8;
"53_gap_scrolled" call axrtest_shot;
_grp ctrlSetScrollValues [0, -1];
if (_newBuild) then {
    [(axr_ars get "left") get "headFold"] call axr_fnc_uiFold;
    sleep 0.8;
    ["facewear folded", "left"] call _fnc_measure;
    private _st = axr_ars get "left";
    private _rowH = ([13] call axr_fnc_listMetrics) select 2;
    [(_st get "height") <= 6 + _rowH / _gh + 0.01, "folded: only the header bar (and less than a row)", (_st get "height") toFixed 1] call axrtest_check;
    "54_gap_folded" call axrtest_shot;
    [(axr_ars get "left") get "headFold"] call axr_fnc_uiFold;
    sleep 0.5;
    // layout feature off: the bar stays, no arrow, no folding
    axr_enableLayout = false;
    ["left"] call axr_fnc_uiLayout;
    sleep 0.5;
    ["layout off", "left"] call _fnc_measure;
    "55_gap_layout_off" call axrtest_shot;
    axr_enableLayout = true;
    ["left"] call axr_fnc_uiLayout;
};
// the tick on a light value: the white cloak
private _light = "MH_UNSC_Cloak_Helm_Down_White";
if (_newBuild && {isClass (configFile >> "CfgGlasses" >> _light)}) then {
    call axrtest_close;
    player addGoggles _light;
    call axrtest_open;
    [2016] call _fnc_tab;
    sleep 1.5;
    "56_gap_light" call axrtest_shot;
};
call axrtest_close;
