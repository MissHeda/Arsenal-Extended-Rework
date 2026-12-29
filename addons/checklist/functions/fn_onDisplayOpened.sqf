// ace_arsenal_displayOpened (fnc_onArsenalOpen, before the first fillLeftPanel).
params ["_display"];

call axr_cl_fnc_placeSort;

// Sorting of both sides and of the categories (axr_fnc_sortTab): as the last Arsenal of this game left it, in any mission
// (uiNamespace, fn_onDisplayClosed; ACE itself forgets it with every mission). First opening after the game was started:
// alphabetical, with the setting "after a restart as well" from the profile. "Remember the last sorting" off: every opening
// alphabetical. The ticked mods are loaded either way.
private _mode = call axr_cl_fnc_loadProfile;
private _state = [["", 1], ["", 1]];
axr_sortKeys = ["", ""];
axr_sortTabs = createHashMap;
call {
    if (!axr_keepSort) exitWith {};
    private _session = uiNamespace getVariable ["axr_cl_session", []];
    if (_session isEqualTypeArray ["", "", 0, 0]) exitWith {
        _session params ["_sortLeft", "_sortRight", "_dirLeft", "_dirRight"];
        _state = [[_sortLeft, _dirLeft], [_sortRight, _dirRight]];
        axr_sortTabs = +(uiNamespace getVariable ["axr_cl_sessionTabs", createHashMap]);
    };
    if (axr_rememberSort) then {
        ([_mode] call axr_cl_fnc_loadSorts) params ["_sides", "_tabs"];
        _state = _sides;
        axr_sortTabs = _tabs;
    };
};
_state params ["_stateLeft", "_stateRight"];
ace_arsenal_lastSortLeft = _stateLeft select 0;
ace_arsenal_lastSortDirectionLeft = _stateLeft select 1;
ace_arsenal_lastSortRight = _stateRight select 0;
ace_arsenal_lastSortDirectionRight = _stateRight select 1;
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
