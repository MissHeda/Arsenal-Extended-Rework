/*
 * axr_fnc_garageTime - time of day in ACE's test mission, from ACE's self interaction menu (Mia 2026-12-30), on foot and in a vehicle.
 * Arguments: 0: what <STRING> "init" makes the entries; else a time: "dawn", "morning", "noon", "afternoon", "dusk", "night"
 */
params [["_what", "init"]];
if !(missionNamespace getVariable ["axr_garage", false]) exitWith {};
if (_what == "init") exitWith {
    if (isNil "ace_interact_menu_fnc_createAction") exitWith {};
    private _fnc_add = {
        params ["_path", "_action"];
        // in a vehicle ACE shows the self actions of the vehicle, with a drone those of the drone
        {[_x, 1, _path, _action, true] call ace_interact_menu_fnc_addActionToClass} forEach ["CAManBase", "LandVehicle", "Air", "Ship"];
    };
    private _icon = "\a3\Modules_F_Curator\Data\portraitSkiptime_ca.paa";
    [["ACE_SelfActions"], ["axr_time", localize "STR_axr_time", _icon, {}, {true}] call ace_interact_menu_fnc_createAction] call _fnc_add;
    {
        [["ACE_SelfActions", "axr_time"], [
            "axr_time_" + _x, localize ("STR_axr_time_" + _x), _icon, {[_this select 2] call axr_fnc_garageTime}, {true}, {}, _x
        ] call ace_interact_menu_fnc_createAction] call _fnc_add;
    } forEach ["dawn", "morning", "noon", "afternoon", "dusk", "night"];
};
(date call BIS_fnc_sunriseSunsetTime) params [["_rise", 6], ["_set", 18]];
if (_rise <= 0 || {_set <= _rise}) then {_rise = 6; _set = 18};
// measured in the VR world 2026-12-30: at the sunrise of the function it is still dark, at its sunset still day. Dawn: the sun is just up; dusk:
// just before it gets black
private _hour = switch (_what) do {
    case "dawn": {_rise + 0.45};
    case "morning": {(_rise + 12) / 2};
    case "afternoon": {(12 + _set) / 2};
    case "dusk": {_set + 0.28};
    case "night": {0};
    default {12};
};
private _now = date;
setDate [_now select 0, _now select 1, _now select 2, floor _hour, floor (60 * (_hour % 1))];
