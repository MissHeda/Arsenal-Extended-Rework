/*
 * axr_fnc_catTab - another tab of the catalogue.
 * Arguments: 0: mod key <STRING>, "" = all  1: add it to the tabs shown or take it out <BOOL> (default false: this one alone)
 */
params [["_mod", "", [""]], ["_toggle", false, [false]]];
private _cat = axr_cat;
if (count _cat == 0) exitWith {};
private _now = _cat get "mod";
private _new = _mod;
if (_toggle && {_mod != ""}) then {
    private _keys = ((_cat get "tabs") apply {_x select 0}) - [""];
    _new = if (_now isEqualType "") then {[[_now], +_keys] select (_now == "")} else {+_now};
    if (_mod in _new) then {_new = _new - [_mod]} else {_new pushBack _mod};
    if (_new isEqualTo [] || {count _new == count _keys}) then {_new = ""};
    if (_new isEqualType [] && {count _new == 1}) then {_new = _new select 0};
};
// vehicles: a mod shows all it has, of every kind
if ((_cat get "side") == "veh" && {_new isNotEqualTo ""}) then {
    if ((_cat get "kind") >= 0) then {_now = nil};
    _cat set ["kind", -1];
};
if (!isNil "_now" && {_new isEqualTo _now}) exitWith {};
{_cat set _x} forEach [["mod", _new], ["choice", ["own", "all"] select (_new isEqualTo "")], ["kept", createHashMap]];
["note"] call axr_fnc_catOver;
["show"] call axr_fnc_catTabs;
["top"] call axr_fnc_catList;
