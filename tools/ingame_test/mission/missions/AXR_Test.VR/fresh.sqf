// Phase fresh, in ACE's own test mission: back in the garage the vehicle stands there as chosen, from wherever it was driven (Mia 2026-12-26)
private _fnc_until = {
    params ["_code", ["_max", 40]];
    private _t = diag_tickTime;
    waitUntil {uiSleep 0.05; (call _code) || {diag_tickTime - _t > _max}};
    call _code
};
private _fnc_ace = {!isNull (call axrtest_display) && {!isNull (axr_ars getOrDefault ["display", displayNull])}};
private _fnc_center = {missionNamespace getVariable ["BIS_fnc_garage_center", objNull]};
private _fnc_screen = {uiNamespace getVariable ["BIS_fnc_arsenal_display", displayNull]};
private _fnc_garage = {!axr_garageBusy && {!isNull (uiNamespace getVariable ["BIS_fnc_arsenal_cam", objNull])} && {!isNull (call _fnc_screen)} && {(missionNamespace getVariable ["BIS_fnc_arsenal_center", player]) isNotEqualTo player}};
private _fnc_list = {   // the list of the garage whose rows carry one of these words
    params ["_words"];
    private _g = call _fnc_screen;
    private _found = controlNull;
    {if (ctrlIDC _x >= 960 && {ctrlIDC _x < 990} && {isNull _found} && {lbSize _x > 0} && {(_x lbData 0) in _words}) then {_found = _x}} forEach allControls _g;
    _found
};
private _fnc_seats = {private _s = (fullCrew _this) apply {[toLower (_x select 1), _x select 2, _x select 3]}; _s sort true; str _s};
private _fnc_ticks = {private _l = [["Driver", "Turret", "Cargo"]] call _fnc_list; private _r = []; for "_i" from 0 to lbSize _l - 1 do {_r pushBack (_l lbPicture _i)}; _r};
private _fnc_soldiers = {private _all = allUnits + agents apply {if (_x isEqualType teamMemberNull) then {agent _x} else {_x}}; _all = _all arrayIntersect _all; {!isNull _x && {_x isKindOf "CAManBase"}} count _all};
private _fnc_vehicles = {{!(_x isKindOf "CAManBase") && {!((typeOf _x) select [0, 5] == "Land_")}} count (allMissionObjects "AllVehicles")};
[[_fnc_ace] call _fnc_until, "ACE's Arsenal opens by itself"] call axrtest_check;
sleep 1;
private _start = getPosASL player;
private _groups0 = count allGroups;
private _soldiers0 = call _fnc_soldiers;
private _deaths = 0;
axrtest_deaths = 0;
player addEventHandler ["Killed", {axrtest_deaths = axrtest_deaths + 1}];
isNil {call axr_fnc_garageOpen};
[[_fnc_garage, 90] call _fnc_until, "the garage opens"] call axrtest_check;
sleep 1;
private _shot = 130;
// name, tab, part of the model, seats to fill (-1 all), what happens outside, way back
{
    _x params ["_name", "_tab", "_part", "_fill", "_out", "_way"];
    private _g = call _fnc_screen;
    private _list = _g displayCtrl (960 + _tab);
    private _i = -1;
    for "_n" from 0 to lbSize _list - 1 do {if (_i < 0 && {_part in toLower (_list lbData _n)}) then {_i = _n}};
    if (_i < 0) then {_i = 0};
    isNil {with uiNamespace do {["TabSelectLeft", [_g, _tab]] call BIS_fnc_garage}};
    sleep 0.2;
    _list lbSetCurSel -1;
    _list lbSetCurSel _i;
    sleep 0.8;
    private _v = missionNamespace getVariable ["BIS_fnc_arsenal_center", objNull];
    // the crew as clicked: every seat once more or less than now
    private _seats = [["Driver", "Turret", "Cargo"]] call _fnc_list;
    private _drone = getNumber (configOf _v >> "isUAV") > 0;   // its crew is no soldier and comes with it
    if (!_drone) then {{if (!isPlayer _x) then {_v deleteVehicleCrew _x}} forEach crew _v};
    sleep 0.2;
    isNil {with uiNamespace do {["SetCrewStatus", [_g]] call BIS_fnc_garage}};
    private _n = if (_drone) then {0} else {if (_fill < 0) then {lbSize _seats} else {_fill min lbSize _seats}};
    if (_drone) then {format ["fresh %1: drone %2 crew %3 seats listed %4", _name, typeOf _v, _v call _fnc_seats, lbSize _seats] call axrtest_log};
    for "_s" from 0 to _n - 1 do {_seats lbSetCurSel _s; sleep 0.03};
    // another paint and the first attachment
    private _paints = [configProperties [configOf _v >> "textureSources", "isClass _x && {getText (_x >> 'displayName') != ''}", true] apply {configName _x}] call _fnc_list;
    if (lbSize _paints > 1) then {_paints lbSetCurSel ((lbCurSel _paints + 1) % lbSize _paints)};
    private _parts = [configProperties [configOf _v >> "animationSources", "isClass _x && {getText (_x >> 'displayName') != ''}", true] apply {configName _x}] call _fnc_list;
    if (lbSize _parts > 0) then {_parts lbSetCurSel 0};
    sleep 0.8;
    private _ammo = magazinesAllTurrets _v apply {_x select [0, 3]};
    private _wantSeats = _v call _fnc_seats;
    private _wantTicks = call _fnc_ticks;
    private _want = [typeOf _v, getObjectTextures _v apply {toLower _x}, _v call BIS_fnc_getVehicleCustomization];
    private _dir = getDir _v;
    private _slid = (_v distance2D axr_garagePos) max 0.5;   // a boat slides a little on land, also the garage's own
    format ["fresh %1: the garage's own stands %2 m from its place, velocity %3", _name, _v distance2D axr_garagePos, velocity _v] call axrtest_log;
    private _crewN = count crew _v;
    // out: TRY where a seat is free
    private _try = _fill >= 0;
    isNil {with uiNamespace do {[["buttonOK", "buttonTry"] select _try, [_g]] call BIS_fnc_garage}};
    if (_try) then {[{!isNull objectParent player}, 10] call _fnc_until};
    sleep 0.5;
    [!_try || {objectParent player isEqualTo _v}, _name + ": TRY puts the player in"] call axrtest_check;
    _v engineOn true;
    _v setFuel 0.3;
    _v setVehicleAmmo 0.2;
    _v setPilotLight true;
    switch (_out) do {
        case "fly": {_v setPosATL [(getPosATL _v select 0) + 400, getPosATL _v select 1, 300]; _v setVelocity [60, 0, 0]};
        case "drive": {_v setPosATL [(getPosATL _v select 0) + 60, getPosATL _v select 1, 0.5]; _v setVelocityModelSpace [0, 10, 0]};
        case "wreck": {_v allowDamage true; _v setDamage 1};
        case "crew": {   // one dead in the seat, one out and dead, one out
            private _c = (crew _v) select {!isPlayer _x};
            if (count _c > 0) then {(_c select 0) setDamage 1};
            if (count _c > 1) then {moveOut (_c select 1); (_c select 1) setDamage 1};
            if (count _c > 2) then {moveOut (_c select 2)};
        };
    };
    sleep 1;
    if (_way == "garage") then {
        isNil {call axr_fnc_garageOpen};
    } else {   // garage, Arsenal, garage
        isNil {call axr_fnc_garageOpen};
        [_fnc_garage] call _fnc_until;
        sleep 0.3;
        isNil {[call _fnc_screen] call axr_fnc_garageBack};
        [[_fnc_ace] call _fnc_until, _name + ": in the Arsenal"] call axrtest_check;
        sleep 0.4;
        isNil {call axr_fnc_garageOpen};
    };
    [[_fnc_garage] call _fnc_until, _name + ": back in the garage"] call axrtest_check;
    sleep 1;
    private _new = missionNamespace getVariable ["BIS_fnc_arsenal_center", objNull];
    private _is = [typeOf _new, getObjectTextures _new apply {toLower _x}, _new call BIS_fnc_getVehicleCustomization];
    [_new isNotEqualTo _v && {isNull _v} && {alive _new}, _name + ": a new vehicle, the old one is gone"] call axrtest_check;
    [_is isEqualTo _want, _name + ": class, paint, attachments as chosen", str [_want, _is]] call axrtest_check;
    [(_new distance2D axr_garagePos) < 1.5 * _slid + 0.5 && {((getPosATL _new) select 2) < 4} && {abs (((getDir _new - _dir + 540) % 360) - 180) < 3} && {vectorMagnitude velocity _new < 0.5}, _name + ": at its place, still", str [getPosATL _new, axr_garagePos, getDir _new, _dir, velocity _new]] call axrtest_check;
    [!isEngineOn _new && {!isLightOn _new} && {fuel _new > 0.99} && {damage _new == 0} && {(magazinesAllTurrets _new apply {_x select [0, 3]}) isEqualTo _ammo}, _name + ": engine and light off, full, undamaged", str [isEngineOn _new, isLightOn _new, fuel _new, damage _new]] call axrtest_check;
    [(_new call _fnc_seats) isEqualTo _wantSeats && {crew _new findIf {!alive _x} < 0}, _name + ": crew in its seats", str [_wantSeats, _new call _fnc_seats]] call axrtest_check;
    [(call _fnc_ticks) isEqualTo _wantTicks, _name + ": the garage shows them ticked", str [count _wantTicks]] call axrtest_check;
    [isNull objectParent player && {alive player} && {axrtest_deaths == 0} && {damage player == 0} && {(getPosASL player) distance _start < 0.5}, _name + ": the player unhurt at the start", str [getPosASL player, damage player]] call axrtest_check;
    [call _fnc_vehicles == 1 && {call _fnc_soldiers == _soldiers0 + _crewN}, _name + ": nothing left over outside", str [call _fnc_vehicles, _soldiers0, _crewN, call _fnc_soldiers]] call axrtest_check;
    if (_shot < 134) then {(format ["%1_fr_%2", _shot, _name]) call axrtest_shot};
    _shot = _shot + 1;
} forEach [
    ["helicopter", 2, "heli_transport_01", 3, "fly", "garage"],
    ["tank, full crew", 1, "mbt_01", -1, "crew", "garage"],
    ["jet", 3, "plane", 0, "fly", "arsenal"],
    ["boat", 4, "boat_armed", 1, "drive", "garage"],
    ["car, wreck", 0, "mrap_01", 1, "wreck", "garage"],
    ["car, empty", 0, "offroad", 0, "drive", "arsenal"],
    ["drone, small", 2, "uav", -1, "fly", "garage"],
    ["drone, plane", 3, "uav", -1, "fly", "arsenal"],
    ["drone, car", 0, "ugv", -1, "wreck", "garage"]
];
// ten times back and forth
for "_i" from 1 to 10 do {
    isNil {[call _fnc_screen] call axr_fnc_garageBack};
    [_fnc_ace] call _fnc_until;
    sleep 0.2;
    isNil {call axr_fnc_garageOpen};
    [_fnc_garage] call _fnc_until;
    sleep 0.2;
};
[call _fnc_garage && {call _fnc_vehicles == 1} && {call _fnc_soldiers == _soldiers0 + count crew (call _fnc_center)}, "ten times back and forth: nothing left over", str [call _fnc_vehicles, _soldiers0, call _fnc_soldiers]] call axrtest_check;
isNil {[call _fnc_screen] call axr_fnc_garageBack};
[_fnc_ace] call _fnc_until;
sleep 0.5;
private _more = allGroups select {units _x isEqualTo []};   // the last vehicle is a drone: its own crew stands beside the ones of the mission
[count _more == 0 && {count allGroups <= _groups0 + 1}, "no groups left over", str [_groups0, count allGroups, _more, allGroups apply {count units _x}]] call axrtest_check;
