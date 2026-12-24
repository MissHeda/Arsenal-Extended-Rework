/*
 * axr_fnc_setOpen - the settings window behind the gear button (end of the left search bar).
 * A small display of its own on top of the Arsenal: Esc closes only the window, ACE's keys (Backspace hides the
 * interface, Ctrl+V imports a loadout) stay out of the text boxes. A change acts on the Arsenal at once, but the game
 * does not draw the Arsenal while a display of its own is open over it (measured in the in-game test 2026-12-19):
 * the lists show the result when the window closes.
 */
private _ars = axr_ars;
private _parent = _ars getOrDefault ["display", displayNull];
if (isNull _parent || {!isNull (_ars getOrDefault ["settings", displayNull])}) exitWith {};
private _display = _parent createDisplay "axr_settingsDisplay";
if (isNull _display) exitWith {};
_ars set ["settings", _display];

private _gw = pixelW * pixelGridNoUIScale * 0.25;
private _gh = pixelH * pixelGridNoUIScale * 0.25;
// free width between the lists (each 93 grid wide); narrow screens: at least 130, over the lists if need be
private _w = ((safeZoneW / _gw - 190) min 170) max 130;

// [section], [setting, text box], [size, false, least, most] or [choice, false, 0, 0, values]; order and sections as in CBA's menu (fn_settings)
private _plan = [
    ["STR_axr_sub_arsenal"],
    ["axr_enableArsenal", false], ["axr_enableRightPanel", false], ["axr_enableContainerGroups", false],
    ["axr_rowMark", false, 0, 0, ["icon", "text", "both", "off"]], ["axr_imageScale", false, 0.7, 2],
    ["axr_enableChecklist", false], ["axr_rememberSort", false], ["axr_enableLoadouts", false],
    ["STR_axr_sub_auto"],
    ["axr_enableAuto", false], ["axr_blacklistAuto", true], ["axr_blacklistGroup", true],
    ["STR_axr_sub_other"],
    ["axr_enableIngame", false], ["axr_debug", false]
];
private _content = 1;
{_content = _content + (if (count _x == 1) then {8} else {[7, 14] select (_x select 1)})} forEach _plan;
private _h = (_content + 26) min (safeZoneH / _gh - 4);
private _x0 = 0.5 - _w * _gw / 2;
private _y0 = safeZoneY + (safeZoneH - _h * _gh) / 2;
_display setVariable ["axr_rect", [_x0, _y0, _w * _gw, _h * _gh]];

private _fnc_ctrl = {
    params ["_class", "_pos", ["_group", controlNull]];
    private _ctrl = if (isNull _group) then {_display ctrlCreate [_class, -1]} else {_display ctrlCreate [_class, -1, _group]};
    _pos params ["_px", "_py", "_pw", "_ph"];
    _ctrl ctrlSetPosition [_px, _py, _pw * _gw, _ph * _gh];
    _ctrl ctrlCommit 0;
    _ctrl
};
// receives the clicks beside the window
private _area = _display ctrlCreate ["axr_ui_setArea", -1];
_area ctrlSetPosition [safeZoneX, safeZoneY, safeZoneW, safeZoneH];
_area ctrlCommit 0;
["axr_ui_setBack", [_x0, _y0, _w, _h]] call _fnc_ctrl;
private _head = ["axr_ui_setHead", [_x0, _y0, _w, 8]] call _fnc_ctrl;
_head ctrlSetText localize "STR_axr_category";

