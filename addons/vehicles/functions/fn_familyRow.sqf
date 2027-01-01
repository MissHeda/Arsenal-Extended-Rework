/*
 * axr_veh_fnc_familyRow - several versions of a vehicle in one row or tile: which one stands for them and what it is called.
 * Arguments: 0: classes <ARRAY>, at least one  1: class in the picture <STRING>
 * Return: [class, title, whether it is the one in the picture <BOOL>]
 */
params ["_classes", "_class"];
private _i = _classes findIf {_x == _class};
// the one in the picture says which version it is
if (_i >= 0) exitWith {[_classes select _i, ([_classes select _i] call axr_veh_fnc_info) get "name", true]};
// else the plain one: that with the shortest name
private _shown = "";
private _least = 1e9;
{
    private _long = count (([_x] call axr_veh_fnc_info) get "name");
    if (_long < _least) then {_least = _long; _shown = _x};
} forEach _classes;
private _name = ([_shown] call axr_veh_fnc_info) get "name";
private _title = "";
// several versions: what their names have in common
if (count _classes > 1) then {
    private _names = _classes apply {([_x] call axr_veh_fnc_info) get "name"};
    _title = [_names] call axr_fnc_familyName;
    // KamAZ and Zamak are one truck: then of those that start as the shown one
    if (_title == "") then {
        private _first = (_name splitString " ") param [0, ""];
        _title = [_names select {((_x splitString " ") param [0, ""]) == _first}] call axr_fnc_familyName;
    };
};
[_shown, [_title, _name] select (_title == ""), false]
