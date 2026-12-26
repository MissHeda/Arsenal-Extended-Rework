// Phase feedback: Mia's report 2026-12-22. Sort choice that jumps back to the checklist, right side beside a wide
// list, search for a variant that has no row of its own.
private _opt = call axrtest_optic;
private _rifle = ["bwsk_mcc_HK416A8_556_11_BLK_HK", "arifle_MX_F"] select {isClass (configFile >> "CfgWeapons" >> _x)} select 0;
removeAllWeapons player;
removeBackpack player;
player addWeapon _rifle;
player addPrimaryWeaponItem _opt;
player forceAddUniform "U_O_T_FullGhillie_tna_F";
player forceAddUniform "U_O_V_Soldier_Viper_F";
private _pack = ["BWA3_TacticalPack_Fleck", "B_TacticalPack_oli"] select {isClass (configFile >> "CfgVehicles" >> _x)} select 0;
player addBackpack _pack;
profileNamespace setVariable ["axr_cl_mode", [true, true]];
axr_rememberSort = true;
axr_showIcon = true;
profileNamespace setVariable ["axr_layout", [1, [], [false, false], [-1, -1], [-1, -1]]];
call axrtest_open;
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
    private _ctrl = _d displayCtrl _idc;
    isNil {[_ctrl] call compile _code};
    sleep 1;
};
private _fnc_sort = {
    params ["_combo", "_i"];
    private _c = _d displayCtrl _combo;
    private _from = _c lbText (lbCurSel _c);
    private _want = _c lbText _i;
    _c lbSetCurSel _i;
    sleep 0.7;
    [_c lbText (lbCurSel _c) == _want, format ["sort combo %1: '%2' -> '%3' stays", _combo, _from, _want],
        format ["now '%1', lastSort %2 / %3, ignoreFirst %4", _c lbText (lbCurSel _c), ace_arsenal_lastSortLeft, ace_arsenal_lastSortRight, ace_arsenal_ignoreFirstSortPanelCall]] call axrtest_check;
};
private _fnc_own = {
    private _c = _d displayCtrl _this;
    private _r = -1;
    for "_i" from 0 to (lbSize _c) - 1 do {if (((_c lbData _i) find "axr_sortChecklist") == 0) then {_r = _i}};
    _r
};
{
    [_x] call _fnc_tab;
    {
        private _own = _x call _fnc_own;
        for "_k" from 0 to 1 do {
            [_x, _k] call _fnc_sort;
            [_x, _own] call _fnc_sort;
        };
        [_x, 0] call _fnc_sort;
        [_x, _own] call _fnc_sort;
    } forEach [16, 17];
} forEach [2002, 2010, 2014];
{
    [_x select 0] call _fnc_tab;
    {
        private _c = _d displayCtrl _x;
        private _gw = pixelW * pixelGridNoUIScale * 0.25;
        private _p = ctrlPosition _c;
        format ["feedback tab ctrl %1: shown %2 fade %3 x %4 w %5 y %6 h %7", _x, ctrlShown _c, ctrlFade _c, ((_p select 0) - safeZoneX) / _gw, (_p select 2) / _gw, _p select 1, _p select 3] call axrtest_log;
    } forEach [3, 4, 5, 6, 7, 8, 11, 13, 14, 15, 17, 171, 19, 42];
    (format ["60_fb_%1", _x select 1]) call axrtest_shot;
} forEach [[2010, "uniform"], [2014, "backpack"], [2002, "weapon"]];

