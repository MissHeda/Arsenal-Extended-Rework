/*
 * axr_fnc_sortTab - "own sorting per category": every tab of the Arsenal has a sorting and direction of its own. ACE knows one
 * per side (ace_arsenal_lastSort*): another tab puts them away for the old one and takes those of the new one.
 * Runs first in ace_arsenal_leftPanelFilled / rightPanelFilled: sorting, checklist filter and ACE's sort fields read them after
 * that. The same tab filled again changes nothing, or the sorting just picked would be lost.
 * The open tabs are noted with the setting off as well, so that it can be switched on at any time.
 * axr_sortTabs: tab -> [sort class, direction]; kept and stored by axr_cl_fnc_onDisplayClosed. A tab without an entry
 * starts as ACE does: alphabetically.
 * Arguments: 0: side <NUMBER> 0 left, 1 right  1: tab on the left <NUMBER>  2: tab on the right <NUMBER>
 *            without 1 and 2: only puts away the sorting of the open tab (the Arsenal closes)
 */
params [["_side", 0], ["_left", -1], ["_right", -1]];
private _on = axr_active && {missionNamespace getVariable ["axr_cl_on", false]} && {axr_keepSort} && {axr_sortPerTab};
private _varSort = ["ace_arsenal_lastSortLeft", "ace_arsenal_lastSortRight"] select _side;
private _varDir = ["ace_arsenal_lastSortDirectionLeft", "ace_arsenal_lastSortDirectionRight"] select _side;
private _old = axr_sortKeys select _side;
private _new = "";
if (_left >= 0) then {
    _new = if (_side == 0) then {str _left} else {
        // all magazines of a weapon share their sorts. The contents of uniform, vest and backpack have sorts of their own (amount)
        private _tab = [_right, 30] select (_right in [3002, 3004, 30, 32]);
        (["w", "c"] select (_left in [2010, 2012, 2014])) + str _tab
    };
};
if (_new == _old) exitWith {};
if (_on && {_old != ""}) then {
    axr_sortTabs set [_old, [[_side, missionNamespace getVariable [_varSort, ""], true] call axr_fnc_sortClass, missionNamespace getVariable [_varDir, 1]]];
};
if (_new == "") exitWith {};
axr_sortKeys set [_side, _new];
if (!_on) exitWith {};
(axr_sortTabs getOrDefault [_new, ["", 1]]) params ["_class", "_dir"];
missionNamespace setVariable [_varSort, [_side, _class] call axr_fnc_sortClass];
missionNamespace setVariable [_varDir, _dir];
call axr_cl_fnc_applyDirection;   // the checklist has its direction from its own row
