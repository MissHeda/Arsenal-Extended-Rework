// The sorting stored in the profile (fn_saveProfile): axr_cl_sorts [[class, direction] left, [...] right, [[tab, class,
// direction], ...] categories]. Direction as in ACE: 0 ascending, 1 descending. Anything broken counts as alphabetical.
// Nothing stored yet (up to 1.1.0 only the checklist mode was): the sides that were left in checklist mode.
// Params: 0: checklist mode <ARRAY> [left, right] (fn_loadProfile)
// Returns [[[title, direction] left, [...] right], tabs <HASHMAP> (axr_fnc_sortTab)]
params ["_mode"];
private _stored = profileNamespace getVariable "axr_cl_sorts";
if (isNil "_stored" || {!(_stored isEqualType [])}) then {
    _stored = (_mode apply {[["", axr_cl_sortClass] select _x, 1]}) + [[]];
};
private _fnc_dir = {[1, 0] select (_this isEqualTo 0)};
private _sides = [0, 1] apply {
    private _entry = _stored param [_x, []];
    if (_entry isEqualType [] && {_entry isEqualTypeArray ["", 0]}) then {
        [[_x, _entry select 0] call axr_fnc_sortClass, (_entry select 1) call _fnc_dir]
    } else {["", 1]}
};
private _tabs = createHashMap;
private _list = _stored param [2, []];
if (_list isEqualType []) then {
    {
        if (_x isEqualType [] && {_x isEqualTypeArray ["", "", 0]}) then {_tabs set [_x select 0, [_x select 1, (_x select 2) call _fnc_dir]]};
    } forEach _list;
};
[_sides, _tabs]
