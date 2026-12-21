/*
 * axr_fnc_uiLayout - places the controls of a panel and sizes list and panel.
 * Measures as in Arsenal Extended: header up to 12 grid (label 7, author 5; an empty line takes no room, at least
 * 5 for the fold button), title 6, values 20 x 10 grid (four per row in ACE's list
 * width, more in a wider list), text box 8, 2 grid between blocks; the panel is at most 120 grid (and at most half
 * the list) high, the rest scrolls.
 * Layout of the player (axr_layout, only with axr_enableLayout): folded blocks show their title only, a folded
 * panel its header only; a height set with the grip replaces the 120 / half-list cap (the list keeps 30 grid).
 * Arguments: 0: side <STRING>
 */
params ["_side"];
private _st = axr_ars get _side;
private _group = _st get "group";
private _list = _st get "list";
private _orig = _st get "orig";
private _grip = _st getOrDefault ["gripH", controlNull];
private _gw = pixelW * pixelGridNoUIScale * 0.25;
private _gh = pixelH * pixelGridNoUIScale * 0.25;
if (!finite _gw || {!finite _gh} || {_gh <= 0} || {_gw <= 0}) exitWith {};

if (isNil {_st get "rec"}) exitWith {
    _list ctrlSetPosition _orig;
    _list ctrlCommit 0;
    _group ctrlShow false;
    _group ctrlSetPosition [_orig select 0, (_orig select 1) + (_orig select 3), _orig select 2, 0];
    _group ctrlCommit 0;
    _st set ["height", 0];
    _st set ["gripOn", false];
    _grip ctrlShow false;
    (_st getOrDefault ["sep", controlNull]) ctrlShow false;
    if (_side == "left") then {aceax_arsenal_adjustedHeight = 0};
};

// shown before its controls are: ctrlShow true on a controls group shows every control in it again (measured in
// the in-game test: folded values came back). Hidden while its list is (axr_fnc_tick lays it out when it shows it).
private _visible = ctrlShown _list && {ctrlFade _list < 0.5} && {!(axr_ars getOrDefault ["loadouts", false])};
if (_visible) then {
    if (!ctrlShown _group) then {_group ctrlShow true};
} else {
    _group ctrlShow false;
};
private _layout = if (axr_enableLayout) then {axr_layout} else {[] call axr_fnc_layoutClean};
private _i = ["left", "right"] find _side;
private _panelFolded = (_layout select 2) select _i;
private _foldedKeys = _layout select 1;
private _w = _orig select 2;
private _cols = (floor (_w / (20 * _gw) + 0.001)) max 1;
private _idcGroup = _st get "idcGroup";
// header: an empty label or author line takes no room (Arsenal Extended kept 7 grid for an empty label: the gap
// above the panel Mia reported 2026-12-21)
private _label = _group controlsGroupCtrl (_idcGroup + 1);
private _author = _group controlsGroupCtrl (_idcGroup + 2);
private _labelH = [0, 7] select (ctrlText _label != "");
private _authorH = [0, 5] select (ctrlText _author != "");
_label ctrlShow (_labelH > 0);
_label ctrlSetPosition [0, 0, _w, (_labelH max 1) * _gh];
_label ctrlCommit 0;
_author ctrlShow (_authorH > 0);
_author ctrlSetPosition [0, _labelH * _gh, _w, (_authorH max 1) * _gh];
_author ctrlCommit 0;
private _headH = (_labelH + _authorH) max 5;
private _headFold = _st getOrDefault ["headFold", controlNull];
_headFold ctrlSetPosition [0, 0, _w, _headH * _gh];
_headFold ctrlSetText (["", "+"] select _panelFolded);
_headFold ctrlShow axr_enableLayout;
_headFold ctrlCommit 0;

private _y = _headH + 1;
{
    _x params ["_title", "_cells", "_edit", ["_fold", controlNull]];
    private _showTitle = !_panelFolded;
    private _folded = (_fold getVariable ["axr_fold", []]) param [1, ""] in _foldedKeys;
    private _showValues = _showTitle && {!_folded};
    // hidden controls stand at the top, inside the header: they must not stretch the scroll range
    private _ty = [0, _y * _gh] select _showTitle;
    _title ctrlShow _showTitle;
    // 6 high for a 5 grid font: at the font's own height the descenders were cut (Arsenal Extended too)
    _title ctrlSetPosition [0, _ty, _w, 6 * _gh];
    _title ctrlCommit 0;
    _fold ctrlShow (_showTitle && {axr_enableLayout});
    _fold ctrlSetText (["", "+"] select _folded);
    _fold ctrlSetPosition [0, _ty, _w, 5 * _gh];
    _fold ctrlCommit 0;
    if (_showTitle) then {_y = _y + 6};
    if (!isNull _edit) then {
        private _cover = _edit getVariable ["axr_cover", controlNull];
        _edit setVariable ["axr_folded", !_showValues];
        _edit ctrlShow _showValues;
        // the cover only stands over a text box that is shown and greyed (axr_fnc_uiRefresh)
        _cover ctrlShow (_showValues && {_cover getVariable ["axr_blocked", false]});
        private _ey = [0, _y * _gh] select _showValues;
        _cover ctrlSetPosition [0, _ey, _w min (80 * _gw), 8 * _gh];
        _cover ctrlCommit 0;
        _edit ctrlSetPosition [0, _ey, _w min (80 * _gw), 8 * _gh];
        _edit ctrlCommit 0;
        if (_showValues) then {_y = _y + 8};
    } else {
        private _col = 0;
        {
            {
                _x ctrlShow _showValues;
                _x ctrlSetPosition ([[0, 0], [_col * 20 * _gw, _y * _gh]] select _showValues);
                _x ctrlCommit 0;
            } forEach _x;
            if (_showValues) then {
                _col = _col + 1;
                if (_col == _cols) then {
                    _col = 0;
                    _y = _y + 10;
                };
            };
        } forEach _cells;
        if (_col != 0) then {_y = _y + 10};
    };
    if (_showTitle) then {_y = _y + 2};
} forEach (_st get "blocks");

private _listH = (_orig select 3) / _gh;
private _cap = ((_layout select 3) select _i);
_cap = if (_cap < 0) then {120 min (0.5 * _listH)} else {_cap min ((_listH - 30) max 12)};
private _height = (_y + 1) min _cap;
_st set ["height", _height];
if (_side == "left") then {aceax_arsenal_adjustedHeight = _height};
_list ctrlSetPosition [_orig select 0, _orig select 1, _w, (_orig select 3) - (_height + 4) * _gh];
_list ctrlCommit 0;
_group ctrlSetPosition [_orig select 0, (_orig select 1) + (_orig select 3) - _height * _gh, _w, _height * _gh];
_group ctrlCommit 0;
// the grip for the panel height: the 4 grid gap between list and panel
_grip ctrlSetPosition [_orig select 0, (_orig select 1) + (_orig select 3) - (_height + 4) * _gh, _w, 4 * _gh];
_grip ctrlCommit 0;
_st set ["gripOn", true];
// a thin line in the middle of that gap separates list and panel, also without the layout feature
private _sep = _st getOrDefault ["sep", controlNull];
private _sepH = ((round (0.3 * _gh / pixelH)) max 1) * pixelH;
_sep ctrlSetPosition [_orig select 0, (_orig select 1) + (_orig select 3) - (_height + 2) * _gh - 0.5 * _sepH, _w, _sepH];
_sep ctrlCommit 0;
_sep ctrlShow ctrlShown _group;
