/*
 * axr_fnc_catVariant - an option was picked in the catalogue (axr_fnc_uiPick): the marked tile becomes that variant, as the
 * row does in the Arsenal's list. Nothing is put on before "Select".
 * Arguments: 0: class <STRING>
 */
params [["_cls", "", [""]]];
private _cat = axr_cat;
if (count _cat == 0 || {_cls == ""}) exitWith {};
private _mark = _cat get "mark";
if (_mark < 0) exitWith {};
// contents: a variant that is in there already has a tile of its own
private _entries = _cat get "entries";
private _at = _entries findIf {(_x select 0) == _cls};
if (_at >= 0 && {_at != _mark}) exitWith {[_at, true] call axr_fnc_catMark};
private _entry = +(_entries select _mark);
if ((_entry select 0) == _cls) then {(_cat get "own") deleteAt _mark} else {
    private _cfg = configFile >> (_entry select 7) >> _cls;
    _entry set [0, _cls];
    _entry set [1, getText (_cfg >> "displayName")];
    _entry set [2, getText (_cfg >> "picture")];
    _entry set [9, 0];   // the amount belongs to the class of the entry, a variant with an amount has an entry of its own
    (_cat get "own") set [_mark, _entry];
};
_cat set ["cls", _cls];
[true] call axr_fnc_catDraw;
[] call axr_fnc_catDetail;
