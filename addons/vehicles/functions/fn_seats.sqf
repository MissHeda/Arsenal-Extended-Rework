/*
 * axr_veh_fnc_seats - all seats of a vehicle, taken or not.
 * Arguments: 0: vehicle <OBJECT>
 * Return: [[role in small letters, index in the cargo, turret path, name, who sits there <OBJECT>], ...]
 */
params [["_vehicle", objNull, [objNull]]];
private _info = [typeOf _vehicle] call axr_veh_fnc_info;
private _air = _vehicle isKindOf "Air";
private _cargo = 0;
private _list = (fullCrew [_vehicle, "", true]) apply {
    _x params ["_unit", "_role", "_index", "_path", "_personal"];
    _role = toLowerANSI _role;
    private _name = switch (_role) do {
        case "driver": {localize (["STR_DRIVER", "STR_PILOT"] select _air)};
        case "cargo": {_cargo = _cargo + 1; format ["%1 %2", localize "STR_axr_veh_passenger", _cargo]};
        default {
            private _text = getText ([_vehicle, _path] call BIS_fnc_turretConfig >> "gunnerName");
            if (_text != "") then {_text} else {localize (["STR_GUNNER", "STR_COMMANDER"] select (_role == "commander"))}
        };
    };
    [_role, _index, _path, _name, _unit]
};
private _order = ["driver", "commander", "gunner", "turret", "cargo"];
_list = _list apply {[_order find (_x select 0), _x select 1, _x]};
private _sorted = [];
{
    private _rank = _x;
    {if ((_x select 0) == _rank) then {_sorted pushBack (_x select 2)}} forEach _list;
} forEach [0, 1, 2, 3, 4, -1];
_sorted