private _group = _display ctrlCreate ["RscControlsGroupNoHScrollbars", -1];
_group ctrlSetPosition [_x0, _y0 + 8 * _gh, _w * _gw, (_h - 26) * _gh];
_group ctrlCommit 0;
private _rows = [];
private _y = 1;
{
    _x params ["_name", ["_isText", false], ["_min", 0], ["_max", 0], ["_choices", []]];
    if (count _x == 1) then {
        private _title = ["axr_ui_setTitle", [2 * _gw, _y * _gh, _w - 8, 7], _group] call _fnc_ctrl;
        _title ctrlSetText localize _name;
        _y = _y + 8;
    } else {
        private _check = controlNull;
        private _edit = controlNull;
        private _label = [
            "axr_ui_setLabel",
            [([10, 2] select _isText) * _gw, _y * _gh, _w - ([16, 8] select _isText), 6.5],
            _group
        ] call _fnc_ctrl;
        _label setVariable ["axr_name", _name];
        if (_choices isNotEqualTo []) then {
            // one of several values: a click on the arrow or the text takes the next one, the label shows it
            _label ctrlSetPosition [10 * _gw, _y * _gh, (_w - 16) * _gw, 6.5 * _gh];
            _label ctrlCommit 0;
            private _b = ["axr_ui_setClose", [3 * _gw, (_y + 0.25) * _gh, 6, 6], _group] call _fnc_ctrl;
            _b ctrlSetText ">";
            {
                _x setVariable ["axr_choice", [_name, _choices]];
                _x ctrlAddEventHandler ["ButtonClick", {
                    params ["_b"];
                    (_b getVariable "axr_choice") params ["_name", "_choices"];
                    private _next = ((_choices find (missionNamespace getVariable _name)) + 1) mod count _choices;
                    [_name, _choices select _next] call axr_fnc_setWrite;
                    [ctrlParent _b] call axr_fnc_setRefresh;
                }];
            } forEach [_b, _label];
        };
        if (_max > 0) then {
            // a size in steps of 10 %; the label shows the value (axr_fnc_setRefresh)
            _label ctrlEnable false;
            _label ctrlSetPosition [18 * _gw, _y * _gh, (_w - 24) * _gw, 6.5 * _gh];
            _label ctrlCommit 0;
            {
                _x params ["_sign", "_step", "_bx"];
                private _b = ["axr_ui_setClose", [_bx * _gw, (_y + 0.25) * _gh, 6, 6], _group] call _fnc_ctrl;
                _b ctrlSetText _sign;
                _b setVariable ["axr_step", [_name, _step, _min, _max]];
                _b ctrlAddEventHandler ["ButtonClick", {
                    params ["_b"];
                    (_b getVariable "axr_step") params ["_name", "_step", "_min", "_max"];
                    private _new = (round (10 * ((missionNamespace getVariable _name) + _step))) / 10;
                    [_name, (_new max _min) min _max] call axr_fnc_setWrite;
                    [ctrlParent _b] call axr_fnc_setRefresh;
                }];
            } forEach [["-", -0.1, 3], ["+", 0.1, 10]];
        };
        if (_isText) then {
            _edit = ["axr_ui_setEdit", [3 * _gw, (_y + 6.5) * _gh, _w - 10, 6], _group] call _fnc_ctrl;
            _edit setVariable ["axr_name", _name];
            _edit ctrlAddEventHandler ["SetFocus", {(_this select 0) setVariable ["axr_focus", true]}];
            _edit ctrlAddEventHandler ["KillFocus", {
                params ["_edit"];
                _edit setVariable ["axr_focus", false];
                [ctrlParent _edit, _edit getVariable "axr_name", ctrlText _edit, "focus"] call axr_fnc_setText;
            }];
            _edit ctrlAddEventHandler ["KeyDown", {
                params ["_edit", "_key"];
                if (_key in [28, 156]) then {   // Enter
                    [ctrlParent _edit, _edit getVariable "axr_name", ctrlText _edit, "enter"] call axr_fnc_setText;
                };
                false
            }];
        };
        if (!_isText && {_max == 0} && {_choices isEqualTo []}) then {
            _check = ["axr_ui_setCheck", [3 * _gw, (_y + 0.25) * _gh, 6, 6], _group] call _fnc_ctrl;
            _check setVariable ["axr_name", _name];
            _check ctrlAddEventHandler ["CheckedChanged", {
                params ["_check", "_state"];
                private _name = _check getVariable "axr_name";
                // the box now shows the value in force (axr_fnc_setRefresh set it): nothing to do
                if ((_state == 1) isEqualTo (missionNamespace getVariable [_name, false])) exitWith {};
                [ctrlParent _check, _name, _state == 1] call axr_fnc_setToggle;
            }];
            // a click on the text does the same as one on the box
            _label ctrlAddEventHandler ["ButtonClick", {
                params ["_label"];
                private _name = _label getVariable "axr_name";
                [ctrlParent _label, _name, !(missionNamespace getVariable [_name, false])] call axr_fnc_setToggle;
            }];
        };
        _rows pushBack [_name, _check, _edit, _label];
        _y = _y + ([7, 14] select _isText);
    };
} forEach _plan;
_display setVariable ["axr_rows", _rows];

private _note = ["axr_ui_setNote", [_x0 + 2 * _gw, _y0 + (_h - 17.5) * _gh, _w - 34, 16]] call _fnc_ctrl;
_display setVariable ["axr_note", _note];
private _close = ["axr_ui_setClose", [_x0 + (_w - 30) * _gw, _y0 + (_h - 9) * _gh, 28, 7]] call _fnc_ctrl;
_close ctrlSetText localize "STR_axr_set_close";
_close ctrlAddEventHandler ["ButtonClick", {(ctrlParent (_this select 0)) closeDisplay 2}];

_display displayAddEventHandler ["MouseButtonDown", {
    params ["_display", "", "_mx", "_my"];
    (_display getVariable ["axr_rect", [0, 0, 1, 1]]) params ["_x0", "_y0", "_w", "_h"];
    if (_mx < _x0 || {_mx > _x0 + _w} || {_my < _y0} || {_my > _y0 + _h}) then {_display closeDisplay 2};
    false
}];
// a text still being typed counts, however the window is closed; then CBA gets every change at once
_display displayAddEventHandler ["Unload", {
    params ["_display"];
    {
        _x params ["_name", "", "_edit"];
        if (!isNull _edit && {_edit getVariable ["axr_focus", false]}) then {[_display, _name, ctrlText _edit, "close"] call axr_fnc_setText};
    } forEach (_display getVariable ["axr_rows", []]);
    [] call axr_fnc_setFlush;   // [] : a call without arguments would hand on the display
}];
[_display] call axr_fnc_setRefresh;
ctrlSetFocus _close;
