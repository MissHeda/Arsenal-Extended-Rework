/*
 * axr_fnc_garageTry - TRY: the player into the vehicle at its place, as driver or pilot, else at the gun. Nobody can sit in a drone:
 * axr_fnc_drone.
 */
private _car = missionNamespace getVariable ["BIS_fnc_garage_center", objNull];
if !(_car isKindOf "AllVehicles") exitWith {};
if (getNumber (configOf _car >> "isUAV") > 0) exitWith {[_car] call axr_fnc_drone};
private _seats = [_car] call axr_veh_fnc_seats;
private _i = _seats findIf {(_x select 0) != "cargo"};
if (_i < 0) then {_i = 0};
private _seat = _seats param [_i, []];
if (_seat isEqualTo []) exitWith {};
if (!isNull (_seat select 4)) then {_car deleteVehicleCrew (_seat select 4)};
[{
    params ["_car", "_seat"];
    [player, _car, ["", _seat select 0, _seat select 1, _seat select 2]] call axr_veh_fnc_crew;
    if (isNull objectParent player) then {player moveInAny _car};
}, [_car, _seat]] call CBA_fnc_execNextFrame;
