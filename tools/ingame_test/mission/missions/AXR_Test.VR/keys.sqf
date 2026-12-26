// Phase keys: arrow keys through the item lists, symbols and search in a container (Mia 2026-12-23).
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
profileNamespace setVariable ["axr_cl_mode", [false, false]];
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
private _l = _d displayCtrl 13;
// arrow keys: one row per key, the keyboard stays in its list, the selected row stays in view
private _fnc_walk = {
    params ["_list", "_name", "_max"];
    private _table = ctrlIDC _list == 15;
    private _cur = {if (_table) then {lnbCurSelRow _list} else {lbCurSel _list}};
    private _n = ((if (_table) then {(lnbSize _list) select 0} else {lbSize _list}) - 1) min _max;
    // what a click on the first row does: the press names the list, the selection may move the focus in the same frame
    axr_ars set ["userAt", diag_tickTime];
    axr_ars set ["listAt", diag_tickTime];
    axr_ars set ["keyList", _list];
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
private _row = lbCurSel _l;   // the walk ends at <Empty>, where the right side is hidden
[_l, "weapons", 35] call _fnc_walk;
_l lbSetCurSel _row;
sleep 1;
[_row > 0 && {ctrlShown (_d displayCtrl 14)}, "right list shown for the optics", str _row] call axrtest_check;
[_d displayCtrl 14, "optics", 30] call _fnc_walk;
[2010] call _fnc_tab;
[_l, "uniforms", 30] call _fnc_walk;
// contents of the backpack: symbols before the amount, search for a grouped variant
[2014] call _fnc_tab;
for "_i" from 0 to (lbSize _l) - 1 do {if ((_l lbData _i) == _pack) exitWith {_l lbSetCurSel _i}};
sleep 1;
private _n15 = _d displayCtrl 15;
if (((axr_ars get "right") get "mode") == "cargo") then {
    [_n15, "container", 40] call _fnc_walk;
    private _pool = ((axr_ars get "marks") getOrDefault [15, []]) select {ctrlShown _x};
    [_pool isNotEqualTo [], "symbols in the container list", str count _pool] call axrtest_check;
    "70_fb_cargo" call axrtest_shot;
    if (_pool isNotEqualTo []) then {
        private _sb = _d displayCtrl 19;
        private _cls = _n15 lnbData [(_pool select 0) getVariable ["axr_row", 0], 0];
        private _models = (((axr_ars get "right") get "attAllowed") getOrDefault [((["CfgWeapons", _cls] call axr_fnc_modelOf) select 0) get "key", [0, []]]) select 1;
        private _names = (_models - [_cls]) apply {getText (configFile >> "CfgWeapons" >> _x >> "displayName")};
        if (_names isNotEqualTo []) then {
            _sb ctrlSetText (_names select 0);
            isNil {[_d, _sb, false] call ace_arsenal_fnc_handleSearchbar};
            sleep 0.5;
            private _hits = 0;
            for "_i" from 0 to ((lnbSize _n15) select 0) - 1 do {if ((_n15 lnbText [_i, 1]) == (_names select 0)) then {_hits = _hits + 1}};
            [_hits == 1, format ["container search finds '%1'", _names select 0], str _hits] call axrtest_check;
            _sb ctrlSetText "";
            isNil {[_d, _sb, false] call ace_arsenal_fnc_handleSearchbar};
        };
    };
} else {
    [false, "backpack shows its contents"] call axrtest_check;
};
call axrtest_close;
profileNamespace setVariable ["axr_layout", nil];
profileNamespace setVariable ["axr_cl_mode", nil];