// frame, background and load bar as wide as their list, in several tabs:
// ACE puts them back at its own width with every change of the right side, and gives them another height
private _fnc_back = {
    params ["_name", "_tab"];
    private _gw = pixelW * pixelGridNoUIScale * 0.25;
    private _gh = pixelH * pixelGridNoUIScale * 0.25;
    private _wide = _tab == 2002;
    private _bad = [];
    {
        _x params ["_ids", "_list"];
        private _want = ctrlPosition (_d displayCtrl _list);
        private _shift = ([_list] call axr_fnc_iconInset) select 0;   // the list alone makes room for the squares
        _want set [0, (_want select 0) - _shift];
        _want set [2, (_want select 2) + _shift];
        // a list leaves out what a scroll bar would take, when it has none (axr_fnc_listWide)
        if ((([_d displayCtrl _list] call axr_fnc_listView) select 4) == 0) then {_want set [2, (_want select 2) + ([] call axr_fnc_barWidth)]};
        {
            private _p = ctrlPosition (_d displayCtrl _x);
            if (abs ((_p select 0) - (_want select 0)) > 0.1 * _gw || {abs ((_p select 2) - (_want select 2)) > 0.1 * _gw}) then {
                _bad pushBack format ["%1: x %2 w %3, list x %4 w %5", _x, ((_p select 0) - safeZoneX) / _gw, (_p select 2) / _gw, ((_want select 0) - safeZoneX) / _gw, (_want select 2) / _gw];
            };
        } forEach _ids;
    } forEach [[[3, 4], 13], [[5, 6] + ([[7], []] select _wide), [15, 14] select _wide]];
    private _h = safeZoneH - 28.5 * _gh;
    {
        private _p = ctrlPosition (_d displayCtrl _x);
        if (abs ((_p select 3) - _h) > 0.1 * _gh) then {_bad pushBack format ["%1: h %2 instead of %3", _x, _p select 3, _h]};
    } forEach [5, 6];
    [_bad isEqualTo [], format ["backgrounds as wide as the lists: %1", _name], str _bad] call axrtest_check;
};
{
    [_x] call _fnc_tab;
    [format ["tab %1", _x], _x] call _fnc_back;
} forEach [2010, 2014, 2002, 2010, 2002];

