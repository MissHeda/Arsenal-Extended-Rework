/*
 * axr_fnc_layoutBack - keeps frame (5) and background (6) of the right list as high as our list area, and the load bar
 * (7) above the option panel. ACE sets 5 and 6 back whenever the right side changes between attachments and container
 * (TOGGLE_RIGHT_PANEL_* in its defines.hpp). Called every frame by axr_fnc_tick and by axr_fnc_layoutApply.
 */
private _ars = axr_ars;
private _display = _ars getOrDefault ["display", displayNull];
private _base = _ars get "base";
private _bottom = _ars get "bottom";
if (isNull _display || {isNil "_base"} || {isNil "_bottom"}) exitWith {};
private _fnc_keep = {
    params ["_idc", "_y", "_h"];
    private _b = _base get _idc;
    if (isNil "_b") exitWith {};
    private _ctrl = _display displayCtrl _idc;
    private _pos = ctrlPosition _ctrl;
    if (abs ((_pos select 1) - _y) < 0.0001 && {abs ((_pos select 3) - _h) < 0.0001}) exitWith {};
    _ctrl ctrlSetPosition [_b select 0, _y, _b select 2, _h];
    _ctrl ctrlCommit 0;
};
{
    private _y = (_base getOrDefault [_x, [0, 0]]) select 1;
    [_x, _y, _bottom - _y] call _fnc_keep;
} forEach [5, 6];
private _load = (_base getOrDefault [7, [0, 0, 0, 0]]) select 3;
[7, _bottom - _load - ((_ars get "right") getOrDefault ["below", 0]), _load] call _fnc_keep;
call axr_fnc_layoutBars;
