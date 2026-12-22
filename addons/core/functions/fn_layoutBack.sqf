/*
 * axr_fnc_layoutBack - keeps frame (5) and background (6) of the right list as wide as the list. ACE puts both back at
 * its own x and width whenever the right side changes between attachments and container (TOGGLE_RIGHT_PANEL_* in its
 * defines.hpp) and gives them another height, so only x and width are ours. Called every frame by axr_fnc_tick and by
 * axr_fnc_layoutWidth.
 */
private _ars = axr_ars;
private _display = _ars getOrDefault ["display", displayNull];
private _base = _ars get "base";
if (isNull _display || {isNil "_base"}) exitWith {};
private _dr = _ars getOrDefault ["dR", 0];
{
    private _ctrl = _display displayCtrl _x;
    private _b = _base get _x;
    if (isNull _ctrl || {isNil "_b"}) then {continue};
    private _pos = ctrlPosition _ctrl;
    private _x0 = (_b select 0) - _dr;
    private _w = (_b select 2) + _dr;
    if (abs ((_pos select 0) - _x0) > 0.0001 || {abs ((_pos select 2) - _w) > 0.0001}) then {
        _ctrl ctrlSetPosition [_x0, _pos select 1, _w, _pos select 3];
        _ctrl ctrlCommit 0;
    };
} forEach [5, 6];
