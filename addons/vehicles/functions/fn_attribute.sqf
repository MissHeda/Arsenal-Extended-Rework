/*
 * axr_veh_fnc_attribute - editor attribute "Vehicle Arsenal": the game runs attributes only on the server, which tells everybody. The other two attributes of the vehicle may come after this one.
 * Arguments: 0: vehicle <OBJECT>
 */
params [["_vehicle", objNull, [objNull]]];
if (isNull _vehicle || {!isServer}) exitWith {};
[{
    params ["_vehicle"];
    if (isNull _vehicle) exitWith {};
    private _entries = ((_vehicle getVariable ["axr_veh_attrList", ""]) splitString ",; ") select {_x != ""};
    private _filter = if (_entries isEqualTo []) then {true} else {[_entries, _vehicle getVariable ["axr_veh_attrBlack", false]]};
    [_vehicle, _filter] call axr_veh_fnc_initBox;
}, [_vehicle]] call CBA_fnc_execNextFrame;
