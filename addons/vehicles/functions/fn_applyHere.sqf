/*
 * axr_veh_fnc_applyHere - axr_veh_fnc_apply on the machine that does it. What others did to the vehicle while the window was open stays.
 * The same class: only what was changed, on the vehicle itself. Another class: a new vehicle takes its place, name, fuel, lock, crew group and its
 * Vehicle Arsenal. Its own crew is replaced, passengers get out and in again as far as there is room.
 * Arguments: 0: vehicle <OBJECT>  1: record before <HASHMAP>  2: record now <HASHMAP>
 *            3: who is told when it does not work <NUMBER> (owner, default: this machine)
 */
params ["_vehicle", "_start", "_record", ["_owner", clientOwner]];
if (!alive _vehicle) exitWith {["axr_veh_say", ["STR_axr_veh_gone"], _owner] call CBA_fnc_ownerEvent};
private _crew = _record get "crew";
private _gear = _record getOrDefault ["gear", []];
// a seat with what its unit wears behind it
private _fnc_worn = {_this apply {_x + [["get", _gear, _x select [1, 3]] call axr_veh_fnc_gear]}};
private _group = group effectiveCommander _vehicle;
private _fnc_man = {
    params ["_vehicle", "_seats", "_group"];
    if (_seats isEqualTo []) exitWith {};
    // units are made in a group of this machine; into the group of another one they go when they sit
    private _own = _group;
    if (isNull _group || {!local _group}) then {
        private _side = if (isNull _group) then {[east, west, independent, civilian] select ((getNumber (configOf _vehicle >> "side") max 0) min 3)} else {side _group};
        _own = createGroup [_side, true];
    };
    private _units = _seats apply {
        private _unit = _own createUnit [_x select 0, [0, 0, 0], [], 0, "NONE"];
        [_unit] joinSilent _own;   // a class of another side
        if ((_x param [4, []]) isNotEqualTo []) then {["wear", _unit, _x select 4] call axr_veh_fnc_gear};
        [_unit, _vehicle, _x] call axr_veh_fnc_crew;
        _unit
    };
    [{
        params ["_units", "_vehicle", "_group", "_own"];
        {if (isNull objectParent _x) then {deleteVehicle _x}} forEach _units;
        _units = _units select {!isNull _x};
        if (!isNull _group && {_group != _own}) then {_units joinSilent _group};
        ["axr_veh_editable", [_vehicle, _units]] call CBA_fnc_serverEvent;
    }, [_units, _vehicle, _group, _own], 1] call CBA_fnc_waitAndExecute;
};
if (typeOf _vehicle == (_record get "class")) exitWith {
    private _what = [];
    if ((_record get "paint") != (_start get "paint") || {(_record get "textures") isNotEqualTo (_start get "textures")}) then {_what pushBack "paint"};
    {if ((_record get _x) isNotEqualTo (_start get _x)) then {_what pushBack _x}} forEach ["parts", "pylons", "cargo"];
    if (_what isNotEqualTo []) then {["axr_veh_write", [_vehicle, _record, _what, _start], _vehicle] call CBA_fnc_targetEvent};
    private _gone = (_start get "crew") - _crew;
    private _more = (_crew - (_start get "crew")) call _fnc_worn;
    // who stays and wears something else now: only them, the others keep what they have used up since
    private _was = _start getOrDefault ["gear", []];
    {
        _x params ["_unit", "_role", "_index", "_path"];
        private _seat = [toLowerANSI _role, _index, _path];
        if (!isPlayer _unit && {alive _unit} && {!(([typeOf _unit] + _seat) in _gone)}) then {
            private _loadout = ["get", _gear, _seat] call axr_veh_fnc_gear;
            if (_loadout isNotEqualTo (["get", _was, _seat] call axr_veh_fnc_gear)) then {["axr_veh_wear", [_unit, _loadout], _unit] call CBA_fnc_targetEvent};
        };
    } forEach fullCrew _vehicle;
    {
        _x params ["_unit", "_role", "_index", "_path"];
        if (!isPlayer _unit && {[typeOf _unit, toLowerANSI _role, _index, _path] in _gone}) then {_vehicle deleteVehicleCrew _unit};
    } forEach fullCrew _vehicle;
    [{
        params ["_vehicle", "_more", "_group", "_fnc_man"];
        private _taken = (fullCrew _vehicle) apply {[toLowerANSI (_x select 1), _x select 2, _x select 3]};
        [_vehicle, _more select {!((_x select [1, 3]) in _taken)}, _group] call _fnc_man;
    }, [_vehicle, _more, _group, _fnc_man]] call CBA_fnc_execNextFrame;
};

