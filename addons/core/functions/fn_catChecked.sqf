/*
 * axr_fnc_catChecked - which mods the catalogue shows when it opens or changes its category (Mia 2026-12-26): what the player
 * picked in this window; else exactly what the Arsenal's list shows, the mods ticked in the checklist while it is this side's
 * sorting. Worn items and favourites stay as they do there ("kept").
 * Arguments: 0: "choice" of the window before <STRING> "list" (as the Arsenal) | "all" | "own"  1: its "mod" <STRING> | <ARRAY>
 */
params [["_choice", "list", [""]], ["_mod", "", ["", []]]];
private _cat = axr_cat;
if (count _cat == 0) exitWith {};
private _keys = ([_cat get "entries"] call axr_fnc_catMods) apply {_x select 0};
private _set = "";
private _kept = createHashMap;
if (_choice == "own") then {
    private _hits = (if (_mod isEqualType "") then {[_mod]} else {_mod}) select {_x in _keys};
    if (_hits isEqualTo []) exitWith {_choice = "list"};   // nothing of them in this category
    if (count _hits < count _keys || {_mod isEqualType ""}) then {_set = [_hits, _hits select 0] select (count _hits == 1)};
};
if (_choice == "list" && {!isNil "axr_cl_unchecked"} && {!isNil "axr_cl_fnc_kept"}) then {
    private _side = parseNumber ((_cat get "side") == "right");
    if !([_side] call axr_cl_fnc_isActive) exitWith {};
    private _unchecked = axr_cl_unchecked select _side;
    private _ticked = _keys select {!(_x in _unchecked)};
    if (count _ticked == count _keys) exitWith {};
    _set = _ticked;
    _kept = [_side] call axr_cl_fnc_kept;
    _kept set ["", true];   // never empty: "Empty" and what belongs to no mod count as kept
};
{_cat set _x} forEach [["choice", _choice], ["mod", _set], ["kept", _kept]];
