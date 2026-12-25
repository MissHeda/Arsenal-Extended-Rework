/*
 * axr_fnc_sortFix - every list is sorted after it was filled and after another sorting was chosen.
 * ACE sorts from the config event onLBSelChanged of its two sort fields. That did not happen in the Arsenal: the events of
 * handlers added by script came, ACE's flag "skip the first call" stayed set after every fill and the rows stood in the
 * order of the config (measured 2026-12-25, Mia: "werden gar nicht sortiert"). So the sorting is done here, once, in the
 * next frame; sorting a sorted list changes nothing.
 * axr_sortDirty [left, right] is set by axr_fnc_leftFilled, axr_fnc_rightFilled and the handlers in axr_fnc_arsenalOpened.
 * Called every frame by axr_fnc_tick.
 */
if !(true in axr_sortDirty) exitWith {};
private _display = axr_ars getOrDefault ["display", displayNull];
private _dirty = axr_sortDirty;
axr_sortDirty = [false, false];   // first: sorting the left list selects its row again, and that fills the right list again
{
    if !(_dirty select _forEachIndex) then {continue};
    private _panel = missionNamespace getVariable [["ace_arsenal_currentLeftPanel", "ace_arsenal_currentRightPanel"] select _forEachIndex, -1];
    if !(_panel isEqualType 0 && {_panel > 0}) then {continue};
    private _combo = _display displayCtrl _x;
    if (lbSize _combo == 0) then {continue};
    ace_arsenal_ignoreFirstSortPanelCall = false;
    [_combo] call ace_arsenal_fnc_sortPanel;
    axr_ars set ["decorate", true];
} forEach [16, 17];
