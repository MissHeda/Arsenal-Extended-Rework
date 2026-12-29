/*
 * axr_fnc_setRefresh - shows the values CBA holds in the open settings window, and what is locked by whom.
 * Called when the window opens, after a click and four times a second (axr_fnc_tick): a change that comes from
 * CBA's side, e.g. from the server, appears by itself.
 * Arguments: 0: settings display <DISPLAY>
 */
params [["_display", displayNull, [displayNull]]];
if (isNull _display) exitWith {};
call axr_fnc_setKeep;   // changes of the window that CBA has not got yet stay in force
{
    _x params ["_name", "_check", "_edit", "_label"];
    private _value = missionNamespace getVariable [_name, [false, ""] select (isNull _check)];
    ([_name] call axr_fnc_setSource) params ["", "_lock"];
    private _free = _lock == "";
    // a size has neither box nor text field: its value stands in the label
    if (isNull _check && {!isNull _edit}) then {
        // not while it is typed in, nor while a broad pattern waits for its second Enter (fn_setText)
        if (
            !(_edit getVariable ["axr_focus", false]) && {ctrlText _edit isNotEqualTo _value}
            && {[_name, ctrlText _edit] isNotEqualTo (_display getVariable ["axr_sureText", []])}
        ) then {_edit ctrlSetText _value};
        if (ctrlEnabled _edit isNotEqualTo _free) then {_edit ctrlEnable _free};
    };
    if (!isNull _check) then {
        if (cbChecked _check isNotEqualTo _value) then {_check cbSetChecked _value};
        if (ctrlEnabled _check isNotEqualTo _free) then {_check ctrlEnable _free};
    };
    private _why = _lock;
    if (_free && {_name == "axr_enableChecklist"} && {!(missionNamespace getVariable ["axr_cl_on", true])}) then {
        _why = "STR_axr_lock_checklist";   // not locked, but without effect here
    };
    if (_free && {_name in ["axr_rememberSort", "axr_sortPerTab"]} && {!axr_keepSort}) then {_why = "STR_axr_lock_keepSort"};
    if ((_label getVariable ["axr_why", []]) isNotEqualTo [_why, _value]) then {
        _label setVariable ["axr_why", [_why, _value]];
        // the reason stands in the row itself: a disabled box shows no tooltip
        private _text = localize ("STR_axr_set_" + _name);
        if (_value isEqualType 0) then {_text = format ["%1: %2 %3", _text, round (100 * _value), "%"]};
        if (_why != "") then {
            // short in the row, in full in the preview box
            private _short = switch (_why) do {
                case "STR_axr_lock_mission": {format [localize "STR_axr_lock_short", "Mission"]};
                case "STR_axr_lock_server": {format [localize "STR_axr_lock_short", "Server"]};
                case "STR_axr_lock_file": {format [localize "STR_axr_lock_short", "userconfig"]};
                default {localize "STR_axr_lock_noeffect"};
            };
            _text = format ["%1 (%2)", _text, _short];
        };
        _label ctrlSetText _text;
        // what the setting does and the reason in full stand in the preview box
        private _whys = _display getVariable ["axr_whys", createHashMap];
        _whys set [_name, _why];
        _display setVariable ["axr_whys", _whys];
        [_display] call axr_fnc_setPreview;
        _label ctrlSetTextColor ([[0.6, 0.6, 0.6, 1], [1, 1, 1, 1]] select _free);
        private _font = getText (configFile >> "axr_ui_setLabel" >> "font");
        private _size = 5 * pixelH * pixelGridNoUIScale * 0.25;
        private _room = ((ctrlPosition _label) select 2) - 4 * pixelW * pixelGridNoUIScale * 0.25;
        private _width = if (_font == "") then {0} else {_text getTextWidth [_font, _size]};
        _label ctrlSetFontHeight (if (_width > _room) then {_size * ((_room / _width) max 0.55)} else {_size});
    };
} forEach (_display getVariable ["axr_rows", []]);
