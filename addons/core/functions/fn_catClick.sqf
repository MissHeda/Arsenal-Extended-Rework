/*
 * axr_fnc_catClick - a click on a tile marks it, a second one right after it takes the item; the window stays open.
 * With the setting axr_catOneClick the first click takes it already (Mia 2026-12-27), not among the contents of a container.
 * The engine can report the second press as a click, as a double click or as both: it counts once.
 * Arguments: 0: button over the tile <CONTROL>  1: the engine called it a double click <BOOL> (default false)
 */
params [["_hit", controlNull, [controlNull]], ["_double", false, [false]]];
private _cat = axr_cat;
if (count _cat == 0 || {isNull _hit}) exitWith {};
private _index = ((_cat get "tiles") select (_hit getVariable ["axr_tile", 0])) select 6;
if (_index < 0) exitWith {};
private _now = diag_tickTime;
(_cat get "taken") params ["_done", "_doneAt"];
if (_done == _index && {_now - _doneAt < 0.3}) exitWith {};
(_cat get "click") params ["_last", "_at"];
if (_last == _index && {_double || {_now - _at < 0.4}}) exitWith {
    _cat set ["taken", [_index, _now]];
    _cat set ["click", [-1, -1]];
    [1] call axr_fnc_catSelect;
};
_cat set ["click", [_index, _now]];
[_index] call axr_fnc_catMark;
if (axr_catOneClick && {!(_cat get "cargo")}) then {
    _cat set ["taken", [_index, _now]];
    _cat set ["click", [-1, -1]];
    [1] call axr_fnc_catSelect;
};
