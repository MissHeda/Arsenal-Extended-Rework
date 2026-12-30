/*
 * axr_veh_fnc_index - every vehicle of the game, sorted into the tabs of the window. Built when first needed, kept until the game ends.
 * The game's own garage decides the same way what is a vehicle and which kind it is. Vehicles with the same model of the same mod share a
 * row (forceInGarage: a row of its own); the classes of a row are its variants (tab "paint").
 * Rows that are versions of one vehicle (Fennek, Fennek (GMG), Fennek (HMG); HEMTT Ammo, HEMTT Fuel) are a family: a row of the left list, the versions are
 * in the panel below it (axr_veh_fnc_versions). Same mod and same kind, and either the same name before the bracket, or the same first word and the same
 * class in the config they all come from.
 * Return: <HASHMAP> "tabs" [[row, ...] x 6]  "rows" row -> [class, ...]  "row" class (small letters) -> [row, tab]
 *         "families" [[family, ...] x 6]  "family" family -> [row, ...]  "familyOf" row -> family
 *         "max" [[highest speed, armour, seats, fuel, cargo, pylons, lift] x 6]
 */
private _index = uiNamespace getVariable "axr_veh_index";
if (!isNil "_index") exitWith {_index};
private _tabs = [[], [], [], [], [], []];
private _rows = createHashMap;
private _rowOf = createHashMap;
private _nobody = getText (configFile >> "CfgVehicles" >> "All" >> "crew");
{
    private _tab = switch (toLowerANSI getText (_x >> "simulation")) do {
        case "car"; case "carx": {0};
        case "tank"; case "tankx": {[5, 1] select (getNumber (_x >> "maxSpeed") > 0)};
        case "helicopter"; case "helicopterx"; case "helicopterrtd": {2};
        case "airplane"; case "airplanex": {3};
        case "ship"; case "shipx"; case "submarinex": {4};
        default {-1};
    };
    if (_tab >= 0) then {
        private _class = configName _x;
        private _model = toLowerANSI getText (_x >> "model");
        private _row = format ["%1|%2|%3", _tab, ([_x] call axr_cl_fnc_configMod) select 0, _model];
        if (getNumber (_x >> "forceInGarage") > 0) then {_row = _row + ":" + _class};
        if !(_row in _rows) then {
            _rows set [_row, []];
            (_tabs select _tab) pushBack _row;
        };
        (_rows get _row) pushBack _class;
        _rowOf set [toLowerANSI _class, [_row, _tab]];
    };
} forEach ("getNumber (_x >> 'scope') == 2 && {getText (_x >> 'crew') != _nobody}" configClasses (configFile >> "CfgVehicles"));
_index = createHashMapFromArray [["tabs", _tabs], ["rows", _rows], ["row", _rowOf]];
uiNamespace setVariable ["axr_veh_index", _index];

private _general = createHashMapFromArray ([
    "all", "allvehicles", "land", "landvehicle", "car", "car_f", "wheeled_apc", "wheeled_apc_f", "truck", "truck_f", "motorcycle", "tank", "tank_f", "tracked_apc", "apc_tracked_f",
    "air", "helicopter", "helicopter_base_f", "helicopter_base_h", "plane", "plane_base_f", "uav", "vtol_base_f", "ship", "ship_f", "boat_f",
    "staticweapon", "staticmgweapon", "staticgrenadelauncher", "staticaaweapon", "staticatweapon", "staticmortar", "staticcannon", "staticsearchlight"
] apply {[_x, true]});
private _families = createHashMap;
private _familyOf = createHashMap;
private _named = createHashMap;   // key -> row that had it first
{
    private _tab = _forEachIndex;
    {
        private _row = _x;
        private _class = (_rows get _row) select 0;
        private _cfg = configFile >> "CfgVehicles" >> _class;
        private _mod = (_row splitString "|") param [1, ""];
        private _name = toLower trim (((([_class] call axr_veh_fnc_info) get "name")) regexReplace ["\s*\([^()]*\)\s*$", ""]);
        private _first = (_name splitString " ") param [0, ""];
        // the last class before those every vehicle of the kind comes from
        private _base = _cfg;
        private _parent = inheritsFrom _base;
        while {!isNull _parent && {!((toLowerANSI configName _parent) in _general)}} do {
            _base = _parent;
            _parent = inheritsFrom _base;
        };
        private _keys = [];
        if (_name != "") then {_keys pushBack format ["%1|%2|n|%3", _tab, _mod, _name]};
        if (_first != "" && {!isNull _parent}) then {_keys pushBack format ["%1|%2|b|%3|%4", _tab, _mod, toLowerANSI configName _base, _first]};
        private _family = _row;
        _families set [_family, [_row]];
        _familyOf set [_row, _family];
        {
            private _with = _named get _x;
            if (isNil "_with") then {_named set [_x, _row]; continue};
            private _other = _familyOf get _with;
            _family = _familyOf get _row;
            if (_other != _family) then {
                private _moved = _families deleteAt _family;
                (_families get _other) append _moved;
                {_familyOf set [_x, _other]} forEach _moved;
            };
        } forEach _keys;
    } forEach _x;
} forEach _tabs;
_index set ["family", _families];
_index set ["familyOf", _familyOf];
_index set ["families", _tabs apply {_x select {_x in _families}}];
_index set ["max", _tabs apply {
    private _max = [1, 1, 1, 1, 1, 1, 1];
    {
        {
            private _values = ([_x] call axr_veh_fnc_info) get "values";
            {_max set [_forEachIndex, _x max (_max select _forEachIndex)]} forEach _values;
        } forEach (_rows get _x);
    } forEach _x;
    _max
}];
_index
