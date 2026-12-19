{
    private _m = ["CfgWeapons", _x, false] call axr_fnc_modelOf;
    format ["zo4 class %1: baseWeapon %2, model %3 order %4", _x, _x call ace_arsenal_fnc_baseWeapon,
        if (isNil "_m") then {"-"} else {(_m select 0) get "key"}, if (isNil "_m") then {-1} else {_m select 1}] call axrtest_log;
} forEach ["bwsk_ZO4x30I_Black", "bwsk_ZO4x30I_FDE", "bwsk_ZO4x30I_Snow", "bwsk_ZO4x30I_NSV_Black", "bwsk_ZO4x30I_NSV_FDE", "bwsk_ZO4x30I_NSV_Snow"];
format ["remembered variants: %1", profileNamespace getVariable ["axr_lastVariant", "none"]] call axrtest_log;
// Phase "probe2": the attachment cases the reopen phase could not explain (2026-12-19).
// a) can the engine mount the variant the panel offers?  b) what do the option cells of the ZO4x30I show?
{
    _x params ["_w", "_from", "_to", "_slot"];
    removeAllWeapons player;
    player addWeapon _w;
    player addPrimaryWeaponItem _from;
    private _before = primaryWeaponItems player;
    player addWeaponItem [_w, _to, true];
    private _after = primaryWeaponItems player;
    format ["mount %1 on %2: before %3 after %4; engine compatibleItems %5, CBA %6", _to, _w, _before, _after,
        (toLowerANSI _to) in ((compatibleItems [_w, _slot]) apply {toLowerANSI _x}),
        (toLowerANSI _to) in (([_w, _slot] call CBA_fnc_compatibleItems) apply {toLowerANSI _x})] call axrtest_log;
} forEach [
    ["bwsk_mcc_HK437_400_9_BLK_300", "bwsk_mcc_AR18_MAWL_18650_BLK_IRL", "bwsk_mcc_MAWL_BLK_IRL", "PointerSlot"],
    ["bwsk_mcc_HK437_400_9_BLK_300", "bwsk_mcc_AR18_MAWL_18650_BLK_IRL", "bwsk_mcc_AR18_MAWL_18650_FDE_IRL", "PointerSlot"],
    ["bwsk_mcc_HK416A8_556_11_BLK_HK", "bwsk_mcc_MicroT2_UnityX_DFDE", "bwsk_mcc_MicroT2", "CowsSlot"],
    ["bwsk_mcc_HK416A8_556_11_BLK_HK", "bwsk_mcc_MicroT2_UnityX_DFDE", "bwsk_mcc_MicroT2_UnityX_FDE", "CowsSlot"],
    ["bwsk_G27_Black", "bwsk_G27_VarioRay_Black", "bwsk_mcc_VarioRay_IRL", "PointerSlot"],
    ["bwsk_G27_Black", "bwsk_G27_VarioRay_Black", "bwsk_G27_VarioRay_FDE", "PointerSlot"]
];

// the same through the panel: HK437 with the AR18 MAWL, rail tab, click "side"
removeAllWeapons player;
player addWeapon "bwsk_mcc_HK437_400_9_BLK_300";
player addPrimaryWeaponItem "bwsk_mcc_AR18_MAWL_18650_BLK_IRL";
call axrtest_open;
private _d = call axrtest_display;
isNil {[_d, _d displayCtrl 24] call ace_arsenal_fnc_fillRightPanel};
sleep 1;
"61_mawl_panel" call axrtest_shot;
private _right = axr_ars get "right";
{
    _x params ["_base", "_kind", "_oi", "_vi", "_value", "_check", "_button"];
    format ["cell %1 option %2 value %3 checked %4 shown %5 enabled %6 text %7", _base, _oi, _value, cbChecked _check, ctrlShown _button, ctrlEnabled _check, ctrlText _button] call axrtest_log;
} forEach (_right get "cells");
private _cell = ((_right get "cells") select {(_x select 4) == "side"}) param [0, []];
if (_cell isNotEqualTo []) then {
    private _lb = _d displayCtrl 14;
    format ["before click: sel %1 data %2 items %3", lbCurSel _lb, _lb lbData (lbCurSel _lb), primaryWeaponItems player] call axrtest_log;
    isNil {[_cell select 6] call axr_fnc_uiClick};
    format ["right after click (same frame): sel %1 data %2 items %3", lbCurSel _lb, _lb lbData (lbCurSel _lb), primaryWeaponItems player] call axrtest_log;
    sleep 1;
    format ["1 s later: sel %1 data %2 items %3", lbCurSel _lb, _lb lbData (lbCurSel _lb), primaryWeaponItems player] call axrtest_log;
    "62_mawl_after_click" call axrtest_shot;
};
call axrtest_close;

