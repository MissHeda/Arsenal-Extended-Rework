// Phase fixes: what the review before the release found (2026-12-27)
axrtest_errors = [];
addMissionEventHandler ["ScriptError", {params ["_text", "_file", "_line"]; axrtest_errors pushBack format ["%1:%2 %3", _file, _line, _text]}];
private _a = "U_B_CombatUniform_mcam";
private _b = "U_B_CombatUniform_mcam_tshirt";
private _d = displayNull;
private _fnc_open = {
    params ["_offers"];
    call axrtest_close;
    if (_offers isEqualTo []) then {[player, player, true] call ace_arsenal_fnc_openBox} else {
        [player, true] call ace_arsenal_fnc_removeBox;
        [player, _offers] call ace_arsenal_fnc_initBox;
        [player, player] call ace_arsenal_fnc_openBox;
    };
    private _t0 = diag_tickTime;
    waitUntil {!isNull (call axrtest_display) || {diag_tickTime - _t0 > 60}};
    sleep 2;
    _d = call axrtest_display;
};
// ----- 1: a worn class that stands in no list of ACE's stays on when the loadout screen closes -----
removeUniform player; player forceAddUniform _a; {player addItemToUniform _x} forEach ["FirstAidKit", "SmokeShell"];
player addVest "V_PlateCarrier1_rgr"; player addBackpack "B_Kitbag_mcamo";
private _mA = ["CfgWeapons", _a] call axr_fnc_modelOf;
private _mB = ["CfgWeapons", _b] call axr_fnc_modelOf;
[!isNil "_mA" && {!isNil "_mB"} && {((_mA select 0) get "key") == ((_mB select 0) get "key")}, "set up: two variants of one uniform"] call axrtest_check;
[[_a, "V_PlateCarrier1_rgr", "B_Kitbag_mcamo", "FirstAidKit", "SmokeShell"]] call _fnc_open;
2010 call axrtest_tab;
sleep 1;
private _kept = uniformItems player;   // ACE turns first aid kits into its own things
isNil {["left", _b] call axr_fnc_uiPick};
sleep 0.6;
[uniform player == _b && {_kept isNotEqualTo []} && {uniformItems player isEqualTo _kept}, "the hidden one is put on with its contents", str [uniform player, uniformItems player]] call axrtest_check;
createDialog "ace_arsenal_loadoutsDisplay";
sleep 1.2;
(findDisplay 1127002) closeDisplay 2;
sleep 1;
[uniform player == _b && {_kept isNotEqualTo []} && {uniformItems player isEqualTo _kept}, "it stays on after the loadout screen", str [uniform player, uniformItems player]] call axrtest_check;
{_x call axrtest_tab; sleep 0.5} forEach [2012, 2010];
[uniform player == _b && {_kept isNotEqualTo []} && {uniformItems player isEqualTo _kept}, "and after other tabs", str [uniform player, uniformItems player]] call axrtest_check;

// ----- 2: favourites -----
[[]] call _fnc_open;
private _oldFav = +ace_arsenal_favorites;
private _list = _d displayCtrl 13;
private _fnc_rows = {private _r = []; for "_i" from 0 to lbSize _list - 1 do {_r pushBack toLowerANSI (_list lbData _i)}; _r};
{ace_arsenal_favorites set [toLowerANSI _x, nil]} forEach [_a, _b, "V_TacVest_oli"];
removeUniform player; player forceAddUniform "U_C_Poloshirt_blue";
isNil {[true] call ace_arsenal_fnc_refresh};
2010 call axrtest_tab;
sleep 0.6;
private _all = call _fnc_rows;
ace_arsenal_favoritesOnly = true;
isNil {[_d, _d displayCtrl 2010] call ace_arsenal_fnc_fillLeftPanel};
sleep 0.6;
private _fav = call _fnc_rows;
[toLowerANSI _a in _fav && {toLowerANSI _b in _fav} && {count _fav < count _all} && {count (_fav arrayIntersect _fav) == count _fav}, "favourites of one group: each there, once", str _fav] call axrtest_check;
ace_arsenal_favoritesOnly = false;
isNil {[_d, _d displayCtrl 2010] call ace_arsenal_fnc_fillLeftPanel};
sleep 0.6;
[(call _fnc_rows) isEqualTo _all, "all items: as before", str [count _all, count (call _fnc_rows)]] call axrtest_check;
ace_arsenal_favorites = _oldFav;

// ----- the space an item needs, for attachments too -----
2010 call axrtest_tab;
sleep 0.4;
private _t = _d displayCtrl 15;
{
    _x params ["_idc", "_name"];
    isNil {[_d, _d displayCtrl _idc] call ace_arsenal_fnc_fillRightPanel};
    sleep 0.4;
    private _n = (lnbSize _t) select 0;
    if (_n == 0) then {("space: no " + _name) call axrtest_skip; continue};
    _t lnbSetCurSelRow 0;
    isNil {[_d, _t, 0, configFile >> "CfgWeapons" >> (_t lnbData [0, 0])] call ace_arsenal_fnc_handleStats; [_d, _t, 0, configFile >> "CfgWeapons" >> (_t lnbData [0, 0])] call axr_fnc_statPlace};
    sleep 0.3;
    private _word = localize "STR_axr_stat_space";
    private _is = (allControls _d) select {ctrlText _x == _word && {ctrlFade _x < 1}};
    [count _is == 1, "space needed stands there for " + _name, str count _is] call axrtest_check;
} forEach [[22, "sights"], [24, "rail"], [26, "muzzles"], [28, "bipods"], [38, "misc"]];