// once (2026-12-26, 1 run of 13) another backpack was worn after this part: every selection is written down, with the pointer
[backpack player == _pack, "the backpack is still worn after the tabs", backpack player] call axrtest_check;
axrtest_selEH = (_d displayCtrl 13) ctrlAddEventHandler ["LBSelChanged", {
    params ["_c", "_i"];
    format ["feedback select %1 '%2' of %3, worn '%4', pointer %5 button %6 focus %7, from %8", _i, _c lbData _i, lbSize _c, backpack player, getMousePosition, inputMouse 0,
        isGameFocused, (diag_stacktrace select [0, 8]) apply {[(_x select 0) select [((count (_x select 0)) - 32) max 0], _x select 1]}] call axrtest_log;
}];
[2014] call _fnc_tab;
[backpack player == _pack, "the backpack is still worn after its tab is opened", backpack player] call axrtest_check;
private _l = _d displayCtrl 13;
private _seen = createHashMap;
for "_i" from 0 to (lbSize _l) - 1 do {
    private _m = ["CfgVehicles", _l lbData _i] call axr_fnc_modelOf;
    if (!isNil "_m") then {(_seen getOrDefault [(_m select 0) get "key", [], true]) pushBack (_l lbData _i)};
};
[(values _seen) findIf {count _x > 1} == -1, "backpacks: one row per model", str ((values _seen) select {count _x > 1})] call axrtest_check;
for "_i" from 0 to (lbSize _l) - 1 do {
    if ("acticalPack" in (_l lbData _i)) then {
        private _m = ["CfgVehicles", _l lbData _i] call axr_fnc_modelOf;
        format ["feedback row %1 '%2' model %3", _l lbData _i, _l lbText _i, if (isNil "_m") then {"-"} else {(_m select 0) get "key"}] call axrtest_log;
    };
};
// a variant without a row of its own is found by its name and by its class
private _tab = axr_ars get "tab2014";
private _hidden = [];
{
    private _m = ["CfgVehicles", _x] call axr_fnc_modelOf;
    if (!isNil "_m" && {!(_x in (_tab select 4))}) then {_hidden pushBack _x};
    if (count _hidden > 2) exitWith {};
} forEach keys (_tab select 2);
private _bar = _d displayCtrl 18;
{
    private _cls = _x;
    {
        _bar ctrlSetText _x;
        isNil {[_d, _bar, false] call ace_arsenal_fnc_handleSearchbar};
        sleep 0.5;
        private _n = 0;
        for "_i" from 0 to (lbSize _l) - 1 do {if ((_l lbData _i) == _cls) then {_n = _n + 1}};
        if (backpack player != _pack) then {format ["feedback WORN CHANGED at search '%1': %2", _x, backpack player] call axrtest_log};
        [_n == 1, format ["search '%1' finds %2", _x, _cls], format ["%1 rows", lbSize _l]] call axrtest_check;
    } forEach [getText (configFile >> "CfgVehicles" >> _cls >> "displayName"), _cls];
} forEach _hidden;
[backpack player == _pack, "the backpack is still worn after the searches", backpack player] call axrtest_check;
"63_fb_search" call axrtest_shot;
(_d displayCtrl 13) ctrlRemoveEventHandler ["LBSelChanged", axrtest_selEH];
_bar ctrlSetText "";
isNil {[_d, _bar, false] call ace_arsenal_fnc_handleSearchbar};
sleep 0.5;
[backpack player == _pack, "worn after the search is empty again", format ["%1, %2 rows", backpack player, lbSize _l]] call axrtest_check;
// squares at the left edge, at the top, in between and at the end of the list
if (!isNil "axr_fnc_rowIcons") then {
    [2010] call _fnc_tab;
    {
        _l ctrlSetScrollValues [_x, -1];
        sleep 0.4;
        private _pool = ((axr_ars get "marks") getOrDefault [13, []]) select {ctrlShown _x};
        format ["feedback brushes at scroll %1 (%2): %3, first '%4' mouse %5", _x, (ctrlScrollValues _l) select 0, count _pool,
            _l lbText ((_pool param [0, _l]) getVariable ["axr_row", -1]), ctrlEnabled (_pool param [0, _l])] call axrtest_log;
        [_pool isNotEqualTo [], format ["marks shown at scroll %1", _x]] call axrtest_check;
        // left of the picture, one above the other in the middle of the row, without mouse and tooltip
        ([_l] call axr_fnc_listView) params ["_first", "", "_rowH"];
        private _pl = ctrlPosition _l;
        private _off = _pool select {
            (ctrlPosition _x) params ["_mx", "_my", "_mw", "_mh"];
            private _ry = (_pl select 1) + ((_x getVariable "axr_row") - _first) * _rowH;
            private _sq = _x getVariable "axr_squares";
            private _last = ctrlPosition (_sq select 2);
            // as far from the edge (the list without its shift) as from the picture, to a pixel
            private _edge = (_pl select 0) - (([13] call axr_fnc_iconInset) select 0);
            private _before = (_mx - _edge) / pixelW;
            private _after = ((_pl select 0) + 0.0078 - _mx - _mw) / pixelW;
            ctrlEnabled _x || {ctrlTooltip _x != ""} || {_before < 2.5} || {abs (_before - _after) > 1.6}
                || {_my < _ry} || {(_last select 1) + (_last select 3) > _ry + _rowH} || {abs (_my + (_last select 1) + (_last select 3) - 2 * _ry - _rowH) > 3 * pixelH}
                || {abs (_mw / pixelW - _mh / pixelH) > 0.1} || {_mh / pixelH < 1.9} || {count _sq != 3} || {_sq findIf {!ctrlShown _x} != -1}
        };
        [_off isEqualTo [], format ["squares lie left of the picture in their rows at scroll %1", _x], str (_off apply {[_l lbText (_x getVariable "axr_row"), ctrlPosition _x]})] call axrtest_check;
        (format ["65_fb_brush_%1", _forEachIndex]) call axrtest_shot;
    } forEach [0, 0.13, 0.5, 1];
    // squares and model name, each switched in the open Arsenal: exactly the rows with options have them
    [2008] call _fnc_tab;
    {
        _x params ["_icon", "_label"];
        axr_showIcon = _icon;
        axr_showLabel = _label;
        sleep 0.6;
        private _marked = (((axr_ars get "marks") getOrDefault [13, []]) select {ctrlShown _x}) apply {_x getVariable "axr_row"};
        ([_l] call axr_fnc_listView) params ["_first", "_fits"];
        private _bad = [];
        private _texts = 0;
        for "_i" from ceil _first to ((floor (_first + _fits)) min (lbSize _l)) - 2 do {
            private _has = [false, "CfgWeapons", _l lbData _i] call axr_fnc_hasOptions;
            private _text = (_l lbTextRight _i) != "";
            if (_text) then {_texts = _texts + 1};
            if ((_i in _marked) isNotEqualTo (_icon && _has) || {_text && {!_has || !_label}}) then {_bad pushBack [_i, _l lbText _i, _has, _text]};
        };
        [_bad isEqualTo [], format ["squares %1, model name %2: %3 rows, %4 names", _icon, _label, count _marked, _texts], str _bad] call axrtest_check;
        private _pNow = ctrlPosition _l;
        private _o = (axr_ars get "left") get "orig";
        private _d0 = ([13] call axr_fnc_iconInset) select 0;
        [(_icon isEqualTo (_d0 > 0)) && {abs ((_pNow select 0) - (_o select 0) - _d0) < 0.5 * pixelW} && {abs ((_pNow select 0) + (_pNow select 2) + ([0, [] call axr_fnc_barWidth] select ((([_l] call axr_fnc_listView) select 4) == 0)) - (_o select 0) - (_o select 2)) < 0.5 * pixelW},
            format ["list moved for the squares: %1", _icon], str [_pNow, _o, _d0 / pixelW]] call axrtest_check;
        (format ["68_fb_mark_%1%2", parseNumber _icon, parseNumber _label]) call axrtest_shot;
    } forEach [[false, false], [true, false], [false, true], [true, true]];
    // the bar of the selected row goes on behind the squares, gone with them
    private _strip = (axr_ars get "strips") getOrDefault [13, controlNull];
    ([_l] call axr_fnc_listView) params ["_first", "", "_rowH"];
    private _want = ((ctrlPosition _l) select 1) + ((lbCurSel _l) - _first) * _rowH;
    [ctrlShown _strip && {abs (((ctrlPosition _strip) select 1) - _want) < 1.5 * pixelH} && {abs (((ctrlPosition _strip) select 0) + ((ctrlPosition _strip) select 2) - ((ctrlPosition _l) select 0) - 2 * pixelW) < 0.5 * pixelW},
        "bar of the selected row reaches the edge", str [ctrlShown _strip, ctrlPosition _strip, _want, _first, lbCurSel _l]] call axrtest_check;
    axr_showIcon = false;
    sleep 0.3;
    [!ctrlShown _strip, "no strip without the squares"] call axrtest_check;
    axr_showIcon = true;
    sleep 0.3;
    // model names: ready-made data has none (helmets of the game), BWSK's own weapons have theirs
    private _names = [];
    for "_i" from 0 to (lbSize _l) - 1 do {if ((_l lbTextRight _i) != "") then {_names pushBack [_l lbText _i, _l lbTextRight _i]}};
    [_names isEqualTo [], "no model names on helmets of the game", str _names] call axrtest_check;
    [2002] call _fnc_tab;
    _names = [];
    private _wrong = [];
    for "_i" from 0 to (lbSize _l) - 1 do {
        if ((_l lbTextRight _i) != "") then {
            _names pushBack [_l lbText _i, _l lbTextRight _i];
            if !("bwsk" in toLowerANSI (_l lbData _i)) then {_wrong pushBack (_l lbData _i)};
        };
    };
    [_wrong isEqualTo [] && {_names isNotEqualTo [] || {!isClass (configFile >> "CfgPatches" >> "bwsk_acex")}}, "model names only on items of a mod with its own", str [_wrong, count _names, _names select [0, 5]]] call axrtest_check;
    format ["feedback name source: MX %1, BWSK %2", configSourceAddonList (configFile >> "XtdGearModels" >> "CfgWeapons" >> "acebi_combat_helm"), _names select [0, 3]] call axrtest_log;
    {
        axr_showIcon = _x;
        sleep 0.8;
        (format ["71_fb_weapons_%1", parseNumber _x]) call axrtest_shot;
        sleep 0.6;
    } forEach [false, true];
    // block folded: arrow and line
    [2002] call _fnc_tab;
    private _bl = (axr_ars get "right") get "blocks";
    if (_bl isNotEqualTo []) then {[(_bl select 0) select 3] call axr_fnc_uiFold; sleep 0.4; "66_fb_fold" call axrtest_shot; [(_bl select 0) select 3] call axr_fnc_uiFold};
    // the tick alone shows the chosen value: every block has exactly one
    private _ticks = createHashMap;
    {
        _x params ["", "_kind", "_oi", "_vi", "", "_check"];
        if (_kind == 0 && {_vi >= 0}) then {_ticks set [_oi, (_ticks getOrDefault [_oi, 0]) + parseNumber (cbChecked _check && {ctrlShown _check})]};
    } forEach ((axr_ars get "left") getOrDefault ["cells", []]);
    [count _ticks > 0 && {(values _ticks) findIf {_x != 1} == -1}, "one tick in every block", str _ticks] call axrtest_check;
    // whole pictures fill their value: as big as its surface, no 2:1 picture with kept proportions
    private _strips = [];
    {
        private _pic = if (isNull (_x select 6)) then {controlNull} else {(_x select 6) getVariable ["axr_pic", controlNull]};
        if (!isNull _pic) then {
            (getTextureInfo ctrlText _pic) params [["_tw", 1], ["_th", 1]];
            if (_th > 0 && {_tw / _th >= 1.6} && {_tw / _th <= 2.4} && {ctrlClassName _pic == "axr_ui_imageSquare"} && {!(((axr_ars get "right") getOrDefault ["rec", createHashMap]) getOrDefault ["auto", false])}) then {_strips pushBack ctrlText _pic};
        };
    } forEach (((axr_ars get "left") getOrDefault ["cells", []]) + ((axr_ars get "right") getOrDefault ["cells", []]));
    [_strips isEqualTo [], "whole pictures fill their value", str _strips] call axrtest_check;
    // one line without holes, squares of one size: search bar, magnifier, catalogue, gear; right side mirrored (v13)
    private _fnc_line = {
        params ["_ctrls", "_first", "_name"];   // from left to right; index of the first square
        private _pos = _ctrls apply {ctrlPosition _x};
        private _hole = 3 * pixelW * pixelGridNoUIScale * 0.25;
        private _ok = true;
        for "_i" from 1 to (count _pos - 1) do {
            (_pos select (_i - 1)) params ["_ax", "_ay", "_aw"];
            (_pos select _i) params ["_bx", "_by"];
            private _space = _bx - _ax - _aw;
            if (_space < -pixelW || {_space > _hole} || {abs (_ay - _by) > 2 * pixelH}) then {_ok = false};
        };
        private _squares = _pos select [_first, 3 min (count _pos - _first)];
        if (_first == 0) then {_squares = _pos select [0, 2]};
        if (_squares findIf {abs ((_x select 2) - (_squares select 0 select 2)) > pixelW || {abs ((_x select 3) - (_squares select 0 select 3)) > pixelH}} != -1) then {_ok = false};
        [_ok, _name, str _pos] call axrtest_check;
    };
    private _cat = axr_ars get "catButtons";
    [[_d displayCtrl 18, _d displayCtrl 41, _cat select 0, axr_ars get "gear"], 1, "left line: search bar, magnifier, catalogue, gear"] call _fnc_line;
    [[_cat select 1, _d displayCtrl 42, _d displayCtrl 19], 0, "right line: catalogue, magnifier, search bar"] call _fnc_line;
    private _pL = ctrlPosition (_d displayCtrl 13);
    private _pG = ctrlPosition (axr_ars get "gear");
    [abs ((_pL select 0) + (_pL select 2) - (_pG select 0) - (_pG select 2)) < 2 * pixelW, "the line ends with the list", str [_pL, _pG]] call axrtest_check;
    // sizes: settings window, then the Arsenal opened again with them
    call axr_fnc_setOpen;
    sleep 0.6;
    "67_fb_settings" call axrtest_shot;
    private _w = axr_ars getOrDefault ["settings", displayNull];
    if (!isNull _w) then {_w closeDisplay 2};
    call axrtest_close;
};
call axrtest_close;
// first opening of a game, sorting not remembered (default): the stored choice "by checklist" does not count
axr_rememberSort = false;
uiNamespace setVariable ["axr_cl_session", nil];
private _fnc_state = {[16, 17, 161, 171] apply {(_d displayCtrl _x) lbText (lbCurSel (_d displayCtrl _x))}};
call axrtest_open;
_d = call axrtest_display;
private _sorts = call _fnc_state;
[!(axr_cl_sortName in _sorts) && {(lbCurSel (_d displayCtrl 16)) == 0}, "first opening starts alphabetically", str _sorts] call axrtest_check;
{private _c = _d displayCtrl _x; for "_i" from 0 to (lbSize _c) - 1 do {if ((_c lbText _i) == axr_cl_sortName) then {_c lbSetCurSel _i}}} forEach [16, 17];
sleep 0.6;
// TRY closes the Arsenal; it and every later one keep the sorting until the game is closed (Mia 2026-12-25)
{
    call axrtest_close;
    call axrtest_open;
    _d = call axrtest_display;
    sleep 0.5;
    _sorts = call _fnc_state;
    [(_sorts select [0, 2]) isEqualTo [axr_cl_sortName, axr_cl_sortName] && {[0] call axr_cl_fnc_isActive} && {[1] call axr_cl_fnc_isActive}, format ["opening %1: still by checklist on both sides", _x], str _sorts] call axrtest_check;
} forEach [2, 3];
[2014] call _fnc_tab;
[2008] call _fnc_tab;
_sorts = call _fnc_state;
[(_sorts select 0) == axr_cl_sortName, "still by checklist after other tabs", str _sorts] call axrtest_check;
"68_fb_kept" call axrtest_shot;
// another sorting and direction are kept as well, and "by checklist" does not come back
private _c = _d displayCtrl 16;
private _mod = 0;
for "_i" from 1 to (lbSize _c) - 1 do {if (((_c lbData _i) find "axr_sortChecklist") != 0) exitWith {_mod = _i}};
_c lbSetCurSel _mod;
sleep 0.5;
(_d displayCtrl 161) lbSetCurSel 1;
sleep 0.5;
private _want = call _fnc_state;
call axrtest_close;
call axrtest_open;
_d = call axrtest_display;
[2008] call _fnc_tab;
_sorts = call _fnc_state;
[(_sorts select 0) == (_want select 0) && {(_sorts select 2) == (_want select 2)} && {(_want select 0) != axr_cl_sortName}, "another sorting and its direction kept", str [_want, _sorts]] call axrtest_check;
call axrtest_close;
// a broken note counts as none
uiNamespace setVariable ["axr_cl_session", [1, "x"]];
call axrtest_open;
_d = call axrtest_display;
[(lbCurSel (_d displayCtrl 16)) == 0, "broken note: alphabetical"] call axrtest_check;
call axrtest_close;
// picture size: rows follow at the next opening, tiles at once
{
    axr_imageScale = _x;
    call axrtest_open;
    private _rowPx = (([13] call axr_fnc_listMetrics) select 2) / pixelH;
    private _wantPx = round (7 * _x * pixelGridNoUIScale * 0.25);
    [abs (_rowPx - _wantPx) < 0.6, format ["picture size %1: row height", _x], str [_rowPx, _wantPx]] call axrtest_check;
    private _pool = ((axr_ars get "marks") getOrDefault [13, []]) select {ctrlShown _x};
    private _pl = ctrlPosition ((call axrtest_display) displayCtrl 13);
    private _edge = (_pl select 0) - (([13] call axr_fnc_iconInset) select 0);
    private _gaps = _pool apply {private _p = ctrlPosition _x; [((_p select 0) - _edge) / pixelW, ((_pl select 0) + 0.0078 - (_p select 0) - (_p select 2)) / pixelW]};
    [_gaps findIf {abs ((_x select 0) - (_x select 1)) > 1.6 || {(_x select 0) < 2.5}} == -1, format ["picture size %1: squares in the middle", _x], str (_gaps select [0, 1])] call axrtest_check;
    (format ["70_fb_size_%1", _x * 10]) call axrtest_shot;
    axr_imageScale = 1;
    sleep 0.6;
    private _h1 = (axr_ars get "left") getOrDefault ["height", 0];
    axr_imageScale = 2;
    sleep 0.6;
    private _h2 = (axr_ars get "left") getOrDefault ["height", 0];
    [_h2 > _h1 && {_h1 > 0}, format ["picture size %1: tiles change in the open Arsenal", _x], str [_h1, _h2]] call axrtest_check;
    call axrtest_close;
} forEach [0.7, 2, 1];
axr_imageScale = 1;
// a picture-in-picture camera of another script ends the Arsenal's camera: it comes back
call axrtest_open;
{
    _x params ["_when", "_ending"];
    private _c = "camera" camCreate [0, 0, 0];
    _c cameraEffect ["internal", "back", "axrtest_pip"];
    if (_ending) then {_c cameraEffect ["terminate", "back"]};
    sleep 0.6;
    private _far = (AGLToASL positionCameraToWorld [0, 0, 0]) distance (getPosASL ace_arsenal_camera);
    [_far < 0.2, "camera of the Arsenal back after " + _when, str _far] call axrtest_check;
    _c cameraEffect ["terminate", "back"];
    camDestroy _c;
    sleep 0.4;
} forEach [["a picture-in-picture camera", false], ["one that ends again", true]];
axr_imageScale = 1.2;
// dark letters on light values only (helmets of the data mod have black, sand and camouflage)
private _light = [];
if (isClass (configFile >> "XtdGearModels" >> "CfgWeapons" >> "acebi_combat_helm") || {isClass (configFile >> "CfgWeapons" >> "H_HelmetB")}) then {
    player addHeadgear "H_HelmetB";
    call axrtest_close;
    call axrtest_open;
    _d = call axrtest_display;
    [2008] call _fnc_tab;
    {
        private _text = (_x select 6) getVariable ["axr_text", controlNull];
        if (!isNull _text) then {
            private _isLight = _text getVariable ["axr_light", false];
            _light pushBack [ctrlText _text, _isLight, (ctrlTextColor _text) select 0, ctrlText ((_x select 6) getVariable "axr_pic")];
        };
    } forEach ((axr_ars get "left") getOrDefault ["cells", []]);
    axr_showIcon = false;
    sleep 0.6;
    "69_fb_letters" call axrtest_shot;
    // tick and border, each switched in the open Arsenal; then another value is chosen and both move there
    private _fnc_signs = {
        params ["_name"];
        private _bad = [];
        private _chosen = 0;
        {
            _x params ["", "", "", "", "_value", "_check", "_button"];
            if (!isNull (_button getVariable ["axr_pic", controlNull])) then {
                private _on = cbChecked _check;
                if (_on) then {_chosen = _chosen + 1};
                private _border = (_button getVariable ["axr_border", []]) select {(ctrlPosition _x) select 2 > 0};
                (ctrlPosition _button) params ["_bx", "_by", "_bw", "_bh"];
                private _out = _border findIf {(ctrlPosition _x) params ["_sx", "_sy", "_sw", "_sh"]; _sx < _bx - 0.0001 || {_sy < _by - 0.0001} || {_sx + _sw > _bx + _bw + 0.0001} || {_sy + _sh > _by + _bh + 0.0001}} != -1;
                if ((count _border) != ([0, 4] select (_on && axr_showBorder)) || {_out} || {(ctrlFade _check < 0.01) isNotEqualTo axr_showTick}) then {_bad pushBack [_value, _on, count _border, ctrlFade _check]};
            };
        } forEach ((axr_ars get "left") getOrDefault ["cells", []]);
        [_bad isEqualTo [] && {_chosen == 1}, format ["chosen value, %1: tick %2, border %3", _name, axr_showTick, axr_showBorder], str _bad] call axrtest_check;
    };
    {
        _x params ["_name"];
        {
            axr_showTick = _x select 0;
            axr_showBorder = _x select 1;
            sleep 0.5;
            [_name] call _fnc_signs;
            (format ["72_fb_%1_%2%3", _name, parseNumber axr_showTick, parseNumber axr_showBorder]) call axrtest_shot;
            sleep 0.5;
        } forEach [[true, false], [true, true], [false, true], [false, false]];
        if (_name == "standard") then {
            axr_showBorder = true;
            private _cells = (axr_ars get "left") getOrDefault ["cells", []];
            private _i = _cells findIf {ctrlText (_x select 6) == "Sand"};
            if (_i >= 0) then {[(_cells select _i) select 6] call axr_fnc_uiClick};
            sleep 0.8;
        };
    } forEach [["standard"], ["sand"]];
    axr_showTick = true;
    axr_showBorder = false;
    sleep 0.4;
    [_light isNotEqualTo [] && {_light findIf {((_x select 2) < 0.5) isNotEqualTo (_x select 1)} == -1}, "dark letters exactly on light values", str _light] call axrtest_check;
    private _sand = _light select {(_x select 0) == "Sand"};
    [_sand isEqualTo [] || {(_sand select 0) select 1}, "sand counts as light", str _sand] call axrtest_check;
};
call axrtest_close;
profileNamespace setVariable ["axr_layout", nil];
profileNamespace setVariable ["axr_cl_mode", nil];
