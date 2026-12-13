// Writes mode, sync and the checklist state of both sides to the profile (format: fn_loadProfile);
// saveProfileNamespace only on change. The old single-state variables stay untouched.
private _mode = [[0] call axr_cl_fnc_isActive, [1] call axr_cl_fnc_isActive];
private _panels = [0, 1] apply {
    private _list = keys (axr_cl_unchecked select _x);
    _list sort true;
    [_list, axr_cl_grouped select _x, axr_cl_ascending select _x, axr_cl_favorites select _x]
};

if (
    _mode isNotEqualTo (profileNamespace getVariable ["axr_cl_mode", []])
    || {_panels isNotEqualTo (profileNamespace getVariable ["axr_cl_panels", []])}
    || {axr_cl_sync isNotEqualTo (profileNamespace getVariable ["axr_cl_sync", false])}
) then {
    profileNamespace setVariable ["axr_cl_mode", _mode];
    profileNamespace setVariable ["axr_cl_panels", _panels];
    profileNamespace setVariable ["axr_cl_sync", axr_cl_sync];
    saveProfileNamespace;
};
