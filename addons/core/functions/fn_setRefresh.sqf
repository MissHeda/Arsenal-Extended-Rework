/*
 * axr_fnc_setRefresh - shows the values CBA holds in the open settings window, and what is locked by whom.
 * Called when the window opens, after a click and four times a second (axr_fnc_tick): a change that comes from
 * CBA's side, e.g. from the server, appears by itself.
 * Arguments: 0: settings display <DISPLAY>
 */
params [["_display", displayNull, [displayNull]]];
if (isNull _display) exitWith {};
// changes of the window that CBA has not got yet (fn_setWrite): when CBA set the old value again (refreshSetting
// from elsewhere) the change stays in force, unless CBA's own value for that source changed meanwhile
if (!isNil "axr_setPending") then {
    {
        _y params ["_value", "_base", "_source"];
        if ((missionNamespace getVariable _x) isNotEqualTo _value) then {
            if (([_x, _source] call cba_settings_fnc_get) isEqualTo _base) then {
                missionNamespace setVariable [_x, _value];
            } else {
                axr_setPending deleteAt _x;
            };
        };
    } forEach +axr_setPending;
};
{
    _x params ["_name", "_check", "_edit", "_label"];
    private _value = missionNamespace getVariable [_name, [false, ""] select (isNull _check)];
    ([_name] call axr_fnc_setSource) params ["", "_lock"];
    private _free = _lock == "";
    if (isNull _check) then {
        // not while it is typed in, nor while a broad pattern waits for its second Enter (fn_setText)
        if (
            !(_edit getVariable ["axr_focus", false]) && {ctrlText _edit isNotEqualTo _value}
            && {ctrlText _edit isNotEqualTo (_display getVariable ["axr_sureText", 0])}
        ) then {_edit ctrlSetText _value};
        if (ctrlEnabled _edit isNotEqualTo _free) then {_edit ctrlEnable _free};
    } else {
        if (cbChecked _check isNotEqualTo _value) then {_check cbSetChecked _value};
        if (ctrlEnabled _check isNotEqualTo _free) then {_check ctrlEnable _free};
    };
    private _why = _lock;
    if (_free && {_name == "axr_enableChecklist"} && {!(missionNamespace getVariable ["axr_cl_on", true])}) then {
        _why = "STR_axr_lock_checklist";   // not locked, but without effect here
    };
    if ((_label getVariable ["axr_why", "?"]) isNotEqualTo _why) then {
        _label setVariable ["axr_why", _why];
        // the reason stands in the row itself: a disabled box shows no tooltip
        private _text = localize ("STR_axr_set_" + _name);
        private _tip = localize ("STR_axr_set_" + _name + "_tip");
        if (_why != "") then {
            // short in the row (narrow screens), in full in the tooltip
            private _short = switch (_why) do {
                case "STR_axr_lock_mission": {format [localize "STR_axr_lock_short", "Mission"]};
                case "STR_axr_lock_server": {format [localize "STR_axr_lock_short", "Server"]};
                case "STR_axr_lock_file": {format [localize "STR_axr_lock_short", "userconfig"]};
                default {localize "STR_axr_lock_noeffect"};
            };
            _text = format ["%1 (%2)", _text, _short];
            _tip = format ["%1\n\n%2", _tip, localize _why];
        };
        _label ctrlSetText _text;
        _label ctrlSetTooltip _tip;
        _label ctrlSetTextColor ([[0.6, 0.6, 0.6, 1], [1, 1, 1, 1]] select _free);
        private _font = getText (configFile >> "axr_ui_setLabel" >> "font");
        private _size = 5 * pixelH * pixelGridNoUIScale * 0.25;
        private _room = ((ctrlPosition _label) select 2) - 4 * pixelW * pixelGridNoUIScale * 0.25;
        private _width = if (_font == "") then {0} else {_text getTextWidth [_font, _size]};
        _label ctrlSetFontHeight (if (_width > _room) then {_size * ((_room / _width) max 0.55)} else {_size});
    };
} forEach (_display getVariable ["axr_rows", []]);
