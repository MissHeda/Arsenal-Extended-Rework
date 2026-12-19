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
getMousePosition call axr_fnc_layoutDragTo;
