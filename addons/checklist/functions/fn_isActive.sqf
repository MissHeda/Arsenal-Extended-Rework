// Is "Sort by checklist" the current sort of a panel side (0 left, 1 right)?
// ACE keeps the last sort per side by display name (fnc_sortPanel).
params [["_side", 0]];
private _last = missionNamespace getVariable [["ace_arsenal_lastSortLeft", "ace_arsenal_lastSortRight"] select (_side == 1), ""];
// switched off in the settings window while this sort is the current one: ACE drops it with the next fill
_last isEqualType "" && {_last == axr_cl_sortName} && {missionNamespace getVariable ["axr_enableChecklist", true]}
