// Phase feedback: Mia's report 2026-12-22. Sort choice that jumps back to the checklist, right side beside a wide
// list, search for a variant that has no row of its own.
private _opt = ["bwsk_ZO4x30I_Black", "optic_Aco"] select {isClass (configFile >> "CfgWeapons" >> _x)} select 0;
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
profileNamespace setVariable ["axr_layout", [1, [], [false, false], [-1, -1], [109, 129]]];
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

// frame, background and load bar as wide as their list, at three widths, set in one tab and looked at in the others:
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
    private _h = safeZoneH - ([34, 28] select _wide) * _gh;
    {
        private _p = ctrlPosition (_d displayCtrl _x);
        if (abs ((_p select 3) - _h) > 0.1 * _gh) then {_bad pushBack format ["%1: h %2 instead of %3", _x, _p select 3, _h]};
    } forEach [5, 6];
    [_bad isEqualTo [], format ["backgrounds as wide as the lists: %1", _name], str _bad] call axrtest_check;
};
{
    _x params ["_wl", "_wr", "_from"];
    [_from] call _fnc_tab;
    axr_layout set [4, [_wl, _wr]];
    isNil {call axr_fnc_layoutWidth};
    sleep 0.3;
    [format ["%1/%2 set in tab %3", _wl, _wr, _from], _from] call _fnc_back;
    {
        [_x] call _fnc_tab;
        [format ["%1/%2 set in tab %3, now tab %4", _wl, _wr, _from, _x], _x] call _fnc_back;
    } forEach [2010, 2014, 2002, 2010];
} forEach [[109, 129, 2010], [80, 80, 2002], [95, 110, 2002], [109, 129, 2014]];
[((ctrlPosition (_d displayCtrl 14)) select 2) > 100 * pixelW * pixelGridNoUIScale * 0.25, "the right list really is wider than ACE's", str ctrlPosition (_d displayCtrl 14)] call axrtest_check;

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
// brushes in the rows, at the top, in between and at the end of the list
if (!isNil "axr_fnc_rowIcons") then {
    [2010] call _fnc_tab;
    {
        _l ctrlSetScrollValues [_x, -1];
        sleep 0.4;
        private _pool = ((axr_ars get "brushes") getOrDefault [13, []]) select {ctrlShown _x};
        format ["feedback brushes at scroll %1 (%2): %3, first '%4' tip '%5'", _x, (ctrlScrollValues _l) select 0, count _pool,
            _l lbText ((_pool param [0, _l]) getVariable ["axr_row", -1]), ctrlTooltip (_pool param [0, _l])] call axrtest_log;
        [_pool isNotEqualTo [], format ["brushes shown at scroll %1", _x]] call axrtest_check;
        (format ["65_fb_brush_%1", _forEachIndex]) call axrtest_shot;
    } forEach [0, 0.13, 0.5, 1];
    // block folded: arrow and line
    [2002] call _fnc_tab;
    private _bl = (axr_ars get "right") get "blocks";
    if (_bl isNotEqualTo []) then {[(_bl select 0) select 3] call axr_fnc_uiFold; sleep 0.4; "66_fb_fold" call axrtest_shot; [(_bl select 0) select 3] call axr_fnc_uiFold};
    // gear and magnifier at the end of the search bar, white pointer
    private _pG = ctrlPosition (axr_ars get "gear");
    private _pM = ctrlPosition (_d displayCtrl 41);
    private _pS = ctrlPosition (_d displayCtrl 18);
    [abs ((_pS select 0) + (_pS select 2) - (_pM select 0)) < 2 * pixelW && {abs ((_pM select 0) + (_pM select 2) - (_pG select 0)) < 2 * pixelW}
        && {abs ((_pG select 1) - (_pM select 1)) < 2 * pixelH}, "search bar, magnifier and gear in one line", str [_pS, _pM, _pG]] call axrtest_check;
    [getArray (configFile >> "CfgWrapperUI" >> "Cursors" >> "axr_resize" >> "color") isEqualTo [1, 1, 1, 1], "white resize pointer"] call axrtest_check;
    // arrow keys: one row per key, the keyboard stays in its list, the selected row stays in view
    private _fnc_walk = {
        params ["_list", "_name", "_max"];
        private _table = ctrlIDC _list == 15;
        private _cur = {if (_table) then {lnbCurSelRow _list} else {lbCurSel _list}};
        private _n = ((if (_table) then {(lnbSize _list) select 0} else {lbSize _list}) - 1) min _max;
        axr_ars set ["userAt", diag_tickTime];
        ctrlSetFocus _list;
        if (_table) then {_list lnbSetCurSelRow 0} else {_list lbSetCurSel 0};
        sleep 0.5;
        private _bad = [];
        private _unseen = [];
        {
            _x params ["_dik", "_dir"];
            for "_i" from 1 to _n do {
                private _from = call _cur;
                private _frame = diag_frameNo;
                isNil {[_d, _dik] call axr_fnc_key};
                waitUntil {diag_frameNo > _frame + 7};
                private _to = call _cur;
                if (_to - _from != _dir || {focusedCtrl _d isNotEqualTo _list}) then {_bad pushBack [_from, _to, ctrlIDC focusedCtrl _d]};
                ([_list] call axr_fnc_listView) params ["_first", "_fits"];
                if (_to < _first - 0.1 || {_to + 1 > _first + _fits + 0.1}) then {_unseen pushBack [_to, _first, _fits]};
            };
        } forEach [[208, 1], [200, -1]];
        [_n > 2 && {_bad isEqualTo []}, format ["arrow keys in %1: %2 rows down and up", _name, _n], str (_bad select [0, 5])] call axrtest_check;
        [_unseen isEqualTo [], format ["arrow keys in %1: selected row in view", _name], str (_unseen select [0, 5])] call axrtest_check;
    };
    [2002] call _fnc_tab;
    [_l, "weapons", 70] call _fnc_walk;
    for "_i" from 0 to (lbSize _l) - 1 do {if ((_l lbData _i) == _rifle || {(_l lbData _i) == primaryWeapon player}) exitWith {_l lbSetCurSel _i}};
    sleep 1;
    [_d displayCtrl 14, "optics", 40] call _fnc_walk;
    [2010] call _fnc_tab;
    [_l, "uniforms", 50] call _fnc_walk;
    // contents of the backpack: symbols before the amount, search for a grouped variant
    [2014] call _fnc_tab;
    for "_i" from 0 to (lbSize _l) - 1 do {if ((_l lbData _i) == _pack) exitWith {_l lbSetCurSel _i}};
    sleep 1;
    private _n15 = _d displayCtrl 15;
    if (((axr_ars get "right") get "mode") == "cargo") then {
        [_n15, "container", 40] call _fnc_walk;
        private _pool = ((axr_ars get "brushes") getOrDefault [15, []]) select {ctrlShown _x};
        [_pool isNotEqualTo [], "symbols in the container list", str count _pool] call axrtest_check;
        "70_fb_cargo" call axrtest_shot;
        if (_pool isNotEqualTo []) then {
            private _sb = _d displayCtrl 19;
            private _cls = _n15 lnbData [(_pool select 0) getVariable ["axr_row", 0], 0];
            private _models = keys (((["CfgWeapons", _cls] call axr_fnc_modelOf) select 0) getOrDefault ["classes", createHashMap]);
            private _names = (_models - [_cls]) apply {getText (configFile >> "CfgWeapons" >> _x >> "displayName")};
            if (_names isNotEqualTo []) then {
                _sb ctrlSetText (_names select 0);
                [_d, _sb, false] call ace_arsenal_fnc_handleSearchbar;
                sleep 0.5;
                private _hits = 0;
                for "_i" from 0 to ((lnbSize _n15) select 0) - 1 do {if ((_n15 lnbText [_i, 1]) == (_names select 0)) then {_hits = _hits + 1}};
                [_hits == 1, format ["container search finds '%1'", _names select 0], str _hits] call axrtest_check;
                _sb ctrlSetText "";
                [_d, _sb, false] call ace_arsenal_fnc_handleSearchbar;
            };
        };
    } else {
        [false, "backpack shows its contents"] call axrtest_check;
    };
    // sizes: settings window, then the Arsenal opened again with them
    call axr_fnc_setOpen;
    sleep 0.6;
    "67_fb_settings" call axrtest_shot;
    private _w = axr_ars getOrDefault ["settings", displayNull];
    if (!isNull _w) then {_w closeDisplay 2};
    call axrtest_close;
    axr_textScale = 1.3;
    axr_pictureScale = 1.5;
    call axrtest_open;
    _d = call axrtest_display;
    [2010] call _fnc_tab;
    "68_fb_big" call axrtest_shot;
    [2002] call _fnc_tab;
    "69_fb_big_weapon" call axrtest_shot;
    axr_textScale = 1;
    axr_pictureScale = 1;
};
call axrtest_close;
profileNamespace setVariable ["axr_layout", nil];
profileNamespace setVariable ["axr_cl_mode", nil];
