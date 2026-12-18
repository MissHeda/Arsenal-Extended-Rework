/*
 * axr_fnc_layoutDrag - one frame of dragging a grip (called by axr_fnc_tick while axr_ars "drag" is set).
 * Size = size at the press + the mouse's way since, in whole grid steps; nothing is changed (or stored) until the
 * mouse has moved one grid step, so a plain click on a grip changes nothing. Ends when the left button is let go:
 * the display's MouseButtonUp (axr_fnc_arsenalOpened), the grip's own click, or inputMouse once it has seen the
 * button down.
 * Drag state: see axr_fnc_layoutGrip.
 */
private _ars = axr_ars;
private _drag = _ars getOrDefault ["drag", []];
if (_drag isEqualTo []) exitWith {};
_drag params ["_kind", "_side", "_seen", "_from", "_start", "_moved"];
private _button = inputMouse 0;
if (_button > 0) then {_seen = true; _drag set [2, true]};
if ((_seen && {_button == 0}) || {!axr_enableLayout}) exitWith {_ars set ["drag", []]};
// ACE's camera would turn with the mouse: its press was given to us
if (!isNil "ace_arsenal_mouseButtonState") then {ace_arsenal_mouseButtonState set [0, []]};

private _gw = pixelW * pixelGridNoUIScale * 0.25;
private _gh = pixelH * pixelGridNoUIScale * 0.25;
if (!finite _gw || {!finite _gh} || {_gw <= 0} || {_gh <= 0}) exitWith {};
getMousePosition params ["_mx", "_my"];
private _i = ["left", "right"] find _side;
if (_i < 0) exitWith {_ars set ["drag", []]};

private _way = switch (true) do {
    case (_kind == "h"): {(_from - _my) / _gh};
    case (_i == 0): {(_mx - _from) / _gw};
    default {(_from - _mx) / _gw};
};
if (!_moved && {abs _way < 1}) exitWith {};
_drag set [5, true];
private _size = round (_start + _way);

if (_kind == "w") then {
    ([_side] call axr_fnc_layoutLimits) params ["_min", "_max"];
    _size = (_size max _min) min _max;
    if (_size <= 80) then {_size = -1};   // back at ACE's width: stored as "default"
    private _widths = axr_layout select 4;
    if (_size != (_widths select _i)) then {
        _widths set [_i, _size];
        _ars set ["layoutDirty", true];
        call axr_fnc_layoutWidth;
    };
} else {
    private _st = _ars get _side;
    private _orig = _st get "orig";
    _size = (_size max 12) min (((_orig select 3) / _gh - 30) max 12);
    private _heights = axr_layout select 3;
    private _panel = axr_layout select 2;
    private _changed = false;
    // a folded panel that is pulled open is no longer folded
    if (_panel select _i) then {_panel set [_i, false]; _changed = true};
    if (_size != (_heights select _i)) then {_heights set [_i, _size]; _changed = true};
    if (_changed) then {
        _ars set ["layoutDirty", true];
        [_side] call axr_fnc_uiLayout;
    };
};
