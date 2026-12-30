/*
 * axr_veh_fnc_open - opens the Vehicle Arsenal.
 * Arguments: 0: vehicle that gets changed <OBJECT> (objNull only in ACE's test mission)
 *            1: options <HASHMAP> (default empty)
 *               "filter": true all vehicles, [[class name or part of one, ...], blacklist <BOOL>]; default: what axr_veh_fnc_initBox gave the vehicle
 *               "mode": "real" (default), "3den", "mission" (ACE's test mission)
 *               "record", "pos" (ASL), "dir": only "mission"
 * Return: <BOOL> opens
 */
params [["_vehicle", objNull, [objNull]], ["_options", createHashMap, [createHashMap]]];
if (canSuspend) exitWith {[axr_veh_fnc_open, _this] call CBA_fnc_directCall};
if (!hasInterface) exitWith {false};
private _mode = _options getOrDefault ["mode", ["real", "3den"] select is3DEN];
private _fnc_no = {
    if (is3DEN) then {[_this, 1, 5] call BIS_fnc_3DENNotification} else {systemChat _this; hintSilent _this};
    false
};
if (_mode != "mission" && {isNull _vehicle || {!((toLowerANSI typeOf _vehicle) in ((call axr_veh_fnc_index) get "row"))}}) exitWith {(localize "STR_axr_veh_no_vehicle") call _fnc_no};
if (_mode == "real" && {!alive _vehicle}) exitWith {(localize "STR_axr_veh_no_wreck") call _fnc_no};
private _parent = [[findDisplay 312, findDisplay 46] select isNull findDisplay 312, findDisplay 313] select is3DEN;
// one window at a time: ours, ACE's Arsenal, the game's Arsenal and garage all take the camera
if (isNull _parent || {!isNil "axr_veh_s"} || {!isNil "ace_arsenal_camera"} || {!isNull (uiNamespace getVariable ["BIS_fnc_arsenal_cam", objNull])}) exitWith {(localize "STR_axr_veh_busy") call _fnc_no};
private _filter = _options getOrDefault ["filter", _vehicle getVariable ["axr_veh_filter", true]];
axr_veh_s = createHashMapFromArray [
    ["mode", _mode],
    ["target", _vehicle],
    ["filter", _filter],
    ["pos", _options getOrDefault ["pos", getPosASL _vehicle]],
    ["dir", _options getOrDefault ["dir", getDir _vehicle]],
    ["up", [vectorUp _vehicle, [0, 0, 1]] select isNull _vehicle],
    ["start", _options getOrDefault ["record", createHashMap]],
    ["record", createHashMap],
    ["edits", createHashMap],   // class -> record: back to a vehicle that was already changed here
    ["preview", objNull],
    ["queue", []],
    ["mouse", [[], []]],
    ["shift", false],
    ["hidden", false],
    ["filling", false],
    ["page", 0],
    ["open", 0],
    ["mirror", true],
    ["tabL", 0],
    ["tabR", 0],
    ["custom", call axr_veh_fnc_custom]
];
if (_mode != "mission") then {axr_veh_s set ["start", [_vehicle, true] call axr_veh_fnc_read]};
if (is3DEN) then {
    if (isNull (_parent createDisplay "axr_veh_display")) then {axr_veh_s = nil};
} else {
    [{if (isNull (_this createDisplay "axr_veh_display")) then {axr_veh_s = nil}}, _parent] call CBA_fnc_execNextFrame;
};
true
