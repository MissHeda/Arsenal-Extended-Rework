/*
 * axr_veh_fnc_allowed - may this class be chosen here? The vehicle that was there always may.
 * Arguments: 0: class <STRING>  1: filter <BOOL> true all, or <ARRAY> [entries, blacklist <BOOL>] (class names or parts of them)
 * Return: <BOOL>
 */
params ["_class", ["_filter", true]];
if (_filter isEqualType true) exitWith {true};
_filter params [["_entries", [], [[]]], ["_black", false, [false]]];
_class = toLowerANSI _class;
(_entries findIf {_x isEqualType "" && {_x != ""} && {(toLowerANSI _x) in _class}} >= 0) isNotEqualTo _black
