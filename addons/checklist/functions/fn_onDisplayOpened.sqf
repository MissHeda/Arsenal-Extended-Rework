// ace_arsenal_displayOpened (fnc_onArsenalOpen, before the first fillLeftPanel).
params ["_display"];

call axr_cl_fnc_placeSort;

// Sorting of both sides: as the last Arsenal of this game left it, in any mission (uiNamespace, fn_onDisplayClosed; ACE
// itself forgets it with every mission). First opening after the game was started: alphabetical, with the setting "remember
// the last sorting" the checklist mode per side from the profile. The ticked mods are loaded either way.
(call axr_cl_fnc_loadProfile) params ["_left", "_right"];
call {
    private _session = uiNamespace getVariable ["axr_cl_session", []];
    if (_session isEqualTypeArray ["", "", 0, 0]) exitWith {
        _session params ["_sortLeft", "_sortRight", "_dirLeft", "_dirRight"];
        ace_arsenal_lastSortLeft = _sortLeft;
        ace_arsenal_lastSortRight = _sortRight;
        ace_arsenal_lastSortDirectionLeft = _dirLeft;
        ace_arsenal_lastSortDirectionRight = _dirRight;
    };
    if (missionNamespace getVariable ["axr_rememberSort", false]) then {
        if (_left) then {ace_arsenal_lastSortLeft = axr_cl_sortName};
        if (_right) then {ace_arsenal_lastSortRight = axr_cl_sortName};
    } else {
        ace_arsenal_lastSortLeft = "";
        ace_arsenal_lastSortRight = "";
        ace_arsenal_lastSortDirectionLeft = 1;
        ace_arsenal_lastSortDirectionRight = 1;
    };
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
