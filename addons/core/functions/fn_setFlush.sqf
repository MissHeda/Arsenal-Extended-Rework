/*
 * axr_fnc_setFlush - hands the changes of the settings window to CBA and stores them, like CBA's own settings menu
 * (same source and priority). Runs when the window closes, and when the Arsenal closes.
 * A change that somebody else overrode meanwhile (server, mission) is dropped.
 */
if (isNil "axr_setPending") exitWith {};
private _pending = axr_setPending;
axr_setPending = nil;
if (isNil "cba_settings_fnc_set") exitWith {};
{
    if ((missionNamespace getVariable _x) isEqualTo _y) then {
        ([_x] call axr_fnc_setSource) params ["_source", "_lock"];
        if (_lock == "") then {
            // keep the "overwrite clients / mission" ticks the setting already has
            private _priority = [_x, _source] call cba_settings_fnc_priority;
            [_x, _y, _priority, _source, true] call cba_settings_fnc_set;
        };
    };
} forEach _pending;
