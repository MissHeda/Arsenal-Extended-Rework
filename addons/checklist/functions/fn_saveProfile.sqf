// Writes mode, sync, the checklist state of both sides (format: fn_loadProfile) and the sorting (fn_loadSorts) to the profile;
// saveProfileNamespace only on change. The old single-state variables stay untouched.
private _mode = [[0] call axr_cl_fnc_isActive, [1] call axr_cl_fnc_isActive];
private _panels = [0, 1] apply {
    private _list = keys (axr_cl_unchecked select _x);
    _list sort true;
    [_list, axr_cl_grouped select _x, axr_cl_ascending select _x, axr_cl_favorites select _x]
};

private _tabs = [];
{_tabs pushBack ([_x] + _y)} forEach axr_sortTabs;
_tabs sort true;
private _sorts = [
    [[0, missionNamespace getVariable ["ace_arsenal_lastSortLeft", ""], true] call axr_fnc_sortClass, missionNamespace getVariable ["ace_arsenal_lastSortDirectionLeft", 1]],
    [[1, missionNamespace getVariable ["ace_arsenal_lastSortRight", ""], true] call axr_fnc_sortClass, missionNamespace getVariable ["ace_arsenal_lastSortDirectionRight", 1]],
    _tabs
];

if (
    _mode isNotEqualTo (profileNamespace getVariable ["axr_cl_mode", []])
    || {_panels isNotEqualTo (profileNamespace getVariable ["axr_cl_panels", []])}
    || {_sorts isNotEqualTo (profileNamespace getVariable ["axr_cl_sorts", []])}
    || {axr_cl_sync isNotEqualTo (profileNamespace getVariable ["axr_cl_sync", false])}
) then {
    profileNamespace setVariable ["axr_cl_mode", _mode];
    profileNamespace setVariable ["axr_cl_panels", _panels];
    profileNamespace setVariable ["axr_cl_sync", axr_cl_sync];
    profileNamespace setVariable ["axr_cl_sorts", _sorts];
    saveProfileNamespace;
};
