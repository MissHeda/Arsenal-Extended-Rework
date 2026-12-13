// Reads the mode and the checklist state of both panel sides from the profile. Wrong types fall back to defaults.
// Profile: axr_cl_mode [leftActive, rightActive], axr_cl_sync <BOOL>,
// axr_cl_panels [[uncheckedKeys, grouped, ascending, favorites] left, [...] right].
// Migration (axr_cl_panels missing): the old single state (axr_cl_unchecked, axr_cl_grouped) goes to both sides.
// The old axr_cl_descending is not carried over: fn_saveProfile always wrote it, so a stored false was no choice,
// and true ("Sort descending" ticked) equals the new default ("Sort ascending" off = ACE's descending).
// Every side gets its own hashmap: the sides never share a reference.
// Returns [leftActive, rightActive].
// First start after the move from BWSK Gear: take over the state saved under the old names (bwsk_af_*).
{
    if (isNil {profileNamespace getVariable ("axr_cl_" + _x)}) then {
        private _old = profileNamespace getVariable ("bwsk_af_" + _x);
        if (!isNil "_old") then {profileNamespace setVariable ["axr_cl_" + _x, _old]};
    };
} forEach ["mode", "sync", "panels"];
private _mode = profileNamespace getVariable ["axr_cl_mode", []];
if !(_mode isEqualTypeArray [true, true]) then {_mode = [false, false]};

axr_cl_sync = profileNamespace getVariable ["axr_cl_sync", false];
if !(axr_cl_sync isEqualType true) then {axr_cl_sync = false};

private _fnc_keys = {
    private _map = createHashMap;
    if (_this isEqualType []) then {
        {
            if (_x isEqualType "" && {_x != ""}) then {_map set [_x, true]};
        } forEach _this;
    };
    _map
};
private _fnc_bool = {
    params ["_value", "_default"];
    [_default, _value] select (_value isEqualType true)
};

private _panels = profileNamespace getVariable "axr_cl_panels";
if (isNil "_panels" || {!(_panels isEqualType [])} || {count _panels != 2}) then {
    private _list = profileNamespace getVariable ["axr_cl_unchecked", []];
    private _grouped = [profileNamespace getVariable ["axr_cl_grouped", true], true] call _fnc_bool;
    _panels = [[_list, _grouped, false, false], [_list, _grouped, false, false]];
};

axr_cl_unchecked = [];
axr_cl_grouped = [];
axr_cl_ascending = [];
axr_cl_favorites = [];
{
    private _panel = [[], _x] select (_x isEqualType []);
    _panel params [["_list", []], ["_grouped", true], ["_ascending", false], ["_favorites", false]];
    axr_cl_unchecked pushBack (_list call _fnc_keys);
    axr_cl_grouped pushBack ([_grouped, true] call _fnc_bool);
    axr_cl_ascending pushBack ([_ascending, false] call _fnc_bool);
    axr_cl_favorites pushBack ([_favorites, false] call _fnc_bool);
} forEach _panels;

// Sync on: both sides must be equal (left wins)
if (axr_cl_sync) then {[0] call axr_cl_fnc_copySide};

+_mode
