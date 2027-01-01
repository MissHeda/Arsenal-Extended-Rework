/*
 * axr_veh_fnc_pick - every change the user makes: into the record, onto the vehicle in the picture, lists follow with the next frame.
 * Arguments: 0: what <STRING>  others:
 *   "class", class            "paint", class ("" = as it came)       "part", class (switches on / off)
 *   "pylon", number from 0, magazine, turret                         "preset", [magazine, ...]
 *   "seat", [class, role, index, turret] (switches)                  "crewAll", "all" / "need" (no passengers) / "none", refresh <BOOL>
 *   "crew" only puts the crew of the record into the picture         "cargo", kind, class, by how much
 *   "record", <HASHMAP>
 *   "dress", seat [class, role, index, turret] opens the ACE Arsenal for who sits there
 *   "gear", seat [role, index, turret], loadout       "gearCopy", seat [class, role, index, turret], [seat [role, index, turret], ...] who wears the same then
 *   "gearNone", [seat, ...]: as their class comes
 */
params ["_what", "_a", "_b", "_c"];
if (isNil "axr_veh_s") exitWith {};
private _s = axr_veh_s;
private _record = _s get "record";
private _v = _s get "preview";
private _fnc_crew = {
    // units of the copy; in multiplayer the others would see them, so the list alone shows the crew
    if (isMultiplayer && {!is3DEN}) exitWith {};
    private _seats = _record get "crew";
    private _gear = _record getOrDefault ["gear", []];
    // the editor simulates nobody: the pose the game would give them. In a mission it does so itself (axr_veh_fnc_tick)
    private _fnc_sit = {
        params ["_unit", "_seat"];
        if (!is3DEN) exitWith {};
        _seat params ["", "_role", "_index", "_path"];
        private _cfg = configOf _v;
        // with a hatch over the head the other pose, else they stick through it
        private _in = _v isKindOf "Tank" || {_v isKindOf "Wheeled_APC_F"};
        private _fnc_pose = {
            params ["_from", "_name"];
            private _inside = getText (_from >> (_name + "InAction"));
            [getText (_from >> (_name + "Action")), _inside] select (_inside != "" && {_in || {getNumber (_from >> ("forceHide" + _name)) == 1}})
        };
        private _action = switch (true) do {
            case (_role == "driver"): {[_cfg, "driver"] call _fnc_pose};
            case (_path isNotEqualTo []): {[[_v, _path] call BIS_fnc_turretConfig, "gunner"] call _fnc_pose};
            default {private _all = getArray (_cfg >> "cargoAction"); _all param [_index min (count _all - 1), ""]};
        };
        private _move = getText (configFile >> "CfgMovesMaleSdr" >> "ManActions" >> _action);
        if (_move == "") then {_move = getText (configFile >> "CfgMovesBasic" >> "ManActions" >> _action)};
        if (_move == "") then {_move = _action};
        private _n = count _move - 9;
        if (_n > 0 && {(toLowerANSI (_move select [_n])) == "_settlein"} && {isClass (configFile >> "CfgMovesMaleSdr" >> "States" >> (_move select [0, _n]))}) then {_move = _move select [0, _n]};
        if (_move != "") then {_unit switchMove _move};
    };
    {
        _x params ["_unit", "_role", "_index", "_path"];
        private _seat = [typeOf _unit, toLowerANSI _role, _index, _path];
        if !(_seat in _seats) then {_v deleteVehicleCrew _unit} else {
            private _loadout = ["get", _gear, _seat select [1, 3]] call axr_veh_fnc_gear;
            if (_loadout isNotEqualTo (_unit getVariable ["axr_veh_worn", []])) then {
                ["wear", _unit, _loadout] call axr_veh_fnc_gear;
                _unit setVariable ["axr_veh_worn", _loadout];
                [_unit, _seat] call _fnc_sit;
            };
        };
    } forEach fullCrew _v;
    private _in = (fullCrew _v) apply {[typeOf (_x select 0), toLowerANSI (_x select 1), _x select 2, _x select 3]};
    {
        if !(_x in _in) then {
            private _unit = createAgent [_x select 0, [0, 0, 0], [], 0, "NONE"];
            _unit allowDamage false;
            _unit setBehaviour "CARELESS";
            private _loadout = ["get", _gear, _x select [1, 3]] call axr_veh_fnc_gear;
            if (_loadout isNotEqualTo []) then {
                ["wear", _unit, _loadout] call axr_veh_fnc_gear;
                _unit setVariable ["axr_veh_worn", _loadout];
            };
            [_unit, _v, _x] call axr_veh_fnc_crew;
            if (isNull objectParent _unit) then {deleteVehicle _unit};
            if (!isNull _unit) then {[_unit, _x] call _fnc_sit};
        };
    } forEach _seats;
};
private _fnc_unit = {
    private _info = [typeOf _v] call axr_veh_fnc_info;
    [_info get "crew", _info get "cargoCrew"] select (_this == "cargo")
};
switch (_what) do {
    case "class": {
        if (_a == typeOf _v) exitWith {};
        private _why = if ((_s get "mode") == "mission" || {_a == typeOf (_s get "target")}) then {""} else {[_s get "target"] call axr_veh_fnc_loaded};
        if (_why != "") exitWith {
            [localize _why] call axr_veh_fnc_message;
            ["fillLeft"] call axr_veh_fnc_later;
        };
        private _edits = _s get "edits";
        _edits set [toLowerANSI typeOf _v, _record];
        // the next vehicle is manned as this one: every seat, only who drives and shoots, nobody
        private _sit = _record get "crew";
        _s set ["manned", switch (true) do {
            case (_sit findIf {(_x select 1) != "cargo"} < 0): {"none"};
            case (_sit findIf {(_x select 1) == "cargo"} >= 0 && {count _sit >= count ([_v] call axr_veh_fnc_seats)}): {"all"};
            default {"need"};
        }];
        private _new = !((toLowerANSI _a) in _edits);
        [_a, _edits getOrDefault [toLowerANSI _a, createHashMap]] call axr_veh_fnc_spawn;
        // who was dressed here keeps that in another vehicle, if it has the seat; so does who is of the same class there: as in the vehicle before, else as at the start
        if (_new) then {
            private _start = _s get "start";
            private _now = _s get "record";
            private _dressed = _s getOrDefault ["dressed", []];
            private _is = ([_s get "preview"] call axr_veh_fnc_seats) apply {_x select [0, 3]};
            private _gear = _dressed select {(_x select 0) in _is};
            {
                private _seat = _x select [1, 3];
                private _from = [_start, _record] select (_x in (_record get "crew"));
                private _worn = ["get", _from getOrDefault ["gear", []], _seat] call axr_veh_fnc_gear;
                if (_worn isNotEqualTo [] && {_x in (_from get "crew")} && {(["get", _gear, _seat] call axr_veh_fnc_gear) isEqualTo []}) then {_gear pushBack [_seat, _worn]};
            } forEach (_now get "crew");
            if (_gear isNotEqualTo []) then {
                _now set ["gear", +_gear];
                ["crew"] call axr_veh_fnc_pick;
            };
        };
        _s set ["open", 0];
        ["fillLeft"] call axr_veh_fnc_later;
        ["fillRight"] call axr_veh_fnc_later;
    };
    case "record": {
        [_a get "class", _a] call axr_veh_fnc_spawn;
        _s set ["open", 0];
        [((((call axr_veh_fnc_index) get "row") get toLowerANSI (_a get "class")) select 1)] call axr_veh_fnc_fillLeft;
        ["fillRight"] call axr_veh_fnc_later;
    };
    case "paint": {
        _record set ["paint", _a];
        [_v, [_a, 1], false, false] call BIS_fnc_initVehicle;
        _record set ["textures", getObjectTextures _v];
        ["fillRight"] call axr_veh_fnc_later;
    };
    case "part": {
        private _parts = _record get "parts";
        private _i = _parts findIf {(_x select 0) == _a};
        if (_i < 0) exitWith {};
        private _state = [1, 0] select ((_parts select _i select 1) > 0.5);
        [_v, false, [false, _a, _state], false] call BIS_fnc_initVehicle;
        // one part can switch others (config "onPhaseChanged", "forceAnimate"): take what the vehicle says for all but this one
        private _now = ([_v] call axr_veh_fnc_read) get "parts";
        {if ((_x select 0) == _a) then {_x set [1, _state]}} forEach _now;
        _record set ["parts", _now];
        ["fillRight"] call axr_veh_fnc_later;
    };
    case "pylon": {
        [_v, _a + 1, _b, _c] call axr_veh_fnc_pylon;
        _record set ["pylons", ([_v] call axr_veh_fnc_read) get "pylons"];
        ["fillRight"] call axr_veh_fnc_later;
    };
    case "preset": {
        {[_v, _forEachIndex + 1, _a param [_forEachIndex, ""], _x select 1] call axr_veh_fnc_pylon} forEach (_record get "pylons");
        _record set ["pylons", ([_v] call axr_veh_fnc_read) get "pylons"];
        ["fillRight"] call axr_veh_fnc_later;
    };
    case "crew": {call _fnc_crew};
    case "dress": {["open", _a] call axr_veh_fnc_dress};
    case "gear": {
        _record set ["gear", ((_record getOrDefault ["gear", []]) select {(_x select 0) isNotEqualTo _a}) + [[_a, _b]]];
        _s set ["dressed", ((_s getOrDefault ["dressed", []]) select {(_x select 0) isNotEqualTo _a}) + [[_a, _b]]];
        _s set ["equipOf", _a];
        call _fnc_crew;
        ["fillRight"] call axr_veh_fnc_later;
    };
    case "gearCopy": {
        private _loadout = ["get", _record getOrDefault ["gear", []], _a select [1, 3]] call axr_veh_fnc_gear;
        // wears what the class comes with: that, whoever gets it
        if (_loadout isEqualTo []) then {_loadout = getUnitLoadout (_a select 0)};
        if !(["valid", _loadout] call axr_veh_fnc_gear) exitWith {};
        private _new = _b apply {[_x, +_loadout]};
        {
            _x params ["_in", "_key"];
            _in set [_key, ((_in getOrDefault [_key, []]) select {!((_x select 0) in _b)}) + +_new];
        } forEach [[_record, "gear"], [_s, "dressed"]];
        call _fnc_crew;
        ["fillRight"] call axr_veh_fnc_later;
    };
    case "gearNone": {
        {
            _x params ["_in", "_key"];
            _in set [_key, (_in getOrDefault [_key, []]) select {!((_x select 0) in _a)}];
        } forEach [[_record, "gear"], [_s, "dressed"]];
        call _fnc_crew;
        ["fillRight"] call axr_veh_fnc_later;
    };
    case "seat": {
        private _crew = _record get "crew";
        private _i = _crew findIf {(_x select [1, 3]) isEqualTo (_a select [1, 3])};
        if (_i >= 0) then {_crew deleteAt _i} else {_crew pushBack [(_a select 1) call _fnc_unit, _a select 1, _a select 2, _a select 3]};
        call _fnc_crew;
        ["fillRight"] call axr_veh_fnc_later;
    };
    case "crewAll": {
        private _crew = [];
        if (_a != "none") then {
            private _players = (["players", _s get "target", typeOf _v] call axr_veh_fnc_gear) apply {_x select 0};
            {
                _x params ["_role", "_index", "_path"];
                private _person = _role == "cargo" || {_role == "turret" && {getNumber ([_v, _path] call BIS_fnc_turretConfig >> "isPersonTurret") > 0}};
                // who sits there already stays who they are
                private _seat = [_role, _index, _path];
                private _i = (_record get "crew") findIf {(_x select [1, 3]) isEqualTo _seat};
                if ((_a == "all" || {!_person}) && {!(_seat in _players)}) then {
                    _crew pushBack (if (_i >= 0) then {_record get "crew" select _i} else {[_role call _fnc_unit] + _seat});
                };
            } forEach ([_v] call axr_veh_fnc_seats);
        };
        _record set ["crew", _crew];
        call _fnc_crew;
        if (isNil "_b" || {_b}) then {["fillRight"] call axr_veh_fnc_later};
    };
    case "cargo": {
        ((_record get "cargo") select _a) params ["_classes", "_amounts"];
        private _i = _classes findIf {_x == _b};
        if (_i < 0) then {
            if (_c <= 0) exitWith {};
            _classes pushBack _b;
            _amounts pushBack (_c min 9999);
        } else {
            private _amount = 0 max ((_amounts select _i) + _c) min 9999;
            if (_amount > 0) then {_amounts set [_i, _amount]} else {
                _classes deleteAt _i;
                _amounts deleteAt _i;
            };
        };
    };
};
