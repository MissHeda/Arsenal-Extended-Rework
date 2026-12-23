/*
 * axr_fnc_layoutApply - our places for ACE's controls around the two item lists, then both option panels.
 *  - search bar, magnifier and gear in one line
 *  - both sides end at the same height: ACE's weight field (8) gets the height of the item info (11) opposite, 12 grid,
 *    and the left list ends above it
 *  - in the container view the load bar (7) stands between list and option panel (axr_fnc_uiLayout, axr_fnc_layoutBack)
 * Starting point is always the position ACE gave them when the Arsenal opened, so nothing adds up.
 */
private _ars = axr_ars;
private _display = _ars getOrDefault ["display", displayNull];
private _base = _ars get "base";
if (isNull _display || {isNil "_base"}) exitWith {};
private _gh = pixelH * pixelGridNoUIScale * 0.25;
if (!finite _gh || {_gh <= 0}) exitWith {};
private _fnc_place = {
    params ["_ctrl", "_pos"];
    if (isNull _ctrl || {isNil "_pos"}) exitWith {};
    _ctrl ctrlSetPosition _pos;
    _ctrl ctrlCommit 0;
};
{[_display displayCtrl _x, _base get _x] call _fnc_place} forEach [18, 41];
[_ars getOrDefault ["gear", controlNull], _base get "gear"] call _fnc_place;

// both list areas: from ACE's top to just above the 12 grid high boxes in the bottom row
private _bottom = safeZoneY + safeZoneH - 14.5 * _gh;
_ars set ["bottom", _bottom];
private _weight = _base get 8;
if (!isNil "_weight") then {
    private _ctrl = _display displayCtrl 8;
    [_ctrl, [_weight select 0, safeZoneY + safeZoneH - 14 * _gh, _weight select 2, 12 * _gh]] call _fnc_place;
    {
        if (ctrlParentControlsGroup _x isEqualTo _ctrl) then {
            private _p = ctrlPosition _x;
            _p set [3, 12 * _gh];
            [_x, _p] call _fnc_place;
        };
    } forEach allControls _display;
};
{
    private _p = _base get _x;
    if (!isNil "_p") then {[_display displayCtrl _x, [_p select 0, _p select 1, _p select 2, _bottom - (_p select 1)]] call _fnc_place};
} forEach [3, 4];
{
    if (!isNil "_x") then {_x set [3, _bottom - (_x select 1)]};
} forEach [(_ars get "left") get "orig", (_ars get "right") get "orig", (_ars get "right") get "orig14", (_ars get "right") get "orig15"];
["left"] call axr_fnc_uiLayout;
["right"] call axr_fnc_uiLayout;
call axr_fnc_layoutBack;
