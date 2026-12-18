/*
 * axr_fnc_layoutGrip - a grip was pressed: starts dragging it; a second press within 0.4 s puts that size back to
 * ACE's / Arsenal Extended's (the grips are plain buttons, which report no double click of their own).
 * Arguments: 0: grip <CONTROL>
 */
params [["_grip", controlNull, [controlNull]]];
if (isNull _grip || {!axr_enableLayout}) exitWith {};
private _ars = axr_ars;
_grip getVariable ["axr_grip", []] params [["_kind", ""], ["_side", ""]];
private _i = ["left", "right"] find _side;
if (_i < 0) exitWith {};
private _last = _grip getVariable ["axr_pressed", -1];
_grip setVariable ["axr_pressed", diag_tickTime];
if (diag_tickTime - _last < 0.4) exitWith {
    _ars set ["drag", []];
    _grip setVariable ["axr_pressed", -1];
    (axr_layout select ([3, 4] select (_kind == "w"))) set [_i, -1];
    _ars set ["layoutDirty", true];
    if (_kind == "w") then {call axr_fnc_layoutWidth} else {[_side] call axr_fnc_uiLayout};
};
_ars set ["drag", [_kind, _side, false]];
