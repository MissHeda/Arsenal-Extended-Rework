/*
 * axr_fnc_sortFix - sorting that has to wait for the next frame: the contents of a uniform, vest or backpack after a fill
 * (ACE writes the amounts after its event), and any list after the player picked another sorting. The other lists are
 * sorted while they are filled (axr_fnc_sortRows). Called every frame by axr_fnc_tick.
 */
axr_sortFilling = false;
ace_arsenal_ignoreFirstSortPanelCall = false;   // ACE leaves it set after a fill and would skip the player's next pick
if !(true in axr_sortDirty) exitWith {};
{
    if !(axr_sortDirty select _forEachIndex) then {continue};
    axr_sortDirty set [_forEachIndex, false];
    [_x] call axr_fnc_sortNow;
} forEach [0, 1];
