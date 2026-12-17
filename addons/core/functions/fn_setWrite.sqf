/*
 * axr_fnc_setWrite - changes one of our settings in CBA and stores it, exactly like CBA's settings menu.
 * There is no second copy of the value: the window, the mod and CBA's menu all read what CBA holds.
 * Nothing is applied to the open Arsenal here, axr_fnc_tick sees the new value (wherever it came from).
 * Arguments: 0: setting <STRING>  1: value <BOOL or STRING>
 * Return: changed <BOOL>
 */
params ["_name", "_value"];
([_name] call axr_fnc_setSource) params ["_source", "_lock"];
if (_lock != "" || {isNil "cba_settings_fnc_set"}) exitWith {false};
if ((missionNamespace getVariable _name) isEqualTo _value) exitWith {false};   // e.g. a text box left unchanged
// keep the "overwrite clients / mission" ticks the setting already has
private _priority = [_name, _source] call cba_settings_fnc_priority;
[_name, _value, _priority, _source, true] call cba_settings_fnc_set
