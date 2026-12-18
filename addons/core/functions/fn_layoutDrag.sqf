/*
 * axr_fnc_layoutDrag - one frame of dragging a grip (called by axr_fnc_tick while axr_ars "drag" is set).
 * Follows the mouse with whole grid steps. Ends when the left button is let go: the display's MouseButtonUp
 * (axr_fnc_arsenalOpened), the grip's own click, or inputMouse once it has seen the button down.
 * Drag state: [kind "w" | "h", side, inputMouse has seen the button <BOOL>]
 */
private _ars = axr_ars;
private _drag = _ars getOrDefault ["drag", []];
if (_drag isEqualTo []) exitWith {};
_drag params ["_kind", "_side", "_seen"];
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

if (_kind == "w") then {
    private _w = round (if (_i == 0) then {(_mx - safeZoneX) / _gw - 13} else {(safeZoneX + safeZoneW - _mx) / _gw - 13});
    ([_side] call axr_fnc_layoutLimits) params ["_min", "_max"];
    _w = (_w max _min) min _max;
    if (_w <= 80) then {_w = -1};   // back at ACE's width: stored as "default"
    private _widths = axr_layout select 4;
    if (_w != (_widths select _i)) then {
        _widths set [_i, _w];
        _ars set ["layoutDirty", true];
        call axr_fnc_layoutWidth;
    };
} else {
    private _st = _ars get _side;
    private _orig = _st get "orig";
    // the grip sits in the 4 grid gap above the panel: the panel top is 2 grid below the mouse
    private _h = round (((_orig select 1) + (_orig select 3) - _my) / _gh - 2);
    private _max = ((_orig select 3) / _gh - 30) max 12;
    _h = (_h max 12) min _max;
    private _heights = axr_layout select 3;
    if (_h != (_heights select _i)) then {
        _heights set [_i, _h];
        _ars set ["layoutDirty", true];
        [_side] call axr_fnc_uiLayout;
    };
};
