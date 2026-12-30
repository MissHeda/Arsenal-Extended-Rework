/*
 * axr_veh_fnc_cargo - config of something that lies in a vehicle.
 * Arguments: 0: class <STRING>
 * Return: <CONFIG> (configNull: does not exist, its mod is not loaded)
 */
params [["_class", "", [""]]];
if (_class == "") exitWith {configNull};
private _root = ["CfgWeapons", "CfgMagazines", "CfgVehicles", "CfgGlasses"] findIf {isClass (configFile >> _x >> _class)};
if (_root < 0) then {configNull} else {configFile >> (["CfgWeapons", "CfgMagazines", "CfgVehicles", "CfgGlasses"] select _root) >> _class}
