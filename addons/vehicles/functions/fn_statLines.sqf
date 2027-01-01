/*
 * axr_veh_fnc_statLines - the values of a vehicle with their bars, which compare with the best one of the same kind.
 * Arguments: 0: class <STRING>  1: vehicle, for its weight <OBJECT> (default: none, the weight is left out)
 * Return: [[name of the value as in STR_axr_veh_sort_..., length of the bar <NUMBER>, text], ...]
 */
params ["_class", ["_v", objNull]];
private _index = call axr_veh_fnc_index;
private _tab = ((_index get "row") getOrDefault [toLowerANSI _class, ["", 0]]) select 1;
private _max = (_index get "max") select _tab;
private _info = [_class] call axr_veh_fnc_info;
(_info get "values") params ["_speed", "_armor", "_seats", "_fuel", "_room", "_pylons", "_lift"];
private _weapons = _info get "weapons";
private _fnc_n = {(round _this) toFixed 0};
private _lines = [
    ["speed", _speed / (_max select 0), format ["%1 km/h", _speed call _fnc_n]],
    ["armor", _armor / (_max select 1), _armor call _fnc_n],
    ["seats", _seats / (_max select 2), str _seats],
    ["fuel", _fuel / (_max select 3), _fuel call _fnc_n]
];
if (!isNull _v) then {_lines pushBack ["mass", (getMass _v) / 60000, format ["%1 t", (getMass _v / 1000) toFixed 1]]};
_lines + [
    ["cargo", _room / (_max select 4), _room call _fnc_n],
    ["weapons", (count _weapons) / 8, [_weapons joinString ", ", "-"] select (_weapons isEqualTo [])],
    ["pylons", _pylons / (_max select 5), str _pylons],
    ["lift", _lift / (_max select 6), [format ["%1 kg", _lift call _fnc_n], "-"] select (_lift <= 0)]
]
