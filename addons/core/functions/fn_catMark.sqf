/*
 * axr_fnc_catMark - marks a tile and shows its item with its options on the right. Nothing is put on.
 * Arguments: 0: index of the entry <NUMBER>, -1 = none  1: bring the tile into view <BOOL> (default false)
 */
params [["_index", -1, [0]], ["_reveal", false, [false]]];
private _cat = axr_cat;
if (count _cat == 0) exitWith {};
private _entries = _cat get "entries";
if (_index < 0 || {_index >= count _entries}) then {_index = -1};
_cat set ["mark", _index];
_cat set ["cls", if (_index < 0) then {""} else {((_cat get "own") getOrDefault [_index, _entries select _index]) select 0}];
if (_reveal) then {
    private _k = (_cat get "shown") find _index;
    if (_k < 0) exitWith {};
    private _y = floor (_k / (_cat get "cols")) * (_cat get "rowH");
    private _to = (_cat get "target") min _y;
    [_to max (_y + (_cat get "tileH") - (_cat get "viewH"))] call axr_fnc_catScroll;
};
[] call axr_fnc_catDraw;
[] call axr_fnc_catDetail;
