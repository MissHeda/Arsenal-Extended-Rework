/*
 * axr_fnc_targetWatch - targets of ACE's test mission stand up again (Mia 2026-12-27). ACE brings back only soldiers that are dead, not one
 * lying unconscious (ACE Medical), and no vehicle at all. Every second, while neither Arsenal nor garage is open:
 *  - soldiers: dead for 20 s and still there, gone for 5 s, or unconscious for 10 s: a new one at the old place (ACE's own function)
 *  - target vehicles: destroyed for 10 s, or damaged for 20 s: a new one at the old place
 *  - the vehicle of the garage: a wreck for 10 s is replaced at its place, the player on foot stays where they are
 * Called once by axr_fnc_garageInit.
 */
[{
    axr_targets = [];
    {
        if (_x != player && {!isNil {_x getVariable "origin"}}) then {
            axr_targets pushBack createHashMapFromArray [
                ["man", true], ["object", _x], ["name", vehicleVarName _x], ["class", typeOf _x], ["pos", _x getVariable "origin"], ["group", group _x], ["why", ""], ["since", 0]
            ];
        };
    } forEach allMissionObjects "CAManBase";
    {
        if (((typeOf _x) find "Land_VR_Target_") == 0) then {
            axr_targets pushBack createHashMapFromArray [
                ["man", false], ["object", _x], ["class", typeOf _x], ["pos", getPosASL _x], ["dir", getDir _x], ["why", ""], ["since", 0]
            ];
        };
    } forEach allMissionObjects "";
    axr_wreckSince = -1;
    [{
        if (!isNil "ace_arsenal_camera" || {!isNull (uiNamespace getVariable ["BIS_fnc_arsenal_cam", objNull])} || {axr_garageBusy}) exitWith {};
        {
            private _t = _x;
            private _man = _t get "man";
            if (_man) then {_t set ["object", missionNamespace getVariable [_t get "name", objNull]]};   // ACE's new one has the same name
            private _object = _t get "object";
            private _why = switch (true) do {
                case (isNull _object): {"gone"};
                case (!alive _object): {"dead"};
                case (_man && {_object getVariable ["ACE_isUnconscious", false] || {lifeState _object == "INCAPACITATED"}}): {"down"};
                case (!_man && {damage _object > 0}): {"damaged"};
                default {""};
            };
            if (_why != (_t get "why")) then {
                _t set ["why", _why];
                _t set ["since", time];
            };
            if (_why == "") then {continue};
            private _wait = [5, [10, 20] select _man, 10, 20] select (["gone", "dead", "down", "damaged"] find _why);
            if (time - (_t get "since") < _wait) then {continue};
            _t set ["why", ""];
            if (_man) then {
                // a dead one: ACE waits until it is gone and makes the new one
                if (_why == "dead") exitWith {deleteVehicle _object};
                private _group = if (isNull _object) then {_t get "group"} else {group _object};
                deleteVehicle _object;
                [_t get "class", _t get "pos", _group, _t get "name"] call ace_arsenal_fnc_createTarget;
            } else {
                deleteVehicle _object;
                private _new = createVehicle [_t get "class", ASLToATL (_t get "pos"), [], 0, "CAN_COLLIDE"];
                _new setDir (_t get "dir");
                _new setPosASL (_t get "pos");
                _new call BIS_fnc_VRHitpart;
                _t set ["object", _new];
            };
        } forEach axr_targets;

        private _car = missionNamespace getVariable ["BIS_fnc_garage_center", objNull];
        if (count axr_garageCar == 0 || {!isNull _car && {alive _car}}) exitWith {axr_wreckSince = -1};
        if (axr_wreckSince < 0) then {axr_wreckSince = time};
        // not on top of the player
        if (time - axr_wreckSince < 10 || {isNull objectParent player && {player distance axr_garagePos < 8}}) exitWith {};
        axr_wreckSince = -1;
        axr_garageBusy = true;
        [{axr_garageBusy = false}, true] call axr_fnc_garageFresh;
    }, 1] call CBA_fnc_addPerFrameHandler;
}, [], 3] call CBA_fnc_waitAndExecute;
