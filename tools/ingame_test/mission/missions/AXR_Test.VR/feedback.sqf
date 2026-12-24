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

// every row of the backpack tab that belongs to one model
[2014] call _fnc_tab;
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
        [_d, _bar, false] call ace_arsenal_fnc_handleSearchbar;
        sleep 0.5;
        private _n = 0;
        for "_i" from 0 to (lbSize _l) - 1 do {if ((_l lbData _i) == _cls) then {_n = _n + 1}};
        [_n == 1, format ["search '%1' finds %2", _x, _cls], format ["%1 rows", lbSize _l]] call axrtest_check;
    } forEach [getText (configFile >> "CfgVehicles" >> _cls >> "displayName"), _cls];
} forEach _hidden;
[backpack player == _pack, "the backpack is still worn after the searches", backpack player] call axrtest_check;
"63_fb_search" call axrtest_shot;
_bar ctrlSetText "";
[_d, _bar, false] call ace_arsenal_fnc_handleSearchbar;
sleep 0.5;
[backpack player == _pack, "worn after the search is empty again", format ["%1, %2 rows", backpack player, lbSize _l]] call axrtest_check;
// marks (dots) at the end of the rows, at the top, in between and at the end of the list
if (!isNil "axr_fnc_rowIcons") then {
    [2010] call _fnc_tab;
    {
        _l ctrlSetScrollValues [_x, -1];
        sleep 0.4;
        private _pool = ((axr_ars get "marks") getOrDefault [13, []]) select {ctrlShown _x};
        format ["feedback brushes at scroll %1 (%2): %3, first '%4' mouse %5", _x, (ctrlScrollValues _l) select 0, count _pool,
            _l lbText ((_pool param [0, _l]) getVariable ["axr_row", -1]), ctrlEnabled (_pool param [0, _l])] call axrtest_log;
        [_pool isNotEqualTo [], format ["marks shown at scroll %1", _x]] call axrtest_check;
        // before the logo, in their row (lower where the name reaches them), without mouse and tooltip
        ([_l] call axr_fnc_listView) params ["_first", "", "_rowH"];
        private _pl = ctrlPosition _l;
        private _off = _pool select {
            (ctrlPosition _x) params ["_mx", "_my", "_mw", "_mh"];
            private _ry = (_pl select 1) + ((_x getVariable "axr_row") - _first) * _rowH;
            ctrlEnabled _x || {ctrlTooltip _x != ""} || {_mx < (_pl select 0) + 0.25 * (_pl select 2)} || {_mx + _mw > (_pl select 0) + (_pl select 2)} || {abs (_my + _mh / 2 - _ry - ([0.5, 0.86] select (_x getVariable "axr_low")) * _rowH) > 1.5 * pixelH} || {abs (_mw / pixelW - _mh / pixelH) > 0.1} || {_mh / pixelH < 2.9} || {count (_x getVariable "axr_squares") != 3} || {(_x getVariable "axr_squares") findIf {!ctrlShown _x} != -1}
        };
        [_off isEqualTo [], format ["marks lie at the end of their rows at scroll %1", _x], str (_off apply {[_l lbText (_x getVariable "axr_row"), _x getVariable "axr_low", ctrlPosition _x]})] call axrtest_check;
        (format ["65_fb_brush_%1", _forEachIndex]) call axrtest_shot;
    } forEach [0, 0.13, 0.5, 1];
    // icon, text, both, off, changed in the open Arsenal: every row with options has its sign
    [2008] call _fnc_tab;
    {
        axr_rowMark = _x;
        sleep 0.6;
        private _dots = (((axr_ars get "marks") getOrDefault [13, []]) select {ctrlShown _x}) apply {_x getVariable "axr_row"};
        ([_l] call axr_fnc_listView) params ["_first", "_fits"];
        private _bad = [];
        private _texts = 0;
        for "_i" from ceil _first to ((floor (_first + _fits)) min (lbSize _l)) - 2 do {
            private _has = false;
            private _mode = _x;
            isNil {   // in one frame: the lists must not see the other value
                axr_rowMark = "icon";
                _has = [false, "CfgWeapons", _l lbData _i] call axr_fnc_hasOptions;
                axr_rowMark = _mode;
            };
            private _text = (_l lbTextRight _i) != "";
            if (_text) then {_texts = _texts + 1};
            private _ok = switch (_x) do {
                case "icon": {(_i in _dots) isEqualTo _has && {!_text}};
                case "text": {((_i in _dots) || _text) isEqualTo _has && {!((_i in _dots) && _text)}};
                case "both": {(_i in _dots) isEqualTo _has && {!_text || _has}};
                default {!(_i in _dots) && {!_text}};
            };
            if (!_ok) then {_bad pushBack [_i, _l lbText _i, _has, _text]};
        };
        [_bad isEqualTo [], format ["sign in the list: %1 (%2 dots, %3 texts)", _x, count _dots, _texts], str _bad] call axrtest_check;
        (format ["68_fb_mark_%1", _x]) call axrtest_shot;
    } forEach ["text", "both", "off", "icon"];
    // block folded: arrow and line
    [2002] call _fnc_tab;
    private _bl = (axr_ars get "right") get "blocks";
    if (_bl isNotEqualTo []) then {[(_bl select 0) select 3] call axr_fnc_uiFold; sleep 0.4; "66_fb_fold" call axrtest_shot; [(_bl select 0) select 3] call axr_fnc_uiFold};
    // outline: only around the chosen value
    private _frames = [];
    {
        private _button = _x select 6;
        if (!isNull _button && {!isNull (_button getVariable ["axr_frame", controlNull])}) then {
            private _alpha = (ctrlTextColor (_button getVariable "axr_frame")) select 3;
            private _want = [0, 0.9] select (cbChecked (_x select 5));
            _frames pushBack [ctrlText _button, _alpha, _want];
        };
    } forEach (((axr_ars get "left") getOrDefault ["cells", []]) + ((axr_ars get "right") getOrDefault ["cells", []]));
    [_frames isNotEqualTo [] && {_frames findIf {abs ((_x select 1) - (_x select 2)) > 0.02} == -1}, "outline only around the chosen value", str _frames] call axrtest_check;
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
    // gear and magnifier at the end of the search bar
    private _pG = ctrlPosition (axr_ars get "gear");
    private _pM = ctrlPosition (_d displayCtrl 41);
    private _pS = ctrlPosition (_d displayCtrl 18);
    [abs ((_pS select 0) + (_pS select 2) - (_pM select 0)) < 2 * pixelW && {abs ((_pM select 0) + (_pM select 2) - (_pG select 0)) < 2 * pixelW}
        && {abs ((_pG select 1) - (_pM select 1)) < 2 * pixelH}, "search bar, magnifier and gear in one line", str [_pS, _pM, _pG]] call axrtest_check;
    // sizes: settings window, then the Arsenal opened again with them
    call axr_fnc_setOpen;
    sleep 0.6;
    "67_fb_settings" call axrtest_shot;
    private _w = axr_ars getOrDefault ["settings", displayNull];
    if (!isNull _w) then {_w closeDisplay 2};
    call axrtest_close;
};
call axrtest_close;
// sorting not remembered (default): the stored choice "by checklist" does not count, also in the second opening
axr_rememberSort = false;
{
    call axrtest_open;
    _d = call axrtest_display;
    private _sorts = [16, 17] apply {(_d displayCtrl _x) lbText (lbCurSel (_d displayCtrl _x))};
    [!(axr_cl_sortName in _sorts) && {(lbCurSel (_d displayCtrl 16)) == 0}, format ["opening %1 starts alphabetically", _x], str _sorts] call axrtest_check;
    {private _c = _d displayCtrl _x; for "_i" from 0 to (lbSize _c) - 1 do {if ((_c lbText _i) == axr_cl_sortName) then {_c lbSetCurSel _i}}} forEach [16, 17];
    sleep 0.6;
    call axrtest_close;
} forEach [1, 2];
// picture size: rows follow at the next opening, tiles at once
{
    axr_imageScale = _x;
    call axrtest_open;
    private _rowPx = (([13] call axr_fnc_listMetrics) select 2) / pixelH;
    private _wantPx = round (7 * _x * pixelGridNoUIScale * 0.25);
    [abs (_rowPx - _wantPx) < 0.6, format ["picture size %1: row height", _x], str [_rowPx, _wantPx]] call axrtest_check;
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
    "69_fb_letters" call axrtest_shot;
    [_light isNotEqualTo [] && {_light findIf {((_x select 2) < 0.5) isNotEqualTo (_x select 1)} == -1}, "dark letters exactly on light values", str _light] call axrtest_check;
    private _sand = _light select {(_x select 0) == "Sand"};
    [_sand isEqualTo [] || {(_sand select 0) select 1}, "sand counts as light", str _sand] call axrtest_check;
};
call axrtest_close;
profileNamespace setVariable ["axr_layout", nil];
profileNamespace setVariable ["axr_cl_mode", nil];
