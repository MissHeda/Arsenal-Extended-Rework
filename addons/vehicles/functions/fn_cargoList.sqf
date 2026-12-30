/*
 * axr_veh_fnc_cargoList - what can lie in a vehicle, one tab of the two outer columns on the right. From ACE's list of items, sorted as in its Arsenal.
 * Arguments: 0: tab <NUMBER> as ACE's left ones: 5 primary, 6 handgun, 7 launcher, 8 headgear, 9 uniform, 10 vest, 11 backpack, 12 goggles,
 *               13 night vision, 14 binoculars, 15 map, 16 GPS, 17 radio, 18 compass, 19 watch
 *               as its right ones: 20 optics, 21 side, 22 muzzle, 23 bipod, 24 magazines for the weapons in the vehicle and of the player,
 *               25 all magazines, 26 grenades, 27 explosives, 28 others, 29-38 tabs that mods add (axr_veh_fnc_custom)
 * Return: [[class, name, picture, mod [key, name, logo], mass, kind], ...]; kind: 0 weapon, 1 magazine, 2 item, 3 backpack for the game
 */
params ["_tab"];
private _cache = uiNamespace getVariable "axr_veh_cargoLists";
if (isNil "_cache") then {_cache = createHashMap; uiNamespace setVariable ["axr_veh_cargoLists", _cache]};
private _fixed = _tab != 24 && {_tab < 28};   // the others depend on the vehicle or the mission
private _known = if (_fixed) then {_cache getOrDefault [_tab, []]} else {[]};
if (_known isNotEqualTo []) exitWith {_known};
private _all = uiNamespace getVariable ["ace_arsenal_configItems", createHashMap];
private _custom = if (isNil "axr_veh_s") then {call axr_veh_fnc_custom} else {axr_veh_s get "custom"};
private _classes = createHashMap;
private _fnc_add = {
    if (_this isEqualType createHashMap) then {
        {if (!isNil "_y" && {_y isEqualType createHashMap}) then {_y call _fnc_add} else {_classes set [_x, true]}} forEach _this;
    };
};
switch (true) do {
    case (_tab == 24): {
        private _weapons = if (isNil "axr_veh_s") then {[]} else {+(((axr_veh_s get "record") get "cargo") select 0 select 0)};
        if (!isNull player) then {_weapons append (weapons player)};
        private _magazines = _all getOrDefault [2, createHashMap];
        {{if (_x in _magazines) then {_classes set [_x, true]}} forEach (compatibleMagazines _x)} forEach (_weapons arrayIntersect _weapons);
    };
    case (_tab > 28): {{_classes set [_x, true]} forEach ((_custom param [_tab - 29, [[]]]) select 0)};
    default {
        // places in ACE's list
        {
            private _part = _all;
            {_part = if (_part isEqualType createHashMap) then {_part getOrDefault [_x, createHashMap]} else {createHashMap}} forEach _x;
            _part call _fnc_add;
        } forEach ([
            [[0, 0]], [[0, 2]], [[0, 1]], [[3]], [[4]], [[5]], [[6]], [[7]], [[8]], [[9]], [[10]], [[14]], [[12]], [[11]], [[13]],
            [[1, 0]], [[1, 1]], [[1, 2]], [[1, 3]], [], [[2]], [[15]], [[16]], [[17], [18]]
        ] param [_tab - 5, []]);
        // as in ACE: what has a tab of its own is not among the others
        if (_tab == 28) then {{{_classes deleteAt _x} forEach (_x select 0)} forEach _custom};
    };
};
private _list = [];
{
    private _class = _x;
    private _item = _cache getOrDefaultCall ["c:" + _class, {
        private _cfg = [_class] call axr_veh_fnc_cargo;
        // some of ACE's items are magazines for the game (painkillers, notepad): they lie with those
        private _kind = switch (true) do {
            case (_tab in [5, 6, 7, 14]): {0};
            case (_tab == 11): {3};
            case (isClass (configFile >> "CfgMagazines" >> _class)): {1};
            // a mod's own tab can hold anything
            case (isClass (configFile >> "CfgVehicles" >> _class)): {3};
            case (getNumber (_cfg >> "type") in [1, 2, 4] || {getNumber (_cfg >> "type") == 4096 && {toLowerANSI getText (_cfg >> "simulation") in ["weapon", "binocular"]}}): {0};
            default {2};
        };
        if (isNull _cfg) then {[]} else {[configName _cfg, getText (_cfg >> "displayName"), getText (_cfg >> "picture"), [_cfg] call axr_cl_fnc_configMod, [_class] call axr_fnc_itemMass, _kind]}
    }, true];
    if (_item isNotEqualTo []) then {_list pushBack _item};
} forEach keys _classes;
if (_fixed) then {_cache set [_tab, _list]};
_list
