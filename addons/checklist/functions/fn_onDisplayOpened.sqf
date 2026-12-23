// ace_arsenal_displayOpened (fnc_onArsenalOpen, before the first fillLeftPanel).
params ["_display"];

call axr_cl_fnc_placeSort;

// Setting "remember the last sorting" on: restore the mode per side (ACE resets its last sort every mission and never
// saves it). Off (default): both sides start as in a new mission, alphabetically; ACE's last sort survives a closed
// Arsenal in the same mission. The ticked mods are loaded either way.
(call axr_cl_fnc_loadProfile) params ["_left", "_right"];
if (missionNamespace getVariable ["axr_rememberSort", false]) then {
    if (_left) then {ace_arsenal_lastSortLeft = axr_cl_sortName};
    if (_right) then {ace_arsenal_lastSortRight = axr_cl_sortName};
} else {
    ace_arsenal_lastSortLeft = "";
    ace_arsenal_lastSortRight = "";
    ace_arsenal_lastSortDirectionLeft = 1;
    ace_arsenal_lastSortDirectionRight = 1;
};
call axr_cl_fnc_applyDirection;

// Added here, not in preInit: CBA calls handlers in registration order, so ours run after
// ACE Arsenal Extended's leftPanelFilled handler, which rewrites the equipped variant's row
if (!axr_cl_panelEHAdded) then {
    axr_cl_panelEHAdded = true;
    ["ace_arsenal_leftPanelFilled", {[_this select 0, 0] call axr_cl_fnc_filterPanel}] call CBA_fnc_addEventHandler;
    ["ace_arsenal_rightPanelFilled", {[_this select 0, 1] call axr_cl_fnc_filterPanel}] call CBA_fnc_addEventHandler;
};

axr_cl_applied = [false, false];
axr_cl_listSide = -1;
axr_cl_queue = [];
axr_cl_refreshPending = false;
axr_cl_refreshSides = [];
axr_cl_dragLock = -1;
axr_cl_mods = nil;

[_display] call axr_cl_fnc_createControls;
