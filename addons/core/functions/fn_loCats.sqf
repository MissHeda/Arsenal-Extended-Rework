/*
 * axr_fnc_loCats - writes the category column and the "category" field again: all, without a category, the player's
 * own ones in alphabetical order, each with its number of loadouts.
 */
private _lo = axr_lo;
private _catList = _lo getOrDefault ["catList", controlNull];
if (isNull _catList) exitWith {};
private _of = _lo get "of";
private _cats = _lo get "cats";
_cats sort true;
private _names = call axr_fnc_loNames;
private _number = createHashMap;
{
    private _cat = (_of getOrDefault [toLower _x, ["", ""]]) select 1;
    _number set [_cat, (_number getOrDefault [_cat, 0]) + 1];
} forEach _names;
private _rows = [["*", localize "STR_axr_lo_all", count _names], ["", localize "STR_axr_lo_none", _number getOrDefault ["", 0]]];
{_rows pushBack [_x, _x, _number getOrDefault [_x, 0]]} forEach _cats;
private _view = _lo get "view";
if (_rows findIf {(_x select 0) isEqualTo _view} < 0) then {
    _view = "*";
    _lo set ["view", _view];
};
_lo set ["quiet", true];
lbClear _catList;
{
    _x params ["_data", "_text", "_n"];
    private _i = _catList lbAdd _text;
    _catList lbSetData [_i, _data];
    _catList lbSetTextRight [_i, str _n];
    _catList lbSetColorRight [_i, [0.6, 0.6, 0.6, 1]];
    _catList lbSetSelectColorRight [_i, [1, 1, 1, 1]];
    if (_forEachIndex == 1) then {_catList lbSetColor [_i, [0.75, 0.75, 0.75, 1]]};
    if (_data isEqualTo _view) then {_catList lbSetCurSel _i};
} forEach _rows;
private _own = !(_view in ["*", ""]);
{_x ctrlEnable _own} forEach ((_lo get "buttons") select [1, 2]);
_lo set ["quiet", false];
[] call axr_fnc_loCombo;
