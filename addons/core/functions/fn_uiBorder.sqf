/*
 * axr_fnc_uiBorder - white border of one pixel around a value, as Arsenal Extended's checked.paa draws it (setting, off
 * by default). Four plates on whole pixels: a frame control (ST_FRAME) spreads its line over two and comes out grey
 * (measured 2026-12-24). Created when first needed; empty instead of hidden, because ctrlShow true on the panel's group
 * shows every control in it again.
 * Arguments: 0: button of the value <CONTROL>  1: chosen (left out: as before) <BOOL>  2: not folded away (left out: as before) <BOOL>
 */
params [["_button", controlNull, [controlNull]], "_chosen", "_open"];
if (isNull _button) exitWith {};
if (!isNil "_chosen") then {_button setVariable ["axr_chosen", _chosen]};
if (!isNil "_open") then {_button setVariable ["axr_open", _open]};
private _strips = _button getVariable ["axr_border", []];
private _on = axr_showBorder && {_button getVariable ["axr_chosen", false]} && {_button getVariable ["axr_open", true]};
if (_strips isEqualTo []) then {
    if (!_on) exitWith {};
    private _display = ctrlParent _button;
    private _group = ctrlParentControlsGroup _button;
    _strips = [0, 0, 0, 0] apply {_display ctrlCreate ["axr_ui_border", -1, _group]};
    {_x ctrlEnable false} forEach _strips;
    _button setVariable ["axr_border", _strips];
    (_button getVariable ["axr_ctrls", []]) append _strips;   // deleted with the panel's other controls
};
(ctrlPosition _button) params ["_x0", "_y0", "_w", "_h"];
private _places = [[0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0]];
if (_on) then {
    _places = [[_x0, _y0, _w, pixelH], [_x0, _y0 + _h - pixelH, _w, pixelH], [_x0, _y0, pixelW, _h], [_x0 + _w - pixelW, _y0, pixelW, _h]];
};
{
    _x ctrlSetPosition (_places select _forEachIndex);
    _x ctrlCommit 0;
} forEach _strips;