private _why = [_vehicle, _record get "class"] call axr_veh_fnc_loaded;
if (_why != "") exitWith {["axr_veh_say", [_why], _owner] call CBA_fnc_ownerEvent};
private _passengers = (fullCrew _vehicle) select {(_x select 1) == "cargo" || {_x select 4} || {group (_x select 0) != _group}} apply {
    // with the seat they have, if it is one for passengers: the same one in the new vehicle, before anybody new is made
    private _seat = [toLowerANSI (_x select 1), _x select 2, _x select 3];
    [_x select 0, [_seat, []] select (["needed", _vehicle, _seat] call axr_veh_fnc_gear)]
};
private _flies = [_vehicle] call axr_veh_flies;
private _keep = [getPosASL _vehicle, vectorDir _vehicle, vectorUp _vehicle, vehicleVarName _vehicle, fuel _vehicle, locked _vehicle, _flies, _start getOrDefault ["speed", velocity _vehicle], isEngineOn _vehicle, _vehicle getVariable "axr_veh_filter"];
private _empty = !isNull _group && {local _group} && {isGroupDeletedWhenEmpty _group};
if (_empty) then {_group deleteGroupWhenEmpty false};
private _stay = _passengers apply {_x select 0};
{["axr_veh_out", [_x], _x] call CBA_fnc_targetEvent} forEach _stay;
{if !(_x in _stay) then {_vehicle deleteVehicleCrew _x}} forEach crew _vehicle;
private _fnc_new = {
    params ["_vehicle", "_keep", "_record", "_group", "_empty", "_passengers", "_fnc_man", "", "_start"];
    _keep params ["_pos", "_dir", "_up", "_name", "_fuel", "_lock", "_flies", "_speed", "_engine", "_filter"];
    private _new = createVehicle [_record get "class", ASLToAGL _pos, [], 0, ["CAN_COLLIDE", "FLY"] select _flies];
    _new setVariable ["BIS_enableRandomization", false, true];
    _new setVectorDirAndUp [_dir, _up];
    _new setPosASL (_pos vectorAdd [0, 0, 0.1]);
    [_new, _record] call axr_veh_fnc_write;
    _new setFuel _fuel;
    _new lock _lock;
    if (_name != "") then {["axr_veh_name", [_new, _name], _name] call CBA_fnc_globalEventJIP};
    ["axr_veh_editable", [_new, []]] call CBA_fnc_serverEvent;
    private _gear = _record getOrDefault ["gear", []];
    private _seats = (_record get "crew") apply {_x + [["get", _gear, _x select [1, 3]] call axr_veh_fnc_gear]};
    private _first = _seats select {["needed", _new, _x select [1, 3]] call axr_veh_fnc_gear};
    [_new, _first, _group] call _fnc_man;
    if (_flies) then {
        _new engineOn true;
        _new setVelocity _speed;
        // the game takes it away again while the new pilot sits down
        [{
            params ["_new", "_speed"];
            if (alive _new && {local _new}) then {_new setVelocity _speed};
        }, [_new, _speed], 0.1] call CBA_fnc_waitAndExecute;
    } else {
        if (_engine && {_first isNotEqualTo []}) then {_new engineOn true};
    };
    if (_empty) then {[{if (!isNull _this) then {_this deleteGroupWhenEmpty true}}, _group, 12] call CBA_fnc_waitAndExecute};
    if (!isNil "_filter") then {[_new, _filter] call axr_veh_fnc_initBox};
    _passengers = _passengers select {alive (_x select 0)};
    {
        _x params ["_unit", "_seat"];
        // what was chosen for the seat in the window; else they keep what they have
        private _loadout = ["get", _gear, _seat] call axr_veh_fnc_gear;
        if (!isPlayer _unit && {_loadout isNotEqualTo []} && {_loadout isNotEqualTo (["get", _start getOrDefault ["gear", []], _seat] call axr_veh_fnc_gear)}) then {
            ["axr_veh_wear", [_unit, _loadout], _unit] call CBA_fnc_targetEvent;
        };
        ["axr_veh_in", [_unit, _new, _seat], _unit] call CBA_fnc_targetEvent;
    } forEach _passengers;
    // new passengers only where nobody of the old ones sits: when those are in, at the latest after 6 s
    private _rest = [_new, _seats - _first, _group, _fnc_man, _passengers apply {_x select 0}];
    private _fnc_rest = {
        params ["_new", "_seats", "_group", "_fnc_man"];
        if (!alive _new) exitWith {};
        private _taken = (fullCrew _new) apply {[toLowerANSI (_x select 1), _x select 2, _x select 3]};
        [_new, _seats select {!((_x select [1, 3]) in _taken)}, _group] call _fnc_man;
    };
    [{(_this select 4) findIf {alive _x && {objectParent _x != (_this select 0)}} < 0}, _fnc_rest, _rest, 6, _fnc_rest] call CBA_fnc_waitUntilAndExecute;
    ["axr_veh_replaced", [_new, _name]] call CBA_fnc_globalEvent;
};
// first everybody out, then the old one goes; if that takes too long, the new one comes all the same
private _args = [_vehicle, _keep, _record, _group, _empty, _passengers, _fnc_man, _fnc_new, _start];
private _fnc_gone = {
    [_this select 0] call axr_veh_fnc_removeBox;
    deleteVehicle (_this select 0);
    [{isNull (_this select 0)}, _this select 7, _this, 5, _this select 7] call CBA_fnc_waitUntilAndExecute;
};
[{(crew (_this select 0)) isEqualTo []}, _fnc_gone, _args, 3, _fnc_gone] call CBA_fnc_waitUntilAndExecute;
