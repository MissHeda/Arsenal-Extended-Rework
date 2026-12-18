/*
 * axr_fnc_setKeep - keeps the changes of the settings window in force until CBA has them (axr_fnc_setFlush).
 * CBA sets a setting's variable again whenever any source of it changes (refreshSetting): if CBA's own value for the
 * window's source is still the one from before, the window's change is put back at once (axr_fnc_tick calls this
 * before it compares the values, so the lists are not filled twice). If that value changed meanwhile, or the setting
 * got locked (server, mission), the window's change is given up and CBA's value is in force.
 */
if (isNil "axr_setPending") exitWith {};
{
    _y params ["_value", "_base", "_source"];
    ([_x] call axr_fnc_setSource) params ["_now", "_lock"];
    if (_lock != "" || {_now != _source} || {([_x, _source] call cba_settings_fnc_get) isNotEqualTo _base}) then {
        axr_setPending deleteAt _x;
        missionNamespace setVariable [_x, [_x] call cba_settings_fnc_get];
    } else {
        if ((missionNamespace getVariable _x) isNotEqualTo _value) then {missionNamespace setVariable [_x, _value]};
    };
} forEach +axr_setPending;
