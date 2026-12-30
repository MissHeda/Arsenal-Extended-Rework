/*
 * axr_veh_fnc_read - a vehicle as a record: all that this window can change. Only text, numbers and lists, so it can be stored and copied.
 * Arguments: 0: vehicle <OBJECT>  1: with what the crew wears <BOOL> (default false: "gear" stays empty)
 * Return: <HASHMAP>
 *   class, paint (class in textureSources, "" = none of them), textures [picture, ...], parts [[class, state], ...],
 *   pylons [[magazine, turret, rounds], ...], crew [[class, role, index, turret], ...] without players,
 *   gear [[[role, index, turret], loadout], ...] (axr_veh_fnc_gear)
 *   cargo [[[class, ...], [amount, ...]] x 4] weapons, magazines, items, backpacks
 */
params [["_vehicle", objNull, [objNull]], ["_gear", false]];
([_vehicle] call BIS_fnc_getVehicleCustomization) params [["_paint", []], ["_anims", []]];
private _parts = [];
for "_i" from 0 to (count _anims - 2) step 2 do {_parts pushBack [_anims select _i, _anims select (_i + 1)]};
createHashMapFromArray [
    ["class", typeOf _vehicle],
    ["paint", _paint param [0, ""]],
    ["textures", getObjectTextures _vehicle],
    ["parts", _parts],
    ["pylons", (getAllPylonsInfo _vehicle) apply {[_x select 3, [_x select 2, []] select ((_x select 2) isEqualTo [-1]), _x select 4]}],
    ["crew", (fullCrew _vehicle) select {!isPlayer (_x select 0) && {alive (_x select 0)}} apply {[typeOf (_x select 0), toLowerANSI (_x select 1), _x select 2, _x select 3]}],
    ["gear", if (_gear) then {["read", _vehicle] call axr_veh_fnc_gear} else {[]}],
    ["cargo", [getWeaponCargo _vehicle, getMagazineCargo _vehicle, getItemCargo _vehicle, getBackpackCargo _vehicle]]
]
