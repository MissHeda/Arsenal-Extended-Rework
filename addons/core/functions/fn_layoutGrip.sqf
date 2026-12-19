/*
 * axr_fnc_layoutGrip - a grip was pressed with the left mouse button (MouseButtonDown: a key on a focused grip does
 * not count): starts dragging it from where it is now. A double click (MouseButtonDblClick: the game reports the
 * second press of a fast double click only so, measured in the in-game test) or a second press within 0.4 s puts
 * that size back to ACE's / Arsenal Extended's.
 * Arguments: 0: grip <CONTROL>  1: mouse button <NUMBER>  2: mouse x <NUMBER>  3: mouse y <NUMBER>
 *            4: double click <BOOL> (default false)
 */
params [["_grip", controlNull, [controlNull]], ["_button", -1], ["_mx", 0], ["_my", 0], ["_double", false, [false]]];
if (isNull _grip || {_button != 0} || {!axr_enableLayout}) exitWith {};
private _ars = axr_ars;
_grip getVariable ["axr_grip", []] params [["_kind", ""], ["_side", ""]];
private _i = ["left", "right"] find _side;
if (_i < 0) exitWith {};
private _last = _grip getVariable ["axr_pressed", -1];
_grip setVariable ["axr_pressed", diag_tickTime];
if (_double || {diag_tickTime - _last < 0.4}) exitWith {
    _ars set ["drag", []];
    _grip setVariable ["axr_pressed", -1];
    (axr_layout select ([3, 4] select (_kind == "w"))) set [_i, -1];
    _ars set ["layoutDirty", true];
    if (_kind == "w") then {call axr_fnc_layoutWidth} else {[_side] call axr_fnc_uiLayout};
};
// start value: the size shown now (a default size has no stored number); the drag adds the mouse's way to it
private _start = if (_kind == "w") then {([] call axr_fnc_layoutLimits) select _i} else {(_ars get _side) getOrDefault ["height", 12]};
// [kind, side, inputMouse saw the button, mouse x / y at the press, start size, moved at least one grid step]
_ars set ["drag", [_kind, _side, false, [_my, _mx] select (_kind == "w"), _start, false]];
