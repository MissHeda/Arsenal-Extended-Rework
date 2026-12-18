/*
 * axr_fnc_setWrite - changes one of our settings from the settings window.
 * The value takes effect at once (axr_fnc_tick sees it); CBA gets it, and stores it in the profile, when the window
 * or the Arsenal closes, or before a confirmed risky change (axr_fnc_setFlush): CBA saves the whole profile with every
 * stored change, which can stall the game for a moment with a large profile. What CBA held for this source before is kept, so that the flush can tell a later
 * change from elsewhere (server, admin) from its own.
 * Arguments: 0: setting <STRING>  1: value <BOOL or STRING>
 * Return: changed <BOOL>
 */
params ["_name", "_value"];
([_name] call axr_fnc_setSource) params ["_source", "_lock"];
if (_lock != "" || {isNil "cba_settings_fnc_set"}) exitWith {false};
if ((missionNamespace getVariable _name) isEqualTo _value) exitWith {false};   // e.g. a text box left unchanged
if (isNil "axr_setPending") then {axr_setPending = createHashMap};
private _base = (axr_setPending getOrDefault [_name, []]) param [1, [_name, _source] call cba_settings_fnc_get];
axr_setPending set [_name, [_value, _base, _source]];
missionNamespace setVariable [_name, _value];
true
