/*
 * axr_fnc_layoutWidth - puts the two item lists of the ACE Arsenal at the width of the layout and lays both option
 * panels out again (also their height and what is folded).
 * The left list grows to the right, the right list to the left; ACE's default (80 grid) is the narrowest. Moved with
 * the list are the controls ACE places along it: frame, background, sort and direction combos, search bar and its
 * button; the stats page buttons beside the left list move along with it; the checklist's "Mods" field follows the
 * direction combo. The boxes in the bottom row (weight 8, item info 11) stay where ACE put them: ACE's
 * button bar (Hide ... Close) fills the room between them, a wider box would cover its buttons. Starting point is always the
 * position ACE gave them when the Arsenal opened (axr_fnc_arsenalOpened), so nothing adds up.
 * ACE puts its stats and actions boxes back at their x on every selection: axr_fnc_tick moves them along (dx "dL").
 */
private _ars = axr_ars;
private _display = _ars getOrDefault ["display", displayNull];
private _base = _ars get "base";
if (isNull _display || {isNil "_base"}) exitWith {};
private _gw = pixelW * pixelGridNoUIScale * 0.25;
if (!finite _gw || {_gw <= 0}) exitWith {};

([] call axr_fnc_layoutLimits) params ["_wl", "_wr"];
private _dl = (_wl - 80) * _gw;
private _dr = (_wr - 80) * _gw;
_ars set ["dL", _dl];
_ars set ["dR", _dr];

// [IDC, dx factor, dw factor] of the base position; d = how much wider than ACE's list
private _fnc_move = {
    params ["_ctrl", "_pos", "_d", "_fx", "_fw"];
    if (isNull _ctrl || {isNil "_pos"}) exitWith {};
    _pos params ["_x", "_y", "_w", "_h"];
    _ctrl ctrlSetPosition [_x + _fx * _d, _y, _w + _fw * _d, _h];
    _ctrl ctrlCommit 0;
};
{
    _x params ["_idc", "_fx", "_fw"];
    [_display displayCtrl _idc, _base get _idc, _dl, _fx, _fw] call _fnc_move;
} forEach [[3, 0, 1], [4, 0, 1], [16, 0, 0.5], [18, 0, 1], [41, 1, 0], [52, 1, 0], [53, 1, 0], [54, 1, 0]];
[_ars getOrDefault ["gear", controlNull], _base get "gear", _dl, 1, 0] call _fnc_move;
{
    _x params ["_idc", "_fx", "_fw"];
    [_display displayCtrl _idc, _base get _idc, _dr, _fx, _fw] call _fnc_move;
} forEach [[7, -1, 1], [17, -1, 0.5], [19, -1, 1], [42, -1, 0]];
// frame and background: ACE changes their height with the tab and puts them back at its own width then
call axr_fnc_layoutBack;
// the load bar below the right list is a group: its background and bar grow with it
private _loadBar = _display displayCtrl 7;
if (!isNull _loadBar) then {
    {
        if (ctrlParentControlsGroup _x isEqualTo _loadBar) then {
            private _p = ctrlPosition _x;
            _p set [2, _wr * _gw];
            _x ctrlSetPosition _p;
            _x ctrlCommit 0;
        };
    } forEach allControls _display;
};

// direction combos: parked off screen by the checklist while its sort is chosen; then only the checklist's copy moves
private _parked = _display getVariable ["axr_cl_parked", [false, false]];
private _dirPos = _display getVariable ["axr_cl_dirPos", []];
private _fields = _display getVariable ["axr_cl_fields", []];
{
    _x params ["_idc", "_d", "_fx", "_side"];
    private _old = _base get _idc;
    if (isNil "_old") then {continue};
    _old params ["_x", "_y", "_w", "_h"];
    private _pos = [_x + _fx * _d, _y, _w + 0.5 * _d, _h];
    if !(_parked param [_side, false]) then {
        private _ctrl = _display displayCtrl _idc;
        _ctrl ctrlSetPosition _pos;
        _ctrl ctrlCommit 0;
    };
    if (count _dirPos == 2) then {
        _dirPos set [_side, _pos];
        (_fields param [_side, []]) params [["_back", controlNull], ["_arrow", controlNull], ["_btn", controlNull]];
        _pos params ["_px", "_py", "_pw", "_ph"];
        {
            _x params ["_ctrl", "_p"];
            if (!isNull _ctrl) then {_ctrl ctrlSetPosition _p; _ctrl ctrlCommit 0};
        } forEach [[_back, _pos], [_arrow, [_px + _pw - _ph, _py, _ph, _ph]], [_btn, _pos]];
    };
} forEach [[161, _dl, 0.5, 0], [171, _dr, -0.5, 1]];

// lists: the snapshots the panels lay out from (the right side has one per list, and the one in use)
private _left = _ars get "left";
private _right = _ars get "right";
{
    _x params ["_orig", "_idc", "_d", "_fx"];
    private _b = _base get _idc;
    if (!isNil "_orig" && {!isNil "_b"}) then {
        _orig set [0, (_b select 0) + _fx * _d];
        _orig set [2, (_b select 2) + _d];
    };
} forEach [
    [_left get "orig", 13, _dl, 0],
    [_right get "orig14", 14, _dr, -1],
    [_right get "orig15", 15, _dr, -1],
    [_right get "orig", [14, 15] select ((_right get "list") isEqualTo (_display displayCtrl 15)), _dr, -1]
];
// the right list that is not in use keeps its height, only x and width follow
{
    private _ctrl = _display displayCtrl _x;
    if ((_right get "list") isNotEqualTo _ctrl) then {
        private _o = _right get ("orig" + str _x);
        private _p = ctrlPosition _ctrl;
        _ctrl ctrlSetPosition [_o select 0, _p select 1, _o select 2, _p select 3];
        _ctrl ctrlCommit 0;
    };
} forEach [14, 15];
["left"] call axr_fnc_uiLayout;
["right"] call axr_fnc_uiLayout;

// grips at the inner edge of each list, over the full height of the list area
private _gh = pixelH * pixelGridNoUIScale * 0.25;
{
    _x params ["_grip", "_gx"];
    if (!isNull _grip) then {
        private _strip = [_gx, safeZoneY + 14 * _gh, 1.8 * _gw, safeZoneH - 24 * _gh];
        _grip setVariable ["axr_strip", _strip];
        // the one being dragged covers the screen (axr_fnc_dragIcon)
        if ((_ars getOrDefault ["gripFull", controlNull]) isNotEqualTo _grip) then {
            _grip ctrlSetPosition _strip;
            _grip ctrlCommit 0;
        };
    };
} forEach [
    [_ars getOrDefault ["gripWleft", controlNull], safeZoneX + (13 + _wl) * _gw],
    [_ars getOrDefault ["gripWright", controlNull], safeZoneX + safeZoneW - (13 + _wr + 1.8) * _gw]
];
