/*
 * axr_fnc_garageFresh - the vehicle of the garage anew at its place, as it was chosen there (axr_fnc_garageNote): engine off, full, undamaged, its
 * crew back in their seats (Mia 2026-12-26). The one that was driven goes, with its crew wherever they are; the player gets out
 * first and stands at the start. Takes a few frames.
 * Arguments: 0: what comes then <CODE>  1: only the vehicle <BOOL> (default false, axr_fnc_targetWatch): a player on foot stays where they
 *               are, one in the wreck stands beside the place of the vehicle
 *            2: only away with it <BOOL> (default false): the window opens, the vehicle comes back when it closes
 */
params [["_then", {}, [{}]], ["_stay", false, [false]], ["_away", false, [false]]];
[] call axr_fnc_drone;
axr_droneOut = false;
if (!_stay || {!isNull objectParent player}) then {
    if (!isNull objectParent player) then {moveOut player};
    // also on foot: thrown out of a wreck the player stands where the new vehicle comes
    player setVelocity [0, 0, 0];
    if (_stay) then {
        player setDir 0;
        player setPosATL (axr_garagePos vectorAdd [-15, 0, 0]);
    } else {
        player setDir (axr_garageStart select 1);
        player setPosASL (axr_garageStart select 0);
    };
};
[{isNull objectParent player}, {
    params ["_then", "_away"];
    private _note = missionNamespace getVariable ["axr_garageCar", createHashMap];
    private _old = missionNamespace getVariable ["BIS_fnc_garage_center", objNull];
    if (count _note == 0) exitWith {   // nothing chosen yet: the empty object that marks the place
        if (isNull _old) then {
            BIS_fnc_garage_center = createVehicle ["Land_HelipadEmpty_F", axr_garagePos, [], 0, "CAN_COLLIDE"];
            BIS_fnc_garage_center setPos axr_garagePos;
            BIS_fnc_garage_center enableSimulation false;
        };
        call _then;
    };
    private _groups = +(_note get "groups");
    {
        if (!isPlayer _x) then {
            _groups pushBackUnique group _x;
            if (isNull objectParent _x) then {deleteVehicle _x} else {(objectParent _x) deleteVehicleCrew _x};
        };
    } forEach (crew _old + (_note get "units"));
    deleteVehicle _old;
    [{isNull (_this select 1)}, {
        params ["_then", "", "_groups", "_away"];
        {if (!isNull _x && {units _x isEqualTo []}) then {deleteGroup _x}} forEach (_groups + axr_garageOwn);
        axr_garageOwn = (_groups + axr_garageOwn) select {!isNull _x};
        if (_away) exitWith {
            BIS_fnc_garage_center = createVehicle ["Land_HelipadEmpty_F", axr_garagePos, [], 0, "CAN_COLLIDE"];
            BIS_fnc_garage_center setPos axr_garagePos;
            BIS_fnc_garage_center enableSimulation false;
            call _then;
        };
        private _note = axr_garageCar;
        private _class = _note get "class";
        private _new = _class createVehicleLocal axr_garagePos;   // as the garage does it
        _new allowDamage false;
        private _record = _note get "record";
        _new setVariable ["bis_fnc_arsenal_isGarageCenter", true];   // no paint by chance
        [_new, _record] call axr_veh_fnc_write;
        if (_new isKindOf "C_Kart_01_F") then {[_new] call BIS_fnc_initVehicleKart};
        _new setVehicleTIPars [0.5, 0.5, 0.5];
        [_new] call axr_fnc_garagePlace;   // with its attachments
        private _units = [];
        if (getNumber (configFile >> "CfgVehicles" >> _class >> "isUAV") > 0) then {
            createVehicleCrew _new;
            _units = crew _new;
        } else {
            {
                _x params ["_type", "_role", "_seat", "_turret"];
                private _unit = createAgent [_type, axr_garagePos, [], 0, "NONE"];
                _units pushBack _unit;
                private _loadout = ["get", _record getOrDefault ["gear", []], [_role, _seat, _turret]] call axr_veh_fnc_gear;
                if (_loadout isNotEqualTo []) then {["wear", _unit, _loadout] call axr_veh_fnc_gear};
                _unit call BIS_fnc_VRHitpart;
                _unit setBehaviour "CARELESS";
                switch (true) do {
                    case (_role == "driver"): {_unit moveInDriver _new};
                    case (_turret isNotEqualTo []): {_unit moveInTurret [_new, _turret]};
                    default {_unit moveInCargo [_new, _seat]};
                };
            } forEach (_record get "crew");
        };
        _new engineOn false;
        _new setPilotLight false;
        _new setCollisionLight false;
        _note set ["units", _units];
        _note set ["groups", (_units apply {group _x}) select {!isNull _x}];
        {axr_garageOwn pushBackUnique _x} forEach (_note get "groups");
        BIS_fnc_garage_center = _new;
        call _then;
    }, [_then, _old, _groups, _away]] call CBA_fnc_waitUntilAndExecute;
}, [_then, _away]] call CBA_fnc_waitUntilAndExecute;