// ZO4x30I: which cells show as chosen
removeAllWeapons player;
player addWeapon "bwsk_mcc_HK416A8_556_11_BLK_HK";
player addPrimaryWeaponItem "bwsk_ZO4x30I_Black";
format ["zo4 after addPrimaryWeaponItem: %1", primaryWeaponItems player] call axrtest_log;
sleep 1;
format ["zo4 1 s later: %1", primaryWeaponItems player] call axrtest_log;
call axrtest_open;
format ["zo4 arsenal open: %1, ACE current %2", primaryWeaponItems player, (missionNamespace getVariable ["ace_arsenal_currentItems", []]) param [18, []]] call axrtest_log;
_d = call axrtest_display;
private _ehItem = ["ace_arsenal_weaponItemChanged", {
    params ["_weapon", "_item", "_index"];
    format ["zo4 weaponItemChanged %1 index %2, stack %3", _item, _index, diag_stacktrace apply {[_x select 0, _x select 1]}] call axrtest_log;
}] call CBA_fnc_addEventHandler;
private _rowsOf = {
    private _lb = _d displayCtrl 14;
    private _r = [];
    for "_i" from 0 to (lbSize _lb) - 1 do {if ("zo4" in toLowerANSI (_lb lbData _i)) then {_r pushBack (_lb lbData _i)}};
    [_r, lbCurSel _lb, _lb lbData (lbCurSel _lb)]
};
axr_enableRightPanel = false;
isNil {[_d, _d displayCtrl 22] call ace_arsenal_fnc_fillRightPanel};
format ["zo4 optic tab, rework right panel off: items %1, ZO4 rows/sel %2", primaryWeaponItems player, call _rowsOf] call axrtest_log;
axr_enableRightPanel = true;
private _ehSel = (_d displayCtrl 14) ctrlAddEventHandler ["LBSelChanged", {
    params ["_ctrl", "_i"];
    format ["zo4 LBSelChanged row %1 data %2, stack %3", _i, _ctrl lbData _i, diag_stacktrace apply {[_x select 0, _x select 1]}] call axrtest_log;
}];
private _ehFilled = ["ace_arsenal_rightPanelFilled", {
    private _lb = (_this select 0) displayCtrl 14;
    private _r = [];
    for "_i" from 0 to (lbSize _lb) - 1 do {if ("zo4" in toLowerANSI (_lb lbData _i)) then {_r pushBack [_i, _lb lbData _i]}};
    format ["zo4 rightPanelFilled (after the rework's handler): ACE current %1, ZO4 rows %2, cursel %3", (missionNamespace getVariable ["ace_arsenal_currentItems", []]) param [18, []], _r, lbCurSel _lb] call axrtest_log;
}] call CBA_fnc_addEventHandler;
isNil {[_d, _d displayCtrl 24] call ace_arsenal_fnc_fillRightPanel};
isNil {[_d, _d displayCtrl 22] call ace_arsenal_fnc_fillRightPanel};
format ["zo4 optic tab filled: %1, ZO4 rows/sel %2", primaryWeaponItems player, call _rowsOf] call axrtest_log;
sleep 0.5;
format ["zo4 0.5 s later: %1", primaryWeaponItems player] call axrtest_log;
["ace_arsenal_weaponItemChanged", _ehItem] call CBA_fnc_removeEventHandler;
["ace_arsenal_rightPanelFilled", _ehFilled] call CBA_fnc_removeEventHandler;
(_d displayCtrl 14) ctrlRemoveEventHandler ["LBSelChanged", _ehSel];
sleep 1;
"63_zo4_panel" call axrtest_shot;
_right = axr_ars get "right";
format ["zo4: cls %1 values %2 items %3", _right get "cls", _right get "values", primaryWeaponItems player] call axrtest_log;
{
    _x params ["_base", "_kind", "_oi", "_vi", "_value", "_check", "_button"];
    format ["cell %1 option %2 value %3 checked %4 shown %5 enabled %6 text %7", _base, _oi, _value, cbChecked _check, ctrlShown _button, ctrlEnabled _check, ctrlText _button] call axrtest_log;
} forEach (_right get "cells");
call axrtest_close;
