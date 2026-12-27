/*
 * axr_fnc_garagePlace - puts a vehicle to its place, in the direction of its kind (axr_fnc_garageSpot), and makes the square on the ground fit
 * it: its wheels, skids or tracks stand in the middle of the square, nothing reaches over the edge (Mia 2026-12-27).
 * Arguments: 0: vehicle <OBJECT>
 */
params [["_car", objNull, [objNull]]];
if (isNull _car) exitWith {};
private _dir = [typeOf _car] call axr_fnc_garageSpot;
private _middle = {
    params ["_low", "_high"];
    [((_low select 0) + (_high select 0)) / 2, ((_low select 1) + (_high select 1)) / 2]
};
(boundingBoxReal _car) params ["_low", "_high"];
private _feet = boundingBoxReal [_car, "LandContact"];
private _at = [[_low, _high], _feet] select ((_feet select 0) distance2D (_feet select 1) > 0.5) call _middle;
_at params ["_x0", "_y0"];
_car setDir _dir;
_car setPos (axr_garagePos vectorAdd [-(_x0 * cos _dir + _y0 * sin _dir), _x0 * sin _dir - _y0 * cos _dir, 0]);
_car setVelocity [0, 0, 0];
private _half = 1 + selectMax [(_high select 0) - _x0, _x0 - (_low select 0), (_high select 1) - _y0, _y0 - (_low select 1)];
axr_garagePad setObjectScale (2 * (_half max 3) / axr_garagePadSize);
