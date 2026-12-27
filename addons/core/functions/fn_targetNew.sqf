/*
 * axr_fnc_targetNew - makes the object of a target anew at its place (axr_fnc_rangeInit, axr_fnc_targetWatch).
 * Arguments: 0: target <HASHMAP> kind "man" (soldier) | "prop" (the game's target vehicle), class, pos ATL, dir
 */
params ["_t"];
private _class = _t get "class";
private _pos = _t get "pos";
if ((_t get "kind") == "man") exitWith {
    [_t, [_class, _pos, _t getOrDefault ["group", grpNull], _t get "name"] call ace_arsenal_fnc_createTarget] call axr_fnc_targetSetup;
};
private _new = createVehicle [_class, _pos, [], 0, "CAN_COLLIDE"];
_new setDir (_t get "dir");
_new setPosATL _pos;
_new call BIS_fnc_VRHitpart;
_t set ["object", _new];
