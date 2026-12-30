/*
 * axr_veh_fnc_crew - puts a unit into a seat.
 * Arguments: 0: unit <OBJECT>  1: vehicle <OBJECT>  2: seat [class, role, index, turret]
 */
params ["_unit", "_vehicle", "_seat"];
_seat params ["", "_role", "_index", "_path"];
switch (true) do {
    case (_role == "driver"): {_unit moveInDriver _vehicle};
    case (_path isNotEqualTo []): {_unit moveInTurret [_vehicle, _path]};
    default {_unit moveInCargo [_vehicle, _index]};
};
