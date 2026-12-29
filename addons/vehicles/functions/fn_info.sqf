/*
 * axr_veh_fnc_info - what the config says about a vehicle. Kept until the game ends.
 * Arguments: 0: class <STRING>
 * Return: <HASHMAP> name, author, picture, preview (photo), faction, side, mod [key, name, logo], paints / parts [[class, name], ...],
 *         crew (class of the driver), cargoCrew, pylons (number), values [speed, armour, seats, fuel, cargo, pylons, lift], weapons [name, ...]
 */
params [["_class", "", [""]]];
private _cache = uiNamespace getVariable "axr_veh_infos";
if (isNil "_cache") then {
    _cache = createHashMap;
    uiNamespace setVariable ["axr_veh_infos", _cache];
};
_cache getOrDefaultCall [toLowerANSI _class, {
    private _cfg = configFile >> "CfgVehicles" >> _class;
    private _faction = getText (_cfg >> "faction");
    // as the game's garage: with a name and not hidden, but also those meant for other factions
    private _fnc_sources = {
        private _list = [];
        {
            private _name = getText (_x >> "displayName");
            if (_name != "" && {getNumber (_x >> "scope") > 1 || {!isNumber (_x >> "scope")}}) then {
                _list pushBack [configName _x, _name];
            };
        } forEach configProperties [_this, "isClass _x", true];
        _list
    };
    // seats and weapons of all turrets
    private _weapons = getArray (_cfg >> "weapons");
    private _seats = (getNumber (_cfg >> "transportSoldier")) + ([0, 1] select (getNumber (_cfg >> "hasDriver") != 0 || {!isNumber (_cfg >> "hasDriver")}));
    private _fnc_turrets = {
        {
            if (getNumber (_x >> "hasGunner") != 0 || {!isNumber (_x >> "hasGunner")}) then {_seats = _seats + 1};
            _weapons append getArray (_x >> "weapons");
            (_x >> "Turrets") call _fnc_turrets;
        } forEach configProperties [_this, "isClass _x", true];
    };
    (_cfg >> "Turrets") call _fnc_turrets;
    private _names = [];
    {
        private _weapon = configFile >> "CfgWeapons" >> _x;
        private _name = getText (_weapon >> "displayName");
        // horns, laser designators' safe modes and countermeasures are no armament
        if (_name != "" && {!(_x isKindOf ["CarHorn", configFile >> "CfgWeapons"])} && {!(_x isKindOf ["SmokeLauncher", configFile >> "CfgWeapons"])} && {!(_x isKindOf ["FakeWeapon", configFile >> "CfgWeapons"])}) then {_names pushBackUnique _name};
    } forEach (_weapons select {_x isEqualType ""});
    private _pylons = count configProperties [_cfg >> "Components" >> "TransportPylonsComponent" >> "Pylons", "isClass _x", true];
    private _cargoCrew = (getArray (_cfg >> "typicalCargo")) select {_x isEqualType "" && {_x isKindOf "CAManBase"} && {_x != "Soldier"}};
    private _crew = getText (_cfg >> "crew");
    createHashMapFromArray [
        ["name", [getText (_cfg >> "displayName"), _class] select (getText (_cfg >> "displayName") == "")],
        ["author", getText (_cfg >> "author")],
        ["picture", getText (_cfg >> "picture")],
        ["preview", getText (_cfg >> "editorPreview")],
        ["faction", [getText (configFile >> "CfgFactionClasses" >> _faction >> "displayName"), _faction] select !isClass (configFile >> "CfgFactionClasses" >> _faction)],
        ["side", getNumber (_cfg >> "side")],
        ["mod", [_cfg] call axr_cl_fnc_configMod],
        ["paints", (_cfg >> "textureSources") call _fnc_sources],
        ["parts", (_cfg >> "animationSources") call _fnc_sources],
        ["crew", _crew],
        ["cargoCrew", _cargoCrew param [0, _crew]],
        ["pylons", _pylons],
        ["weapons", _names],
        ["uav", getNumber (_cfg >> "isUav") > 0],
        ["values", [
            getNumber (_cfg >> "maxSpeed"), getNumber (_cfg >> "armor"), _seats, getNumber (_cfg >> "fuelCapacity"),
            getNumber (_cfg >> "maximumLoad"), _pylons, getNumber (_cfg >> "slingLoadMaxCargoMass")
        ]]
    ]
}, true]
