/*
 * axr_fnc_validWeapon - Arsenal Extended's rule for "this CfgWeapons class is a weapon of its own and not a
 * preset with attachments" (aceax_gearinfo_fnc_isValidCfgWeapon, same result).
 * Arguments: 0: class <CONFIG>      Return: <BOOL>
 */
params [["_config", configNull, [configNull]]];
if (!isClass (_config >> "WeaponSlotsInfo") || {count (_config >> "LinkedItems") == 0}) exitWith {true};
if (isText (_config >> "baseWeapon")) exitWith {getText (_config >> "baseWeapon") == configName _config};
private _result = true;
while {isClass _config} do {
    _config = inheritsFrom _config;
    if (getNumber (_config >> "scope") != 2) exitWith {};
    if (isNumber (_config >> "scopeArsenal") && {getNumber (_config >> "scopeArsenal") != 2}) exitWith {};
    if (count (_config >> "LinkedItems") == 0) exitWith {_result = false};
};
_result
