/*
 * axr_fnc_targetNew - makes the object of a target anew at its place (axr_fnc_rangeInit, axr_fnc_targetWatch).
 * Arguments: 0: target <HASHMAP> kind "man" (soldier) | "prop" (the game's target vehicle) | "car" (real vehicle), class, pos ATL, dir
 */
params ["_t"];
private _kind = _t get "kind";
private _class = _t get "class";
private _pos = _t get "pos";
if (_kind == "man") exitWith {
    [_t, [_class, _pos, _t getOrDefault ["group", grpNull], _t get "name"] call ace_arsenal_fnc_createTarget] call axr_fnc_targetSetup;
};
private _new = createVehicle [_class, _pos, [], 0, "CAN_COLLIDE"];
_new setDir (_t get "dir");
_new setPosATL _pos;
if (_kind == "prop") then {_new call BIS_fnc_VRHitpart} else {
    _new setVehicleAmmo 0;
    private _group = createGroup [east, true];
    private _driver = _group createUnit ["O_crew_F", _pos, [], 0, "NONE"];
    _driver moveInDriver _new;
    _driver setBehaviour "CARELESS";
    _driver allowFleeing 0;
    {_driver disableAI _x} forEach ["MOVE", "TARGET", "AUTOTARGET", "FSM"];
    _new engineOn true;
};
_t set ["object", _new];
