// Draw3D while the arsenal is open: run deferred jobs, then sync the fields with the sort combos.
private _display = uiNamespace getVariable ["axr_cl_display", displayNull];
if (isNull _display) exitWith {
    if (!isNil "axr_cl_drawEH") then {removeMissionEventHandler ["Draw3D", axr_cl_drawEH]};
    axr_cl_drawEH = nil;
    axr_cl_queue = [];
};

// Release the checklist drag lock when the LMB is up, after 0.4 s at the latest (fallback in case
// inputMouse does not report the button inside dialogs)
private _lock = missionNamespace getVariable ["axr_cl_dragLock", -1];
if (_lock >= 0 && {inputMouse 0 == 0 || {diag_tickTime - _lock > 0.4}}) then {axr_cl_dragLock = -1};

if (axr_cl_queue isNotEqualTo []) then {
    private _jobs = axr_cl_queue;
    axr_cl_queue = [];
    {(_x select 1) call (_x select 0)} forEach _jobs;
};

[_display] call axr_cl_fnc_syncUI;
