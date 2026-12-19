// Phase vanilla: what plain ACE does with a mounted BWSK ZO4x30I_Black (a CBA switchable pair whose
// ace_arsenal_fnc_baseWeapon names the twin) when the optic tab is filled. Runs with and without the rework.
removeAllWeapons player;
player addWeapon "bwsk_mcc_HK416A8_556_11_BLK_HK";
player addPrimaryWeaponItem "bwsk_ZO4x30I_Black";
sleep 1;
format ["vanilla rework loaded %1, panel %2, items %3, baseWeapon Black %4", !isNil "axr_active" && {axr_active},
    missionNamespace getVariable ["axr_enableRightPanel", "-"], primaryWeaponItems player,
    "bwsk_ZO4x30I_Black" call ace_arsenal_fnc_baseWeapon] call axrtest_log;
[player, player, true] call ace_arsenal_fnc_openBox;
private _t0 = diag_tickTime;
waitUntil {!isNull (findDisplay 1127001) || {diag_tickTime - _t0 > 60}};
sleep 2;
private _d = findDisplay 1127001;
if (isNull _d) exitWith {"FAIL vanilla: arsenal did not open" call axrtest_log};
axrtest_events = [];
private _eh = ["ace_arsenal_weaponItemChanged", {
    params ["", "_item", "_index"];
    axrtest_events pushBack [_item, _index];
}] call CBA_fnc_addEventHandler;
private _fill = {
    params ["_tag"];
    axrtest_events = [];
    isNil {[_d, _d displayCtrl 22] call ace_arsenal_fnc_fillRightPanel};
    private _lb = _d displayCtrl 14;
    format ["vanilla %1: items %2, events %3, sel %4", _tag, primaryWeaponItems player, axrtest_events,
        _lb lbData (lbCurSel _lb)] call axrtest_log;
    sleep 0.5;
    format ["vanilla %1 0.5 s later: items %2, events %3", _tag, primaryWeaponItems player, axrtest_events] call axrtest_log;
};
isNil {[_d, _d displayCtrl 24] call ace_arsenal_fnc_fillRightPanel};
"zo4 fill 1" call _fill;
isNil {[_d, _d displayCtrl 24] call ace_arsenal_fnc_fillRightPanel};
"zo4 fill 2" call _fill;
"zo4 fill 3 (same tab again)" call _fill;

// muzzle tab with nothing on the muzzle, right after the optic tab (stale row index of the optic list)
axrtest_events = [];
isNil {[_d, _d displayCtrl 26] call ace_arsenal_fnc_fillRightPanel};
format ["vanilla muzzle tab, nothing mounted: items %1, events %2", primaryWeaponItems player, axrtest_events] call axrtest_log;
sleep 0.3;

// an ordinary optic without a twin
isNil {[_d, _d displayCtrl 24] call ace_arsenal_fnc_fillRightPanel};
player removePrimaryWeaponItem (primaryWeaponItems player select 2);
private _plain = (compatibleItems "bwsk_mcc_HK416A8_556_11_BLK_HK") select {
    getNumber (configFile >> "CfgWeapons" >> _x >> "ItemInfo" >> "type") == 201
    && {(_x call ace_arsenal_fnc_baseWeapon) == _x}
    && {getNumber (configFile >> "CfgWeapons" >> _x >> "scope") == 2}
};
private _optic = _plain param [0, ""];
player addPrimaryWeaponItem _optic;
ace_arsenal_currentItems set [18, [primaryWeaponItems player select 0, primaryWeaponItems player select 1,
    primaryWeaponItems player select 2, primaryWeaponItems player select 3, "", ""]];
format ["vanilla plain optic %1, items %2", _optic, primaryWeaponItems player] call axrtest_log;
"plain fill" call _fill;
["ace_arsenal_weaponItemChanged", _eh] call CBA_fnc_removeEventHandler;
_d closeDisplay 2;