// ----- labels of the left list stay when only the right list changes -----
if (isClass (configFile >> "CfgPatches" >> "bwsk_acex")) then {
    2002 call axrtest_tab;
    sleep 1;
    private _fnc_labels = {private _n = 0; for "_i" from 0 to lbSize _list - 1 do {if ((_list lbTextRight _i) != "") then {_n = _n + 1}}; _n};
    private _before = call _fnc_labels;
    for "_i" from 1 to ((lbSize _list - 1) min 6) do {_list lbSetCurSel _i; sleep 0.2};
    [_before > 0 && {(call _fnc_labels) == _before}, "names of groups stay at every click", str [_before, call _fnc_labels]] call axrtest_check;
    private _sort = _d displayCtrl 16;
    _sort lbSetCurSel ([0, 1] select (lbCurSel _sort == 0));
    sleep 0.6;
    [(call _fnc_labels) == _before, "and after sorting", str (call _fnc_labels)] call axrtest_check;
    _sort lbSetCurSel 0;
    sleep 0.4;
} else {"labels: BWSK is not loaded" call axrtest_skip};
[["Rope 12.2 meters"] call axr_fnc_sortName == "rope 000012.2 meters" && {["Rope 12.2 meters"] call axr_fnc_sortName == "rope 000012.2 meters"} && {(["Überzug"] call axr_fnc_sortName) == "uberzug"}, "names for sorting, twice the same", ["Rope 12.2 meters"] call axr_fnc_sortName] call axrtest_check;
isNil {call axr_cl_fnc_buildModList};
private _mods = +axr_cl_mods;
private _t0 = diag_tickTime;
isNil {call axr_cl_fnc_buildModList};
[axr_cl_mods isEqualTo _mods && {count _mods > 0}, "checklist: the same list the second time", format ["%1 mods, %2 ms", count _mods, (diag_tickTime - _t0) * 1000]] call axrtest_check;

// ----- search on the right without grouping on the left -----
call axrtest_close;
private _was = axr_enableArsenal;
axr_enableArsenal = false;
[[]] call _fnc_open;
2014 call axrtest_tab;
sleep 0.6;
isNil {[_d, _d displayCtrl 34] call ace_arsenal_fnc_fillRightPanel};
sleep 0.6;
_t = _d displayCtrl 15;
private _fnc_table = {private _r = []; for "_i" from 0 to ((lnbSize _t) select 0) - 1 do {_r pushBack (_t lnbData [_i, 0])}; _r};
private _whole = call _fnc_table;
private _hidden = "";
{if !(_x in _whole) exitWith {_hidden = _x}} forEach ["SmokeShellPurple", "SmokeShellGreen", "SmokeShellBlue", "Chemlight_red", "Chemlight_blue"];
if (_hidden == "") then {"search: nothing grouped here" call axrtest_skip} else {
    (_d displayCtrl 19) ctrlSetText _hidden;
    isNil {[_d, _d displayCtrl 19] call ace_arsenal_fnc_handleSearchbar};
    sleep 0.6;
    [_hidden in (call _fnc_table), "a grouped variant is found on the right, left grouping off", str [_hidden, call _fnc_table]] call axrtest_check;
};
call axrtest_close;
axr_enableArsenal = _was;

// ----- swap in the field: checked again when the time is over -----
private _layout = ["CfgWeapons", 6, -1];
private _car = "B_MRAP_01_F" createVehicle (player getPos [15, 0]);
player moveInDriver _car;
sleep 1;
private _fnc_swap = {params ["_layout", "_to", ["_back", ""], ["_use", ""]]; isNil {["", "", [player, _layout, "Test", _to, _back, _use, 1, ["m", "o", "v"]]] call axr_fnc_ingameChange}};
player addHeadgear "H_HelmetB";
[_layout, "H_HelmetB_grass"] call _fnc_swap;
sleep 1.6;
[headgear player == "H_HelmetB_grass", "swap works", headgear player] call axrtest_check;
[_layout, "H_HelmetB"] call _fnc_swap;
sleep 0.3;
removeHeadgear player;
sleep 1.4;
[headgear player == "", "taken off meanwhile: no second helmet", headgear player] call axrtest_check;
removeUniform player;
player forceAddUniform _a;
[["CfgWeapons", 3, 0], _b] call _fnc_swap;
sleep 0.3;
removeUniform player;
sleep 1.4;
[uniform player == "", "the same with a uniform", uniform player] call axrtest_check;
player forceAddUniform _a;
player addHeadgear "H_HelmetB";
player addItemToUniform "Chemlight_green";   // no first aid kit: ACE turns those into its own things
private _n = {_x == "SmokeShell"} count (itemsWithMagazines player);
[_layout, "H_HelmetB_grass", "SmokeShell", "Chemlight_green"] call _fnc_swap;
[_layout, "H_HelmetB_grass", "SmokeShell", "Chemlight_green"] call _fnc_swap;
sleep 1.8;
[({_x == "SmokeShell"} count (itemsWithMagazines player)) == _n + 1 && {!("Chemlight_green" in (itemsWithMagazines player))}, "twice in a row: one thing used, one given back", str uniformItems player] call axrtest_check;
removeVest player; removeBackpack player;
while {player canAdd "H_Cap_red"} do {player addItem "H_Cap_red"};
private _caps = {_x == "H_Cap_red"} count items player;
player addHeadgear "H_HelmetB";
private _cargo = count itemCargo _car;
[_layout, "H_HelmetB_grass", "H_Cap_red", ""] call _fnc_swap;
sleep 1.6;
["H_Cap_red" in itemCargo _car && {({_x == "H_Cap_red"} count items player) == _caps}, "no space: the thing given back lies in the vehicle", str [_caps, items player, itemCargo _car]] call axrtest_check;
moveOut player;
sleep 0.5;
deleteVehicle _car;
[axrtest_errors isEqualTo [], "no script error", str (axrtest_errors select [0, 4])] call axrtest_check;
