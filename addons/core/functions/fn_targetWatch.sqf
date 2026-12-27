/*
 * axr_fnc_targetWatch - targets of ACE's test mission stand up again (Mia 2026-12-27). ACE brings back only soldiers that are dead, not one
 * lying unconscious (ACE Medical), and no vehicle at all. Every second, while neither Arsenal nor garage is open:
 *  - soldiers: dead or unconscious for 5 s: the hit parts blink (axr_fnc_targetBlink), then a new one stands at the old place, looking the
 *    same way. After a death ACE makes the new one by itself, axr_fnc_targetSetup only turns it
 *  - vehicles: destroyed for 8 s, or damaged and not hit again for 20 s
 *  - the vehicle of the garage: a wreck for 10 s is replaced at its place
 * Called once by axr_fnc_garageInit, after axr_fnc_rangeInit.
 */
[{
    // ACE's own targets
    private _start = axr_garageStart select 0;
    private _known = (axr_targets select {(_x get "kind") == "man"}) apply {_x get "object"};
    {
        private _pos = _x getVariable "origin";
        if (_x == player || {_x in _known} || {isNil "_pos"}) then {continue};
        private _t = createHashMapFromArray [
            ["kind", "man"], ["name", vehicleVarName _x], ["class", typeOf _x], ["pos", _pos], ["dir", _pos getDir _start],
            ["stance", toLower unitPos _x], ["patrol", count units group _x > 1],
            ["way", [180, 270, 0, 90, 180] apply {_start getPos [10, _x]}]
        ];
        [_t, _x, true] call axr_fnc_targetSetup;
        axr_targets pushBack _t;
    } forEach allMissionObjects "CAManBase";
    {
        if (((typeOf _x) find "Land_VR_Target_") == 0 && {_x distance2D _start < 200}) then {
            axr_targets pushBack createHashMapFromArray [["kind", "prop"], ["object", _x], ["class", typeOf _x], ["pos", getPosATL _x], ["dir", getDir _x]];
        };
    } forEach allMissionObjects "";

    axr_wreckSince = -1;
    [{
        if (!isNil "ace_arsenal_camera" || {!isNull (uiNamespace getVariable ["BIS_fnc_arsenal_cam", objNull])} || {axr_garageBusy}) exitWith {};
        {
            private _t = _x;
            if (_t getOrDefault ["busy", false]) then {continue};
            private _kind = _t get "kind";
            private _object = _t get "object";
            if (_kind == "man") then {
                private _now = missionNamespace getVariable [_t get "name", objNull];   // ACE's new one has the same name
                if (!isNull _now && {_now != _object}) then {
                    _object = _now;
                    [_t, _now] call axr_fnc_targetSetup;
                };
            };
            private _damage = if (isNull _object) then {0} else {damage _object};
            private _why = switch (true) do {
                case (isNull _object): {"gone"};
                case (!alive _object): {"dead"};
                case (_kind == "man" && {_object getVariable ["ACE_isUnconscious", false] || {lifeState _object == "INCAPACITATED"}}): {"down"};
                case (_kind == "prop" && {_damage > 0}): {"hit"};
                case (_kind == "car" && {_damage > 0 || {!canMove _object}}): {"hit"};
                default {""};
            };
            if (_why != (_t getOrDefault ["why", ""]) || {_why == "hit" && {_damage != (_t getOrDefault ["damage", 0])}}) then {
                _t set ["why", _why];
                _t set ["damage", _damage];
                _t set ["since", time];
            };
            if (_why == "") then {
                if (_kind == "man" && {!(_t get "patrol")} && {abs (((getDir _object) - (_t get "dir") + 540) % 360 - 180) > 15}) then {_object setDir (_t get "dir")};
                if (_kind == "car" && {!isEngineOn _object}) then {
                    _object setFuel 1;
                    _object engineOn true;
                };
                continue;
            };
            // gone: after our blinking at once, else ACE is given a moment to make the new soldier
            private _wait = switch (_why) do {
                case "gone": {[0, 3] select (_kind == "man" && {!(_t getOrDefault ["make", false])})};
                case "dead": {[8, 5] select (_kind == "man")};
                case "down": {5};
                default {20};
            };
            if (time - (_t get "since") < _wait) then {continue};
            if (_why == "gone") then {
                _t set ["make", false];
                [_t] call axr_fnc_targetNew;
            } else {
                _t set ["make", _why != "dead"];
                _t set ["busy", true];
                [_t] spawn axr_fnc_targetBlink;
            };
        } forEach axr_targets;

        private _car = missionNamespace getVariable ["BIS_fnc_garage_center", objNull];
        if (count axr_garageCar == 0 || {!isNull _car && {alive _car}}) exitWith {axr_wreckSince = -1};
        if (axr_wreckSince < 0) then {axr_wreckSince = time};
        // not on top of the player
        if (time - axr_wreckSince < 10 || {isNull objectParent player && {player distance axr_garagePos < 12}}) exitWith {};
        axr_wreckSince = -1;
        axr_garageBusy = true;
        [{axr_garageBusy = false}, true] call axr_fnc_garageFresh;
    }, 1] call CBA_fnc_addPerFrameHandler;
}, [], 3] call CBA_fnc_waitAndExecute;
