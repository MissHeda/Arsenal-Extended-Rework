/*
 * axr_fnc_catOver - "Search overrides filter" (Mia 2026-12-27) in the catalogue: every change of the search text shows all matches,
 * whatever mods are picked or ticked and also without "Only with options". A tab clicked afterwards narrows them down until
 * the text changes again. With the text gone the filters are back ("before").
 * Arguments: 0: what <STRING> "text" (the text has changed) | "back" (as before the search) | "note" (the player picked a tab or
 *               "Only with options" during the search: that is what comes back)
 */
params [["_what", "text", [""]]];
private _cat = axr_cat;
if (count _cat == 0) exitWith {};
private _names = ["choice", "mod", "kept", "onlyOptions", "kind"];
if (_what == "note") exitWith {
    if ("before" in _cat) then {_cat set ["before", _names apply {_cat get _x}]};
};
private _new = [];
if (_what == "text" && {axr_searchAll} && {trim (_cat get "text") != ""}) then {
    if !("before" in _cat) then {_cat set ["before", _names apply {_cat get _x}]};
    _new = ["all", "", createHashMap, false, -1];
} else {
    _new = _cat getOrDefault ["before", []];
    _cat deleteAt "before";
};
if (_new isEqualTo []) exitWith {};
{_cat set [_x, _new select _forEachIndex]} forEach _names;
private _on = _cat get "onlyOptions";
(_cat get "onlyLine") ctrlShow _on;
(_cat get "onlyPlate") ctrlSetBackgroundColor ([[0.15, 0.15, 0.15, 1], [0.3, 0.3, 0.3, 1]] select _on);
["show"] call axr_fnc_catTabs;
