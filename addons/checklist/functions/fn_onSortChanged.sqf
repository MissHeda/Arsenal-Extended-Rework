// LBSelChanged (script EH) of IDC_sortLeftTab / IDC_sortRightTab. Fires for user picks and for ACE's
// lbSetCurSel in fillSort. Refill only when the mode differs from the last fill, so fill -> fillSort ->
// here cannot loop; refill one frame later so ACE's sortPanel for this pick finishes first.
params ["_combo", "_index"];
if (_index < 0) exitWith {};

private _side = parseNumber (ctrlIDC _combo == 17);
// The refill below selects ACE's last sort again. ACE's sortPanel stores the pick there, but skips a call while its
// flag ignoreFirstSortPanelCall is set, and the choice jumped back to the checklist (Mia 2026-12-22): stored here as well
missionNamespace setVariable [["ace_arsenal_lastSortLeft", "ace_arsenal_lastSortRight"] select _side, _combo lbText _index];
private _active = [_combo] call axr_cl_fnc_isOwnSort;
if (_active isEqualTo (axr_cl_applied select _side)) exitWith {};

axr_cl_applied set [_side, _active];
if (_active) then {call axr_cl_fnc_applyDirection};
// the direction again right before the refill: until then the core lets ACE sort once more (axr_fnc_sortNow), and ACE stores
// the direction of the parked combo, i.e. that of the sorting before
axr_cl_queue pushBack [{call axr_cl_fnc_applyDirection; call axr_cl_fnc_refreshSide}, [ctrlParent _combo, _side]];
