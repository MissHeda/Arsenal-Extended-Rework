// ace_arsenal_displayClosed: save to the profile, stop the per-frame sync.
call axr_cl_fnc_saveProfile;
// the sorting of both sides stays as it is until the game is closed (fn_onDisplayOpened; Mia 2026-12-25: TRY and back)
uiNamespace setVariable ["axr_cl_session", [
    missionNamespace getVariable ["ace_arsenal_lastSortLeft", ""], missionNamespace getVariable ["ace_arsenal_lastSortRight", ""],
    missionNamespace getVariable ["ace_arsenal_lastSortDirectionLeft", 1], missionNamespace getVariable ["ace_arsenal_lastSortDirectionRight", 1]
]];
if (!isNil "axr_cl_drawEH") then {
    removeMissionEventHandler ["Draw3D", axr_cl_drawEH];
    axr_cl_drawEH = nil;
};
axr_cl_listSide = -1;
axr_cl_queue = [];
axr_cl_refreshPending = false;
axr_cl_refreshSides = [];
axr_cl_dragLock = -1;
axr_cl_mods = nil;
axr_cl_modsOf = nil;
