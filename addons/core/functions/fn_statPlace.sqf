/*
 * axr_fnc_statPlace - "Space needed" is the last line of the first stats page (Mia 2026-12-25). ACE shows five lines per
 * page and only those that fit the item; magazines have more than five, so a fixed place would be on page 2 for some.
 * ACE event ace_arsenal_displayStats, after ACE's own handler: moves the line behind the fourth one shown for this item
 * and lets ACE draw the page again when that changed something.
 * Arguments: as ACE passes them - 0: display  1: list <CONTROL>  2: row <NUMBER>  3: item config <CONFIG>
 */
params ["", ["_list", controlNull], "", ["_cfg", configNull]];
if (!axr_active || {ctrlIDC _list != 15} || {isNull _cfg}) exitWith {};
private _tab = [[22], [24], [26], [28], [3002, 3004, 30, 32], [34], [36]] findIf {(missionNamespace getVariable ["ace_arsenal_currentRightPanel", -1]) in _x};
private _stats = (missionNamespace getVariable ["ace_arsenal_statsListRightPanel", []]) param [[_tab, 7] select (_tab < 0), []];
private _at = _stats findIf {((_x param [5, ""]) select [0, 9]) == "axr_space"};
if (_at < 0) exitWith {};
private _others = +_stats;
private _own = _others deleteAt _at;
private _shown = 0;
private _place = count _others;
{
    if ([_x select 1, _cfg] call ((_x select 4) param [2, {true}])) then {_shown = _shown + 1};
    if (_shown == 4) exitWith {_place = _forEachIndex + 1};
} forEach _others;
if (_place == _at) exitWith {};
_stats deleteAt _at;
_stats insert [_place, [_own]];
_this call ace_arsenal_fnc_handleStats;
