/*
 * axr_fnc_loSet - puts a loadout into a category, "" takes it out. The list follows when it no longer belongs there.
 * Arguments: 0: loadout name <STRING>  1: category <STRING>
 */
params ["_name", "_cat"];
private _lo = axr_lo;
private _of = _lo get "of";
if (((_of getOrDefault [toLower _name, ["", ""]]) select 1) isEqualTo _cat) exitWith {};
if (_cat == "") then {_of deleteAt toLower _name} else {_of set [toLower _name, [_name, _cat]]};
_lo set ["dirty", true];
[] call axr_fnc_loCats;
if !((_lo get "view") in ["*", _cat]) then {[] call axr_fnc_loFill};
