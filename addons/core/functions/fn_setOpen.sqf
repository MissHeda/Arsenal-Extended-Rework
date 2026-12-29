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
// settings on the left, the preview box on the right (axr_fnc_setPreview)
private _w = 250 min (safeZoneW / _gw - 6);
private _wBox = 0.5 * _w - 2;
private _wAll = _w;

// [section], [setting, text box], [size, false, least, most] or [setting, false, 0, 0, belongs to the one above it]; auto-detection, whitelist and blacklists stand last, with a
// line and some distance (Mia 2026-12-25)
private _plan = [
    ["STR_axr_sub_arsenal"],
    ["axr_enableArsenal", false], ["axr_enableRightPanel", false], ["axr_enableContainerGroups", false],
    ["axr_showIcon", false], ["axr_showLabel", false], ["axr_showTick", false], ["axr_showBorder", false], ["axr_showStripes", false],
    ["axr_enableChecklist", false], ["axr_keepSort", false],
    ["axr_rememberSort", false, 0, 0, true], ["axr_sortPerTab", false, 0, 0, true], ["axr_searchAll", false], ["axr_catOneClick", false],
    ["axr_imageScale", false, 0.7, 2],
    ["STR_axr_sub_other"],
    ["axr_enableIngame", false], ["axr_zeus", false], ["axr_zeusObjects", false], ["axr_debug", false],
    ["-"],
    ["STR_axr_sub_auto"],
    ["axr_enableAuto", false], ["axr_whitelistGroup", true], ["axr_blacklistAuto", true], ["axr_blacklistGroup", true]
];
private _content = 1;
{_content = _content + (if (count _x == 1) then {[8, 9] select (_x select 0 == "-")} else {[7, 14] select (_x select 1)})} forEach _plan;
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

// preview box: title, two pictures with off / on above them, a sentence or two
private _bx = _x0 + (_w - _wBox - 2) * _gw;
private _side = (_wBox - 6) / 2;
private _by = _y0 + 10 * _gh;
private _sideH = _side min (_h - 70);
["axr_ui_setPlate", [_bx, _by, _wBox, _h - 21]] call _fnc_ctrl;
private _boxTitle = ["axr_ui_setTitle", [_bx + 1 * _gw, _by + 1 * _gh, _wBox - 2, 7]] call _fnc_ctrl;
private _pictures = [];
private _words = [];
{
    private _px = _bx + _x * _gw;
    _words pushBack (["axr_ui_setWord", [_px, _by + 9 * _gh, _side, 6]] call _fnc_ctrl);
    _pictures pushBack (["axr_ui_setPicture", [_px, _by + 16 * _gh, _side, _sideH]] call _fnc_ctrl);
} forEach [2, 4 + _side];
private _boxText = ["axr_ui_setText", [_bx + 1 * _gw, _by + 9 * _gh, _wBox - 2, 60]] call _fnc_ctrl;
private _tx = _bx + 1 * _gw;
private _tw = (_wBox - 2) * _gw;
_display setVariable ["axr_previewCtrls", [_boxTitle, _pictures, _words, _boxText, [
    [_tx, _by + 9 * _gh, _tw, (_h - 31) * _gh],
    [_tx, _by + (19 + _sideH) * _gh, _tw, (_h - 41 - _sideH) * _gh]
]]];
// the mouse on a setting, whichever part of its row
private _fnc_hover = {
    params ["_ctrl", "_name"];
    _ctrl setVariable ["axr_hover", _name];
    _ctrl ctrlAddEventHandler ["MouseEnter", {
        params ["_c"];
        private _display = ctrlParent _c;
        _display setVariable ["axr_hoverCtrl", _c];
        [_display, _c getVariable "axr_hover"] call axr_fnc_setPreview;
    }];
    _ctrl ctrlAddEventHandler ["MouseExit", {
        params ["_c"];
        private _display = ctrlParent _c;
        if ((_display getVariable ["axr_hoverCtrl", controlNull]) isNotEqualTo _c) exitWith {};   // already on another one
        _display setVariable ["axr_hoverCtrl", controlNull];
        // between two rows are a few pixels: the box stays until the mouse is really gone
        _display spawn {
            disableSerialization;
            uiSleep 0.2;
            if (!isNull _this && {isNull (_this getVariable ["axr_hoverCtrl", controlNull])}) then {[_this, ""] call axr_fnc_setPreview};
        };
    }];
};
_w = _w - _wBox - 4;   // the settings' part from here on

private _group = _display ctrlCreate ["RscControlsGroupNoHScrollbars", -1];
_group ctrlSetPosition [_x0, _y0 + 8 * _gh, _w * _gw, (_h - 26) * _gh];
_group ctrlCommit 0;
private _rows = [];
private _y = 1;
{
    _x params ["_name", ["_isText", false], ["_min", 0], ["_max", 0], ["_sub", false]];
    if (_name == "-") then {
        ["axr_ui_line", [2 * _gw, (_y + 5) * _gh, _w - 8, 0.4], _group] call _fnc_ctrl;
        _y = _y + 9;
        continue;
    };
    if (count _x == 1) then {
        private _title = ["axr_ui_setTitle", [2 * _gw, _y * _gh, _w - 8, 7], _group] call _fnc_ctrl;
        _title ctrlSetText localize _name;
        _y = _y + 8;
    } else {
        private _check = controlNull;
        private _edit = controlNull;
        private _in = [0, 7] select _sub;   // set in below the setting it belongs to
        private _label = [
            ["axr_ui_setLabel", "axr_ui_setLabelText"] select (_isText || {_max > 0}),
            [(_in + ([10, 2] select _isText)) * _gw, _y * _gh, _w - _in - ([16, 8] select _isText), 6.5],
            _group
        ] call _fnc_ctrl;
        _label setVariable ["axr_name", _name];
        if (_max > 0) then {
            // a size in steps of 10 %; the label shows the value (axr_fnc_setRefresh)
            _label ctrlSetPosition [18 * _gw, _y * _gh, (_w - 24) * _gw, 6.5 * _gh];
            _label ctrlCommit 0;
            {
                _x params ["_sign", "_step", "_bx"];
                private _b = ["axr_ui_setClose", [_bx * _gw, (_y + 0.25) * _gh, 6, 6], _group] call _fnc_ctrl;
                _b ctrlSetText _sign;
                _b setVariable ["axr_step", [_name, _step, _min, _max]];
                [_b, _name] call _fnc_hover;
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
        if (!_isText && {_max == 0}) then {
            _check = ["axr_ui_setCheck", [(3 + _in) * _gw, (_y + 0.25) * _gh, 6, 6], _group] call _fnc_ctrl;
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
        {if (!isNull _x) then {[_x, _name] call _fnc_hover}} forEach [_label, _check, _edit];
        _y = _y + ([7, 14] select _isText);
    };
} forEach _plan;
_display setVariable ["axr_rows", _rows];

private _note = ["axr_ui_setNote", [_x0 + 2 * _gw, _y0 + (_h - 17.5) * _gh, _w - 4, 16]] call _fnc_ctrl;
_display setVariable ["axr_note", _note];
_note ctrlSetText (call axr_fnc_groupSay);
private _close = ["axr_ui_setClose", [_x0 + (_wAll - 30) * _gw, _y0 + (_h - 9) * _gh, 28, 7]] call _fnc_ctrl;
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
[_display, ""] call axr_fnc_setPreview;
ctrlSetFocus _close;
