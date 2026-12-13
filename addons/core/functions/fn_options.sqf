/*
 * axr_fnc_options - the options of a model with the value lists cut down to the values that are
 * present (Arsenal Extended: values[] arrayIntersect the values of the allowed items; skipped for options
 * with changeingame > 0; the result has no duplicates and keeps the order of values[]).
 * Arguments: 0: record <HASHMAP>  1: present <ARRAY> per option: Array id -> true; [] = no restriction
 * Return: <ARRAY> like axr_fnc_modelDef
 */
params ["_rec", ["_present", []]];
private _def = [_rec, "options"] call axr_fnc_modelDef;
if (_present isEqualTo []) exitWith {_def};
private _intern = _rec get "intern";
private _result = [];
{
    if ((_x select 3) > 0) then {
        _result pushBack _x;
    } else {
        private _map = _intern param [_forEachIndex, createHashMap];
        private _seen = createHashMap;
        private _has = _present param [_forEachIndex, []];
        private _values = (_x select 4) select {
            private _id = _map getOrDefault [_x select 0, -1];
            _id >= 0 && {_has param [_id, false]} && {!(_seen set [_x select 0, true])}
        };
        _result pushBack ((_x select [0, 4]) + [_values] + (_x select [5, 4]));
    };
} forEach _def;
_result
