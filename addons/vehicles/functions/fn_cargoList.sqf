/*
 * axr_veh_fnc_cargoList - everything that can lie in a vehicle, from ACE's list of items.
 * Arguments: 0: kind <NUMBER> 0 weapons, 1 magazines, 2 items, 3 backpacks
 * Return: [[class, name, picture, mod [key, name, logo], mass], ...]
 */
params ["_kind"];
private _cache = uiNamespace getVariable ["axr_veh_cargoLists", []];
private _known = _cache param [_kind, []];
if (_known isNotEqualTo []) exitWith {_known};
private _all = uiNamespace getVariable ["ace_arsenal_configItems", createHashMap];
private _classes = createHashMap;
private _fnc_add = {
    if (_this isEqualType createHashMap) then {
        {if (!isNil "_y" && {_y isEqualType createHashMap}) then {_y call _fnc_add} else {_classes set [_x, true]}} forEach _this;
    };
};
// places in ACE's list: 0 weapons, 9 binoculars, 1 attachments, 2 magazines, 3-5 clothing, 6 backpacks, 7-8, 10-14 and 17-18 items, 15 grenades, 16 explosives
{(_all getOrDefault [_x, createHashMap]) call _fnc_add} forEach ([[0, 9], [2, 15, 16], [1, 3, 4, 5, 7, 8, 10, 11, 12, 13, 14, 17, 18], [6]] select _kind);
private _list = [];
{
    private _cfg = [_x] call axr_veh_fnc_cargo;
    if (!isNull _cfg) then {
        _list pushBack [configName _cfg, getText (_cfg >> "displayName"), getText (_cfg >> "picture"), [_cfg] call axr_cl_fnc_configMod, [_x] call axr_fnc_itemMass];
    };
} forEach keys _classes;
if (count _cache < 4) then {_cache resize [4, []]};
_cache set [_kind, _list];
uiNamespace setVariable ["axr_veh_cargoLists", _cache];
_list
