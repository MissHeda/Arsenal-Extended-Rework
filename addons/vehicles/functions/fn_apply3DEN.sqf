/*
 * axr_veh_fnc_apply3DEN - the changes onto the vehicle in the editor and all marked ones of its class, stored as the editor's own attributes. One
 * step for Undo. Another class: the editor swaps it itself and keeps name, place, init, fuel, group and connections. It does that only within a
 * side, so a crew of another side goes first and a new one comes after it, in a group of its own.
 * Paints that are no class in the config (set by a script) cannot be stored in the editor.
 * Arguments: 0: vehicle <OBJECT>  1: record before <HASHMAP>  2: record now <HASHMAP>
 */
params ["_entity", "_start", "_record"];
if (isNull _entity) exitWith {};
private _class = _record get "class";
private _swap = typeOf _entity != _class;
private _old = get3DENSelected "object";
private _objects = _old select {typeOf _x == typeOf _entity};
if !(_entity in _objects) then {_objects = [_entity]};
private _why = "";
if (_swap) then {
    private _can = _objects select {([_x] call axr_veh_fnc_loaded) == ""};
    if (count _can < count _objects) then {_why = "STR_axr_veh_passengers"};
    _objects = _can;
};
// the editor takes only the crew it knows along: units with a seat from axr_veh_fnc_seat3DEN would be left standing about. They go when the
// new crew is there, so that the group with its waypoints is never empty
private _left = [];   // [place, group, units]; a swapped vehicle has another ID, but the same place
if (_swap) then {
    {
        private _units = (crew _x) select {!(((_x get3DENAttribute "axr_veh_seat") param [0, ""]) in ["", "[]"])};
        _left pushBack [getPosWorld _x, group effectiveCommander _x, _units];
    } forEach _objects;
};
collect3DENHistory {
    if (_swap && {_objects isNotEqualTo []}) then {
        private _side = [east, west, independent, civilian] select ((getNumber (configFile >> "CfgVehicles" >> _class >> "side") max 0) min 3);
        private _others = [];
        {if (crew _x isNotEqualTo [] && {side group effectiveCommander _x != _side}) then {_others append crew _x}} forEach _objects;
        if (_others isNotEqualTo []) then {delete3DENEntities _others};
        set3DENSelected _objects;
        _objects set3DENObjectType _class;
        _objects = (get3DENSelected "object") select {typeOf _x == _class};
        if (_objects isEqualTo []) then {_why = "STR_axr_veh_no_swap"; set3DENSelected _old};
    };
    {
        private _object = _x;
        private _was = [[], grpNull, []];
        if (_left isNotEqualTo []) then {
            private _sorted = _left apply {[(_x select 0) distance2D _object, 0]};
            {_x set [1, _forEachIndex]} forEach _sorted;
            _sorted sort true;
            _was = _left select (_sorted select 0 select 1);
        };
        // a swapped one starts from what its class has, the others from what was changed in the window
        private _before = if (_swap) then {[_object] call axr_veh_fnc_read} else {_start};
        private _paint = _record get "paint";
        if (_paint != (_before get "paint") || {(_record get "parts") isNotEqualTo (_before get "parts")}) then {
            private _anims = [];
            {_anims append _x} forEach (_record get "parts");
            _object set3DENAttribute ["VehicleCustomization", [[[_paint, 1], []] select (_paint == ""), _anims]];
            _object set3DENAttribute ["ObjectTexture", _paint];
            [_object, _record, ["parts", "paint"]] call axr_veh_fnc_write;
            axr_veh_edited pushBackUnique get3DENEntityID _object;   // axr_veh_fnc_undo3DEN
        };
        if ((_record get "pylons") isNotEqualTo (_before get "pylons")) then {
            private _text = "";
            {
                _x params ["_magazine", "_turret"];
                _text = _text + _magazine + str ([_turret, [-1]] select (_turret isEqualTo [])) + ";";
            } forEach (_record get "pylons");
            _object set3DENAttribute ["Pylons", _text];
        };
        if ((_record get "cargo") isNotEqualTo (_before get "cargo")) then {
            _object set3DENAttribute ["ammoBox", str [_record get "cargo", false]];
        };
        private _gone = (_before get "crew") - (_record get "crew");
        private _more = (_record get "crew") - (_before get "crew");
        if (_gone isNotEqualTo [] || {_more isNotEqualTo []}) then {
            private _group = group effectiveCommander _object;
            // not that of a crew of another side
            private _side = [east, west, independent, civilian] select ((getNumber (configOf _object >> "side") max 0) min 3);
            if (isNull _group && {side (_was select 1) == _side}) then {_group = _was select 1};
            private _out = (fullCrew _object) select {
                _x params ["_unit", "_role", "_index", "_path"];
                [typeOf _unit, toLowerANSI _role, _index, _path] in _gone && {(_unit get3DENAttribute "ControlSP") isNotEqualTo [true]} && {(_unit get3DENAttribute "ControlMP") isNotEqualTo [true]}
            };
            private _taken = ((fullCrew _object) - _out) apply {[toLowerANSI (_x select 1), _x select 2, _x select 3]};
            // first the new ones: a group without units is gone
            private _place = getPosATL _object;
            private _new = [];
            {
                if !((_x select [1, 3]) in _taken) then {
                    private _data = ["Object", _x select 0, _place];
                    private _unit = if (isNull _group) then {create3DENEntity _data} else {_group create3DENEntity _data};
                    if (!isNull _unit) then {
                        if (isNull _group) then {_group = group _unit};
                        _new pushBack [_unit, _x];
                    };
                };
            } forEach _more;
            if (_out isNotEqualTo []) then {delete3DENEntities (_out apply {_x select 0})};
            {["store", _x select 0, _object, _x select 1] call axr_veh_fnc_seat3DEN} forEach _new;
        };
        // what the crew wears: new units, and those that wear something else than before
        private _dressed = [];
        {
            _x params ["_unit", "_role", "_index", "_path"];
            private _seat = [toLowerANSI _role, _index, _path];
            private _loadout = ["get", _record getOrDefault ["gear", []], _seat] call axr_veh_fnc_gear;
            private _is = ["get", _before getOrDefault ["gear", []], _seat] call axr_veh_fnc_gear;
            if (_loadout isNotEqualTo _is && {get3DENEntityID _unit >= 0}) then {
                ["wear", _unit, _loadout] call axr_veh_fnc_gear;
                _dressed pushBack _unit;
            };
        } forEach fullCrew _object;
        if (_dressed isNotEqualTo []) then {save3DENInventory _dressed};
        private _rest = (_was select 2) select {_x in (all3DENEntities select 0)};
        if (_rest isNotEqualTo []) then {delete3DENEntities _rest};
    } forEach _objects;
    if (_objects isNotEqualTo []) then {set3DENSelected _objects};
};
if (_why != "") then {[localize _why, 1, 6] call BIS_fnc_3DENNotification};
