/*
 * axr_fnc_sortFix - every list is sorted after it was filled.
 * ACE sorts from the "selection changed" event of its two sort fields, which it selects again after every fill, and it
 * skips the first of the two calls. The game raises that event only when the selected line is another one than before:
 * after the first fill nothing changed, so nothing was sorted (measured 2026-12-25, Mia: "werden gar nicht sortiert").
 * axr_sortSeen counts the events of a side since its last fill (axr_fnc_leftFilled, axr_fnc_rightFilled set it to 0,
 * axr_fnc_arsenalOpened adds the handlers); fewer than two: ACE did not sort. Called every frame by axr_fnc_tick.
 */
if (axr_sortSeen findIf {_x < 2} < 0) exitWith {};
private _display = axr_ars getOrDefault ["display", displayNull];
private _seen = axr_sortSeen;
axr_sortSeen = [2, 2];   // first: sorting the left list selects its row again, and that fills the right list again
{
    if (_seen select _forEachIndex >= 2) then {continue};
    private _panel = missionNamespace getVariable [["ace_arsenal_currentLeftPanel", "ace_arsenal_currentRightPanel"] select _forEachIndex, -1];
    if !(_panel isEqualType 0 && {_panel > 0}) then {continue};
    private _combo = _display displayCtrl _x;
    if (lbSize _combo == 0) then {continue};
    ace_arsenal_ignoreFirstSortPanelCall = false;
    [_combo] call ace_arsenal_fnc_sortPanel;
    axr_ars set ["decorate", true];
} forEach [16, 17];
