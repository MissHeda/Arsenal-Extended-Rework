/*
 * axr_fnc_setSource - where a change of one of our CBA settings is written to, and whether it is locked.
 * Same rules as CBA's own settings menu: in single player, as host and in 3DEN it edits the "server" source (which
 * CBA copies to "client"), as a client of a server the "client" source.
 * Arguments: 0: setting <STRING>
 * Return: [source <STRING>, stringtable key of the reason it is locked <STRING> ("" = free)]
 */
params ["_name"];
private _source = ["client", "server"] select isServer;
if (isNil "cba_settings_fnc_priority") exitWith {[_source, "STR_axr_lock_file"]};
private _winner = [_name] call cba_settings_fnc_priority;
if (_winner == "mission") exitWith {[_source, "STR_axr_lock_mission"]};
if (_winner == "server" && {!isServer}) exitWith {[_source, "STR_axr_lock_server"]};
// a value from userconfig\cba_settings.sqf: CBA would use a change until the next start and then forget it
private _file = missionNamespace getVariable (["cba_settings_userconfig", "cba_settings_serverConfig"] select isServer);
if (!isNil "_file" && {!isNil {_file getVariable _name}}) exitWith {[_source, "STR_axr_lock_file"]};
[_source, ""]
