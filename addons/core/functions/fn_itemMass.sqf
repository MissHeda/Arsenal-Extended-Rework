/*
 * axr_fnc_itemMass - space an item takes in a uniform, vest or backpack (the game's "mass"). Cached for the game.
 * Arguments: 0: class <STRING> or config <CONFIG>
 * Return: <NUMBER>
 */
params [["_item", "", ["", configNull]]];
private _key = if (_item isEqualType "") then {toLowerANSI _item} else {toLowerANSI configName _item};
if (isNil "axr_masses") then {axr_masses = createHashMap};
axr_masses getOrDefaultCall [_key, {
    private _cfg = if (_item isEqualType "") then {
        private _root = ["CfgWeapons", "CfgMagazines", "CfgVehicles", "CfgGlasses"] findIf {isClass (configFile >> _x >> _item)};
        if (_root < 0) then {configNull} else {configFile >> (["CfgWeapons", "CfgMagazines", "CfgVehicles", "CfgGlasses"] select _root) >> _item}
    } else {_item};
    private _mass = getNumber (_cfg >> "mass");
    {if (_mass == 0) then {_mass = getNumber (_cfg >> _x >> "mass")}} forEach ["ItemInfo", "WeaponSlotsInfo"];
    _mass
}, true]
