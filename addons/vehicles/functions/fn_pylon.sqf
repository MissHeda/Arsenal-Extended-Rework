/*
 * axr_veh_fnc_pylon - one pylon of a vehicle that is local here. As ACE's pylon menu: the weapon of the old magazine goes if no other pylon needs it.
 * Arguments: 0: vehicle <OBJECT>  1: number, from 1 <NUMBER>  2: magazine <STRING> ("" none)  3: turret <ARRAY> ([] pilot)  4: rounds <NUMBER> (-1 full)
 */
params ["_vehicle", "_number", "_magazine", ["_turret", []], ["_rounds", -1]];
private _old = (getAllPylonsInfo _vehicle) param [_number - 1, []];
if (_old isEqualTo []) exitWith {};
if (_turret isEqualTo [-1]) then {_turret = []};
private _oldTurret = [_old select 2, []] select ((_old select 2) isEqualTo [-1]);
private _weapon = getText (configFile >> "CfgMagazines" >> (_old select 3) >> "pylonWeapon");
if ((_old select 3) == _magazine && {_oldTurret isNotEqualTo _turret}) then {_vehicle setPylonLoadout [_number, "", true, _oldTurret]};
_vehicle setPylonLoadout [_number, _magazine, true, _turret];
if (_magazine != "") then {
    private _full = getNumber (configFile >> "CfgMagazines" >> _magazine >> "count");
    _vehicle setAmmoOnPylon [_number, [_rounds min _full, _full] select (_rounds < 0)];
};
if (_weapon == "") exitWith {};
private _pylons = getAllPylonsInfo _vehicle;
{
    private _path = _x;
    if (_pylons findIf {
        private _own = [_x select 2, [-1]] select ((_x select 2) isEqualTo []);
        _own isEqualTo _path && {getText (configFile >> "CfgMagazines" >> (_x select 3) >> "pylonWeapon") == _weapon}
    } < 0) then {_vehicle removeWeaponTurret [_weapon, _path]};
} forEach ([[-1]] + allTurrets _vehicle);
