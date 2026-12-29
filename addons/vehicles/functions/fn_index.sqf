/*
 * axr_veh_fnc_index - every vehicle of the game, sorted into the tabs of the window. Built when first needed, kept until the game ends.
 * The game's own garage decides the same way what is a vehicle and which kind it is. Vehicles with the same model of the same mod share a
 * row (forceInGarage: a row of its own); the classes of a row are its variants (axr_veh_fnc_panel).
 * Return: <HASHMAP> "tabs" [[row, ...] x 6]  "rows" row -> [class, ...]  "row" class (small letters) -> [row, tab]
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
