/*
 * axr_fnc_layoutApply - our places for ACE's controls around the two item lists, then both option panels.
 *  - search bar, magnifier, catalogue and gear button in one line (axr_fnc_arsenalOpened)
 *  - both sides end at the same height: ACE's weight field (8) gets the height of the item info (11) opposite, 12 grid,
 *    and the left list ends above it; the weight stands in it like the item's name opposite (axr_fnc_layoutBars)
 *  - both lists of the right side at their place, also the one that is not on screen
 *  - in the container view the load bar (7) stands at the bottom, below list and option panel (axr_fnc_uiLayout, axr_fnc_layoutBack)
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
{[_display displayCtrl _x, _base get _x] call _fnc_place} forEach [18, 19, 41, 42];
[_ars getOrDefault ["gear", controlNull], _base get "gear"] call _fnc_place;

// both list areas: from ACE's top to just above the 12 grid high boxes in the bottom row
private _bottom = safeZoneY + safeZoneH - 14.5 * _gh;
_ars set ["bottom", _bottom];
private _weight = _base get 8;
if (!isNil "_weight") then {
    private _ctrl = _display displayCtrl 8;
    [_ctrl, [_weight select 0, safeZoneY + safeZoneH - 14 * _gh, _weight select 2, 12 * _gh]] call _fnc_place;
    // the same two lines as in the item info opposite: the value large, below it small and grey what it is
    {
        if (ctrlParentControlsGroup _x isEqualTo _ctrl && {ctrlIDC _x != 801}) then {
            if (ctrlText _x == "") then {
                [_x, [0, 0, _weight select 2, 12 * _gh]] call _fnc_place;
            } else {
                [_x, [0, 6 * _gh, _weight select 2, 5 * _gh]] call _fnc_place;
                _x ctrlSetFontHeight (5 * _gh);
                _x ctrlSetTextColor [1, 1, 1, 0.5];
                private _text = trim ctrlText _x;
                if (_text select [count _text - 1] == ":") then {_x ctrlSetText (_text select [0, count _text - 1])};
            };
        };
    } forEach allControls _display;
    (_display displayCtrl 801) ctrlSetFontHeight (5.5 * _gh);
    _ars deleteAt "weightText";
};
{
    private _p = _base get _x;
    if (!isNil "_p") then {[_display displayCtrl _x, [_p select 0, _p select 1, _p select 2, _bottom - (_p select 1)]] call _fnc_place};
} forEach [3, 4];
{
    if (!isNil "_x") then {_x set [3, _bottom - (_x select 1)]};
} forEach [(_ars get "left") get "orig", (_ars get "right") get "orig", (_ars get "right") get "orig14", (_ars get "right") get "orig15"];
// axr_fnc_uiLayout only places the list in use, and the magazines of a weapon never get there
{
    _x params ["_idc", "_pos", "_less"];
    if (!isNil "_pos") then {[_display displayCtrl _idc, [_pos select 0, _pos select 1, _pos select 2, (_pos select 3) - _less]] call _fnc_place};
} forEach [[14, (_ars get "right") get "orig14", 0], [15, (_ars get "right") get "orig15", 6.5 * _gh]];
["left"] call axr_fnc_uiLayout;
["right"] call axr_fnc_uiLayout;
call axr_fnc_layoutBack;
