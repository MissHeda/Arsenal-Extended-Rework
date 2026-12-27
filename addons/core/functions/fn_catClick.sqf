/*
 * axr_fnc_catClick - a click on a tile marks it, a second one right after it takes the item (axr_fnc_catSelect).
 * A double click comes while the button is still down and the item can close the window: axr_fnc_catTick takes it once the button is
 * up, else the Arsenal's list below would get the rest of the click.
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
    if (_double) then {_cat set ["takeAt", _now]} else {[1] call axr_fnc_catSelect};
};
_cat set ["click", [_index, _now]];
[_index] call axr_fnc_catMark;
