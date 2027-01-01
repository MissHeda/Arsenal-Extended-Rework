/*
 * axr_veh_fnc_spawn - the copy in the picture: another class takes the place of the old one. It exists only on this computer.
 * Arguments: 0: class <STRING>  1: record to put on <HASHMAP> (default empty: as from the factory, manned like the one before)
 */
params ["_class", ["_record", createHashMap]];
private _s = axr_veh_s;
private _old = _s get "preview";
private _manned = _s getOrDefault ["manned", "none"];
if (!isNull _old) then {
    {_old deleteVehicleCrew _x} forEach crew _old;
    deleteVehicle _old;
};
private _new = _class createVehicleLocal [0, 0, 0];
_new setVariable ["bis_fnc_arsenal_isGarageCenter", true];   // no paint by chance (BIS_fnc_initVehicle)
_new setVariable ["BIS_enableRandomization", false];
_new allowDamage false;
_new enableSimulation false;
_s set ["preview", _new];
if ((_s get "mode") == "mission") then {
    [_new] call axr_fnc_garagePlace;
} else {
    _new setDir (_s get "dir");
    _new setPosASL (_s get "pos");
    _new setVectorUp (_s get "up");
};
// only a simulated vehicle has a crew that moves. It hangs on an object nobody sees: no physics, so it does not sink into its springs, slide or fall
deleteVehicle (_s getOrDefault ["anchor", objNull]);
if (!is3DEN && {!isMultiplayer}) then {   // in multiplayer the copy has no crew (axr_veh_fnc_pick)
    private _place = getPosASL _new;
    // a small thing the game moves by itself: hanging on a dead object the crew would only be moved twice a second
    private _anchor = "Land_Can_V1_F" createVehicleLocal [0, 0, 0];
    _anchor hideObject true;
    _anchor allowDamage false;
    _anchor setPosASL _place;
    _anchor setVectorDirAndUp [vectorDir _new, vectorUp _new];
    _s set ["anchor", _anchor];
    _s set ["place", [getPosASL _anchor, vectorDir _anchor, vectorUp _anchor]];
    // attachTo counts from the middle of the model: the second time with the difference
    _new attachTo [_anchor, [0, 0, 0]];
    _new attachTo [_anchor, _anchor vectorWorldToModel (_place vectorDiff getPosASL _new)];
    _new enableSimulation true;
};
if (_record isEqualTo createHashMap) then {
    _record = [_new] call axr_veh_fnc_read;
    _s set ["record", _record];
    if (_manned != "none") then {["crewAll", _manned, false] call axr_veh_fnc_pick};
} else {
    _record = +_record;
    _s set ["record", _record];
    [_new, _record, ["parts", "paint", "pylons"]] call axr_veh_fnc_write;
    ["crew"] call axr_veh_fnc_pick;
};
// the camera keeps its angle, distance and height grow with the vehicle
(boundingBoxReal _new) params ["_low", "_high"];
private _size = _low distance _high;
private _cam = _s get "cam";
private _before = _s getOrDefault ["size", 0];
_cam set [0, [_size * 1.25, (_cam select 0) * _size / (_before max 0.1)] select (_before > 0)];
_cam set [3, (_low vectorAdd _high) vectorMultiply 0.5];
_s set ["size", _size];
