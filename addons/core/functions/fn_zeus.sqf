/*
 * axr_fnc_zeus - the player is Zeus in ACE's test mission (setting axr_zeus, on by default, Mia 2026-12-27). As ACE makes one
 * (ace_zeus_createZeus), without its message; all addons, no costs. What belongs to the mission: axr_fnc_zeusGuard.
 * A module that is made before the mission runs, or whose simulation is off, never starts: the mission turns everything off when its
 * Arsenal opens, so Zeus comes after that.
 * Arguments: 0: the Arsenal has opened, make it now <BOOL> (default false)
 * Called when the CBA settings are there (axr_fnc_postInit) and when the setting changes.
 */
params [["_now", false, [false]]];
private _logic = missionNamespace getVariable ["axr_zeusLogic", objNull];
if (!axr_zeus) exitWith {
    if (isNull _logic) exitWith {};
    (findDisplay 312) closeDisplay 2;
    deleteVehicle _logic;
};
if (!isNull _logic || {!isNull getAssignedCuratorLogic player}) exitWith {};
if !(isClass (configFile >> "CfgVehicles" >> "ModuleCurator_F")) exitWith {};
if (!_now) exitWith {
    [{time > 0 && {!isNil "ace_arsenal_camera"}}, {[true] call axr_fnc_zeus}, [], 10, {[true] call axr_fnc_zeus}] call CBA_fnc_waitUntilAndExecute;
};
private _addons = ("true" configClasses (configFile >> "CfgPatches")) apply {configName _x};
activateAddons _addons;   // the module does so only in the first moment of a mission
private _group = createGroup sideLogic;
_logic = _group createUnit ["ModuleCurator_F", [0, 0, 0], [], 0, "NONE"];
_logic setVariable ["owner", "#adminLogged", true];
_logic setVariable ["Addons", 3, true];
_logic setVariable ["BIS_fnc_initModules_disableAutoActivation", false];
_logic setCuratorCoef ["Place", 0];
_logic setCuratorCoef ["Delete", 0];
_logic setVariable ["bis_fnc_initModules_activate", true];
_group deleteGroupWhenEmpty true;
axr_zeusLogic = _logic;
