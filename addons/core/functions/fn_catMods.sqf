/*
 * axr_fnc_catMods - the mods of the catalogue's entries: Vanilla first, then by name. "Empty" and insignia of the
 * mission belong to no mod and do not count.
 * Arguments: 0: entries <ARRAY> (axr_fnc_catRead)
 * Return: [[mod key, name, logo, number of entries], ...]
 */
params [["_entries", [], [[]]]];
private _counts = createHashMap;
private _names = createHashMap;
{
    private _key = _x select 3;
    if (_key != "") then {
        _counts set [_key, (_counts getOrDefault [_key, 0]) + 1];
        _names set [_key, _x select 4];
    };
} forEach _entries;
private _logos = uiNamespace getVariable ["axr_catLogos", createHashMap];
private _mods = [];
{
    // folders of one mod share a key: the name seen first counts
    (_logos getOrDefault [_x, [_names get _x, ""]]) params ["_name", "_logo"];
    _mods pushBack [[toLower _name, ""] select (_x == "#vanilla"), _x, _name, _logo, _y];
} forEach _counts;
_mods sort true;
_mods apply {_x select [1, 4]}
