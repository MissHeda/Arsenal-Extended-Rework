/*
 * axr_fnc_setFlush - hands the changes of the settings window to CBA and stores them, like CBA's own settings menu
 * (same source and priority). Runs when the window closes, when the Arsenal closes, and right after a change that
 * may block the game (a freeze must not cost the other changes).
 * A change is dropped only when CBA's own value for that source changed meanwhile (server, admin) or the setting
 * got locked.
 */
if (isNil "axr_setPending") exitWith {};
private _pending = axr_setPending;
axr_setPending = nil;
if (isNil "cba_settings_fnc_set") exitWith {};
{
    _y params ["_value", "_base", "_source"];
    ([_x] call axr_fnc_setSource) params ["_now", "_lock"];
    if (_lock == "" && {_now == _source} && {([_x, _source] call cba_settings_fnc_get) isEqualTo _base}) then {
        // keep the "overwrite clients / mission" ticks the setting already has
        private _priority = [_x, _source] call cba_settings_fnc_priority;
        [_x, _value, _priority, _source, true] call cba_settings_fnc_set;
    };
} forEach _pending;
