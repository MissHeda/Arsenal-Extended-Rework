/*
 * axr_veh_fnc_seat - mission start: a unit that got its seat in the Vehicle Arsenal of the editor takes it (axr_veh_fnc_seat3DEN).
 * The game runs attributes only on the server.
 * Arguments: 0: unit <OBJECT>  1: value of the attribute <STRING>
 */
params ["_unit", "_value"];
if (!isServer) exitWith {};
[{
    params ["_unit", "_value"];
    if (!alive _unit || {!isNull objectParent _unit}) exitWith {};
    (parseSimpleArray _value) params [["_id", "", [""]], ["_seat", [], [[]]]];
    if !(_seat isEqualTypeArray ["", "", 0, []]) exitWith {};
    // copies of a vehicle have the same ID: the nearest one with this seat free
    private _all = vehicles select {(_x getVariable ["axr_veh_seatID", ""]) == _id && {[_x, _seat] call axr_veh_seatFree}};
    if (_all isEqualTo []) exitWith {};
    _all = _all apply {[_x distance _unit, _x]};
    _all sort true;
    ["axr_veh_seat", [_unit, _all select 0 select 1, _seat], _unit] call CBA_fnc_targetEvent;
}, _this] call CBA_fnc_execNextFrame;
