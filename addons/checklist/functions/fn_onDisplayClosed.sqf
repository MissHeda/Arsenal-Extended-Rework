// ace_arsenal_displayClosed: save to the profile, stop the per-frame sync.
call axr_cl_fnc_saveProfile;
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
