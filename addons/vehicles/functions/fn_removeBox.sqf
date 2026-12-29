/*
 * axr_veh_fnc_removeBox - takes the entry "Vehicle Arsenal" off a vehicle; counterpart of ace_arsenal_fnc_removeBox.
 * Arguments: 0: vehicle <OBJECT>  1: for everybody <BOOL> (default true)
 */
params [["_vehicle", objNull, [objNull]], ["_global", true, [true]]];
if (isNull _vehicle) exitWith {};
if (_global && {isMultiplayer}) exitWith {
    private _id = _vehicle getVariable "axr_veh_boxJIP";
    if (!isNil "_id") then {
        [_id] call CBA_fnc_removeGlobalEventJIP;
        _vehicle setVariable ["axr_veh_boxJIP", nil, true];
    };
    ["axr_veh_removeBox", [_vehicle, false]] call CBA_fnc_globalEvent;
};
_vehicle setVariable ["axr_veh_filter", nil];
if !(_vehicle getVariable ["axr_veh_action", false]) exitWith {};
_vehicle setVariable ["axr_veh_action", nil];
[_vehicle, 0, ["ACE_MainActions", "axr_veh_open"]] call ace_interact_menu_fnc_removeActionFromObject;
