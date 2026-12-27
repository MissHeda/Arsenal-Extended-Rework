// axr_cl_mods = [[key, name, logo, itemCount], ...]: Vanilla first, then by name.
// Only mods that own at least one item of the open arsenal (after ACE Arsenal Extended's variant filter).
// Counted once for each content of the lists: every item is looked at, with a large mod that takes a moment.
private _virtual = missionNamespace getVariable ["ace_arsenal_virtualItems", createHashMap];
private _gen = if (isNil "axr_ars") then {0} else {axr_ars getOrDefault ["fgen", 0]};
if (!isNil "axr_cl_mods" && {!isNil "axr_cl_modsOf"} && {(axr_cl_modsOf select 1) == _gen} && {(axr_cl_modsOf select 0) isEqualRef _virtual}) exitWith {};
axr_cl_modsOf = [_virtual, _gen];
private _counts = createHashMap;
private _info = createHashMap;
private _fnc_count = {
    params ["_class", "_kind"];
    if !(_class isEqualType "" && {_class != ""}) exitWith {};
    private _key = [_class, _kind] call axr_cl_fnc_getModKey;
    if (_key == "") exitWith {}; // mission / campaign insignia
    _counts set [_key, (_counts getOrDefault [_key, 0]) + 1];
};

// ace_arsenal_virtualItems: nested hashmaps, leaves are class names
private _fnc_walk = {
    params ["_map"];
    {
        if (!isNil "_y" && {_y isEqualType createHashMap}) then {
            [_y] call _fnc_walk;
        } else {
            [_x, ""] call _fnc_count;
        };
    } forEach _map;
};
if (_virtual isEqualType createHashMap) then {[_virtual] call _fnc_walk};

{
    private _map = missionNamespace getVariable [_x select 0, createHashMap];
    if (_map isEqualType createHashMap) then {
        private _kind = _x select 1;
        {[_x, _kind] call _fnc_count} forEach keys _map;
    };
} forEach [["ace_arsenal_faceCache", "face"], ["ace_arsenal_voiceCache", "voice"], ["ace_arsenal_insigniaCache", "insignia"]];

// Display name + logo per key (several dirs can share a key, the first one wins)
private _dirCache = uiNamespace getVariable ["axr_cl_dirCache", createHashMap];
{
    _y params [["_key", ""], ["_name", ""], ["_logo", ""]];
    if (_key isEqualType "" && {_key in _counts} && {!(_key in _info)}) then {_info set [_key, [_name, _logo]]};
} forEach _dirCache;

private _mods = [];
{
    (_info getOrDefault [_x, [_x, ""]]) params [["_name", _x, [""]], ["_logo", "", [""]]];
    if (_x == "#vanilla") then {_name = localize "STR_axr_checklist_vanilla"};
    _mods pushBack [[toLower _name, ""] select (_x == "#vanilla"), _x, _name, _logo, _y];
} forEach _counts;
_mods sort true;
axr_cl_mods = _mods apply {_x select [1, 4]};
