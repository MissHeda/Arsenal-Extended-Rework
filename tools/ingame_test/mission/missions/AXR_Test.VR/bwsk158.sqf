// Phase bwsk158: the rework with BWSK Weapons 1.5.8 (switch states hidden from the Arsenal, scope 1).
// ZO4 Black, ZO4 with the NSV switched on by CBA's key function, a magnifier optic. The optic tab is filled the way
// ACE's tab button does it (its onButtonClick from the config; ctrlActivate does not reach the right tabs).
private _d = displayNull;

// what ACE's optic tab button runs
private _fnc_tabCode = {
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
    _code
};
private _optTab = [22] call _fnc_tabCode;
format ["bwsk158 optic tab onButtonClick: %1", _optTab] call axrtest_log;
private _fnc_clickTab = {
    params ["_d", "_idc", "_code"];
    if (_code == "") then {
        isNil {[_d, _d displayCtrl _idc] call ace_arsenal_fnc_fillRightPanel};
    } else {
        private _ctrl = _d displayCtrl _idc;
        isNil {[_ctrl] call compile _code};
    };
    sleep 0.6;
};
// the right panel: option titles, and every value that is offered must name a class
private _fnc_panel = {
    params ["_tag"];
    if (isNil "axr_ars") exitWith {format ["bwsk158 %1: without the rework, items %2", _tag, primaryWeaponItems player] call axrtest_log};
    private _right = axr_ars get "right";
    private _rec = _right get "rec";
    private _texts = (allControls (call axrtest_display)) apply {ctrlText _x} select {_x != ""};
    private _vorsatz = _texts select {"vorsatz" in toLowerANSI _x || {"nsv600" in toLowerANSI _x}};
    private _cells = (_right getOrDefault ["cells", []]) select {
        !isNull (_x select 6) && {ctrlShown (_x select 6)} && {!isNull (_x select 5)} && {ctrlEnabled (_x select 5)}
    };
    private _empty = [];
    if (!isNil "_rec") then {
        {
            private _f = [_rec, _right get "ids", _x select 2, _x select 4, 2, _right get "allowed"] call axr_fnc_find;
            if (isNil "_f" || {!(_f isEqualType [])} || {(_f param [0, ""]) isEqualTo ""}) then {_empty pushBack [_x select 2, _x select 4]};
        } forEach _cells;
    };
    format ["bwsk158 %1: panel %2, cls %3, values %4, offered %5, without class %6, Vorsatz texts %7, items %8", _tag,
        if (isNil "_rec") then {"-"} else {_rec get "name"}, _right get "cls", _right get "values",
        _cells apply {[_x select 2, _x select 4]}, _empty, _vorsatz, primaryWeaponItems player] call axrtest_log;
    [_vorsatz isEqualTo [], format ["%1: no Vorsatz option", _tag], str _vorsatz] call axrtest_check;
    [_empty isEqualTo [], format ["%1: every offered value names a class", _tag], str _empty] call axrtest_check;
};

// ----- ZO4 Black -----
private _rifle = "bwsk_mcc_HK416A8_556_11_BLK_HK";
removeAllWeapons player;
player addWeapon _rifle;
player addPrimaryWeaponItem "bwsk_ZO4x30I_Black";
player selectWeapon _rifle;
sleep 0.5;
format ["bwsk158 zo4 scopes: Black %1, NSV_Black %2", getNumber (configFile >> "CfgWeapons" >> "bwsk_ZO4x30I_Black" >> "scope"),
    getNumber (configFile >> "CfgWeapons" >> "bwsk_ZO4x30I_NSV_Black" >> "scope")] call axrtest_log;
call axrtest_open;
_d = call axrtest_display;
[_d, 22, _optTab] call _fnc_clickTab;
"zo4 Black, optic tab" call _fnc_panel;
"40_zo4_black" call axrtest_shot;
[_d, 24, [24] call _fnc_tabCode] call _fnc_clickTab;
[_d, 22, _optTab] call _fnc_clickTab;
[(primaryWeaponItems player select 2) == "bwsk_ZO4x30I_Black", "zo4 Black stays after the optic tab is filled twice", str primaryWeaponItems player] call axrtest_check;
call axrtest_close;

