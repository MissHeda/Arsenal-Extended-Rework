// CBA preInit (missions and 3DEN): state defaults and arsenal open/close hooks.
// Off when the core stood down, when BWSK's own copy (bwsk_arsenal_filter) is still loaded, or by setting.
// axr_cl_on also hides the sort entry (condition in config.cpp).
axr_cl_on = false;
if !(missionNamespace getVariable ["axr_active", false]) exitWith {};
if (isClass (configFile >> "CfgPatches" >> "bwsk_arsenal_filter")) exitWith {
    [0, "mod checklist: bwsk_arsenal_filter is loaded, this copy stays off"] call axr_fnc_log;
};
axr_cl_on = true;
axr_cl_sortClass = "axr_sortChecklist";
axr_cl_sortName = getText (configFile >> "ace_arsenal_sorts" >> axr_cl_sortClass >> "displayName");
// Checklist state per panel side [left, right] (fn_loadProfile); one sync flag for both
axr_cl_unchecked = [createHashMap, createHashMap]; // unchecked mod keys
axr_cl_grouped = [true, true]; // "Sort mods together" (fn_sortStatement)
axr_cl_ascending = [false, false]; // "Sort ascending": replaces ACE's direction combo (fn_applyDirection)
axr_cl_favorites = [false, false]; // "Include favorites" (fn_filterPanel)
axr_cl_sync = false; // "Sync left and right panel": edits go to both sides (fn_onListSel)
axr_cl_applied = [false, false];
axr_cl_paused = false; // the catalogue is open: lists are filled without the filter (axr_fnc_catSearch)
axr_cl_thin = [false, false]; // the filter ran over the list as it stands (fn_filterPanel)
axr_cl_skipped = [false, false]; // a list was filled while paused: filter it when the catalogue closes
axr_cl_listSide = -1;
axr_cl_queue = [];
axr_cl_refreshPending = false;
axr_cl_refreshSides = []; // sides to refill (fn_onListSel)
axr_cl_mods = nil;
// Panel handlers are added at the first arsenal open, after ACE Arsenal Extended's preInit handlers
axr_cl_panelEHAdded = false;

["ace_arsenal_displayOpened", {call axr_cl_fnc_onDisplayOpened}] call CBA_fnc_addEventHandler;
["ace_arsenal_displayClosed", {call axr_cl_fnc_onDisplayClosed}] call CBA_fnc_addEventHandler;
