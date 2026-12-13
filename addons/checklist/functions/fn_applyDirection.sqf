// Checklist mode parks ACE's ascending / descending combo, so the checklist row "Sort ascending" of each side sets
// that side's direction: ACE's last direction of the side in checklist mode (fnc_fillSort selects it in the parked
// combo when the panel is filled, fnc_sortPanel sorts with it). ACE: 0 ascending, 1 descending (its default).
private _dirs = [0, 1] apply {[1, 0] select ((missionNamespace getVariable ["axr_cl_ascending", [false, false]]) param [_x, false])};
if ([0] call axr_cl_fnc_isActive) then {ace_arsenal_lastSortDirectionLeft = _dirs select 0};
if ([1] call axr_cl_fnc_isActive) then {ace_arsenal_lastSortDirectionRight = _dirs select 1};