// ----- ZO4 with the NSV switched on (CBA's key function, outside the Arsenal) -----
removeAllWeapons player;
player addWeapon _rifle;
player addPrimaryWeaponItem "bwsk_ZO4x30I_Black";
player selectWeapon _rifle;
sleep 0.5;
private _sw = [2, "next"] call CBA_accessory_fnc_switchAttachment;
sleep 1.5;
private _nsv = primaryWeaponItems player select 2;
format ["bwsk158 CBA switch: %1, optic now %2", _sw, _nsv] call axrtest_log;
[_nsv != "bwsk_ZO4x30I_Black" && {_nsv != ""}, "CBA switch puts the NSV state on", _nsv] call axrtest_check;
private _ehOpen = ["ace_arsenal_weaponItemChanged", {
    params ["", "_item", "_index"];
    format ["bwsk158 open weaponItemChanged %1 index %2, stack %3", _item, _index, diag_stacktrace apply {[_x select 0, _x select 1]}] call axrtest_log;
}] call CBA_fnc_addEventHandler;
private _ehFill = ["ace_arsenal_rightPanelFilled", {
    params ["_dd", "_l", "_r"];
    private _lb = _dd displayCtrl 14;
    format ["bwsk158 open rightPanelFilled tab %1 (first handler? %2): cursel %3 data %4 size %5, ACE slot %6, stack %7", _r, isNil "axr_ars", lbCurSel _lb, _lb lbData (lbCurSel _lb), lbSize _lb, ace_arsenal_currentItems select {_x isEqualType [] && {"zo4" in toLowerANSI str _x}}, diag_stacktrace apply {[_x select 0, _x select 1]}] call axrtest_log;
}] call CBA_fnc_addEventHandler;
call axrtest_open;
_d = call axrtest_display;
["ace_arsenal_weaponItemChanged", _ehOpen] call CBA_fnc_removeEventHandler;
["ace_arsenal_rightPanelFilled", _ehFill] call CBA_fnc_removeEventHandler;
[(primaryWeaponItems player select 2) == _nsv, "zo4 NSV stays when the Arsenal opens", str primaryWeaponItems player] call axrtest_check;
format ["bwsk158 at open: baseWeapon %1 = %2, ACE current tab %3", _nsv, _nsv call ace_arsenal_fnc_baseWeapon, missionNamespace getVariable ["ace_arsenal_currentRightPanel", -1]] call axrtest_log;
[_d, 22, _optTab] call _fnc_clickTab;
"zo4 NSV, optic tab" call _fnc_panel;
"41_zo4_nsv" call axrtest_shot;
[(primaryWeaponItems player select 2) == _nsv, "zo4 NSV stays after the optic tab is filled", str primaryWeaponItems player] call axrtest_check;
call axrtest_close;
[(primaryWeaponItems player select 2) == _nsv, "zo4 NSV stays after the Arsenal is closed", str primaryWeaponItems player] call axrtest_check;

// ----- magnifier optic (EXPS3 with the magnifier, down) -----
private _mag = "bwsk_mcc_GBRS_EXPS3_Mag_Down_BLK";
private _magRifle = (["bwsk_mcc_HK416A8_556_11_BLK_HK"] + ("getText (_x >> 'baseWeapon') != '' && {getNumber (_x >> 'scope') == 2} && {(configName _x) select [0, 5] == 'bwsk_'} && {getNumber (_x >> 'type') == 1}"
    configClasses (configFile >> "CfgWeapons") apply {configName _x})) select {
    (toLowerANSI _mag) in ((compatibleItems _x) apply {toLowerANSI _x})
};
private _w2 = _magRifle param [0, ""];
format ["bwsk158 magnifier %1 (scope %2) on %3", _mag, getNumber (configFile >> "CfgWeapons" >> _mag >> "scope"), _w2] call axrtest_log;
if (_w2 == "") then {
    [false, "a BWSK rifle takes the magnifier optic", _mag] call axrtest_check;
} else {
    removeAllWeapons player;
    player addWeapon _w2;
    player addPrimaryWeaponItem _mag;
    player selectWeapon _w2;
    sleep 0.5;
    call axrtest_open;
    _d = call axrtest_display;
    [_d, 22, _optTab] call _fnc_clickTab;
    "magnifier, optic tab" call _fnc_panel;
    "42_magnifier" call axrtest_shot;
    [_d, 24, [24] call _fnc_tabCode] call _fnc_clickTab;
    [_d, 22, _optTab] call _fnc_clickTab;
    [(primaryWeaponItems player select 2) == _mag, "magnifier optic stays after the optic tab is filled twice", str primaryWeaponItems player] call axrtest_check;
    call axrtest_close;
    [(primaryWeaponItems player select 2) == _mag, "magnifier optic stays after the Arsenal is closed", str primaryWeaponItems player] call axrtest_check;
};
