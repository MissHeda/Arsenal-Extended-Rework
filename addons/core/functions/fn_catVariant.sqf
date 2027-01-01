/*
 * axr_fnc_catVariant - an option was picked in the catalogue (axr_fnc_uiPick): the marked tile becomes that variant, as the
 * row does in the Arsenal's list. Nothing is put on before "Select",
 * unless one click does that (setting axr_catOneClick).
 * Arguments: 0: class <STRING>
 */
params [["_cls", "", [""]]];
private _cat = axr_cat;
if (count _cat == 0 || {_cls == ""}) exitWith {};
private _mark = _cat get "mark";
if (_mark < 0) exitWith {};
// contents: a variant that is in there already has a tile of its own, unless search or tab hide it
private _entries = _cat get "entries";
private _at = _entries findIf {(_x select 0) == _cls};
if (_at >= 0 && {_at != _mark} && {_at in (_cat get "shown")}) exitWith {[_at, true] call axr_fnc_catMark};
private _entry = +(_entries select _mark);
if ((_entry select 0) == _cls) then {(_cat get "own") deleteAt _mark} else {
    private _cfg = configFile >> (_entry select 7) >> _cls;
    _entry set [0, _cls];
    _entry set [1, getText (_cfg >> "displayName")];
    _entry set [2, if ((_cat get "side") == "veh") then {[_cls] call axr_veh_fnc_photo} else {getText (_cfg >> "picture")}];
    _entry set [9, if (_at < 0) then {0} else {(_entries select _at) select 9}];   // the amount belongs to the class
    (_cat get "own") set [_mark, _entry];
};
_cat set ["cls", _cls];
if (axr_catOneClick && {!(_cat get "cargo")}) exitWith {[1] call axr_fnc_catSelect};
[true] call axr_fnc_catDraw;
[] call axr_fnc_catDetail;
