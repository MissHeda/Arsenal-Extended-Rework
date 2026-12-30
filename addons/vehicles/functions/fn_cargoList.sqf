/*
 * axr_veh_fnc_cargoList - what can lie in a vehicle, from ACE's list of items, one tab of the outer column on the right.
 * Arguments: 0: tab <NUMBER> 5 primary, 6 handgun, 7 launcher, 8 headgear, 9 uniform, 10 vest, 11 backpack, 12 goggles, 13 night vision,
 *               14 binoculars, 15 map, 16 GPS, 17 radio, 18 compass, 19 watch, 20 attachments, 21 magazines, 22 grenades, 23 explosives, 24 others
 * Return: [[class, name, picture, mod [key, name, logo], mass, kind], ...]; kind: 0 weapon, 1 magazine, 2 item, 3 backpack for the game
 */
params ["_tab"];
private _cache = uiNamespace getVariable "axr_veh_cargoLists";
if (isNil "_cache") then {_cache = createHashMap; uiNamespace setVariable ["axr_veh_cargoLists", _cache]};
private _known = _cache getOrDefault [_tab, []];
if (_known isNotEqualTo []) exitWith {_known};
private _all = uiNamespace getVariable ["ace_arsenal_configItems", createHashMap];
private _classes = createHashMap;
private _fnc_add = {
    if (_this isEqualType createHashMap) then {
        {if (!isNil "_y" && {_y isEqualType createHashMap}) then {_y call _fnc_add} else {_classes set [_x, true]}} forEach _this;
    };
};
// places in ACE's list
{
    private _part = _all;
    {_part = if (_part isEqualType createHashMap) then {_part getOrDefault [_x, createHashMap]} else {createHashMap}} forEach _x;
    _part call _fnc_add;
} forEach ([[[0, 0]], [[0, 2]], [[0, 1]], [[3]], [[4]], [[5]], [[6]], [[7], [18]], [[8]], [[9]], [[10]], [[14]], [[12]], [[11]], [[13]], [[1]], [[2]], [[15]], [[16]], [[17]]] param [_tab - 5, []]);
private _list = [];
{
    private _cfg = [_x] call axr_veh_fnc_cargo;
    if (!isNull _cfg) then {
        // some of ACE's items are magazines for the game (painkillers, notepad): they lie with those
        private _kind = switch (true) do {
            case (_tab in [5, 6, 7, 14]): {0};
            case (_tab == 11): {3};
            case (isClass (configFile >> "CfgMagazines" >> _x)): {1};
            default {2};
        };
        _list pushBack [configName _cfg, getText (_cfg >> "displayName"), getText (_cfg >> "picture"), [_cfg] call axr_cl_fnc_configMod, [_x] call axr_fnc_itemMass, _kind];
    };
} forEach keys _classes;
_cache set [_tab, _list];
_list
