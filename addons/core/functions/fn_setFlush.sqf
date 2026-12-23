/*
 * axr_fnc_setFlush - hands the changes of the settings window to CBA and stores them, like CBA's own settings menu
 * (same source and priority). Runs when the window closes, when the Arsenal closes, and before a confirmed change that
 * may block the game (that one stays with the window: if the game has to be killed, it is not stored).
 * A change is given up when CBA's own value for that source changed meanwhile or the setting got locked; CBA's value
 * is then in force again.
 * Arguments: 0: setting to leave pending <STRING> (optional)
 */
params [["_keep", "", [""]]];
if (isNil "axr_setPending" || {isNil "cba_settings_fnc_set"}) exitWith {};
private _pending = axr_setPending;
axr_setPending = createHashMap;
if (_keep in _pending) then {axr_setPending set [_keep, _pending deleteAt _keep]};
if (count axr_setPending == 0) then {axr_setPending = nil};
{
    _y params ["_value", "_base", "_source"];
    ([_x] call axr_fnc_setSource) params ["_now", "_lock"];
    if (_lock == "" && {_now == _source} && {([_x, _source] call cba_settings_fnc_get) isEqualTo _base}) then {
        // keep the "overwrite clients / mission" ticks the setting already has
        private _priority = [_x, _source] call cba_settings_fnc_priority;
        [_x, _value, _priority, _source, true] call cba_settings_fnc_set;
    } else {
        missionNamespace setVariable [_x, [_x] call cba_settings_fnc_get];
    };
} forEach _pending;
