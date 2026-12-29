/*
 * axr_veh_fnc_later - calls a function of this window with the next frame, once however often it is asked for. Lists and buttons must not be
 * rebuilt from within their own event.
 * Arguments: 0: name <STRING>  1: arguments <ARRAY> (default [])
 */
params ["_name", ["_args", []]];
if (isNil "axr_veh_s") exitWith {};
(axr_veh_s get "queue") pushBackUnique [_name, _args];
