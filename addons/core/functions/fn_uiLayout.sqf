/*
 * axr_fnc_uiLayout - places the controls of a panel and sizes list and panel.
 * The panel sits right below its list: a header bar with the model's name on
 * the left, its author small and grey on the right and the fold arrow, then a darker surface with the option blocks.
 * One spacing for all of it (grid units): inner margin 2 left / 2.5 right (6.5 when the panel scrolls: its bar is 5.5 wide), 2 above the first
 * and below the last block, block title 5 + 1 to its values, values 10 high with 1 between them, 3 between blocks.
 * Values fill the width: as many columns of at least 16.5 grid as fit (four in ACE's list width).
 * Height and least width of the values grow with the setting axr_imageScale.
 * The list ends on a whole row (ACE's rowHeight), the panel is exactly as high as its content.
 * The panel is at most 120 grid (and at most half the list) high, the rest scrolls. Folded blocks show their title, a
 * folded panel only its header bar.
 * Side "cat" (catalogue window): no list and no header bar, the blocks fill a fixed area ("orig") and scroll in it.
 * Arguments: 0: side <STRING>  1: room for the scroll bar <BOOL> (only the function itself, second pass)
 */
params ["_side", ["_scroll", false]];
private _st = axr_ars get _side;
private _group = _st get "group";
private _list = _st get "list";
private _orig = _st get "orig";
private _chrome = _st getOrDefault ["chrome", []];
private _headFold = _st getOrDefault ["headFold", controlNull];
private _gw = pixelW * pixelGridNoUIScale * 0.25;
private _gh = pixelH * pixelGridNoUIScale * 0.25;
if (!finite _gw || {!finite _gh} || {_gh <= 0} || {_gw <= 0}) exitWith {};

// container view: ACE's load bar stands at the bottom, below list and panel, as in ACE (axr_fnc_layoutBack places it)
private _isCat = _side == "cat";
private _table = !_isCat && {ctrlIDC _list == 15};
if (_table) then {
    _orig = +_orig;
    _orig set [3, (_orig select 3) - 6.5 * _gh];
};

// room for the squares left of the pictures (setting)
private _listInset = if (_isCat || {_side == "vehC"}) then {0} else {([ctrlIDC _list] call axr_fnc_iconInset) select 0};

if (isNil {_st get "rec"}) exitWith {
    if (_isCat) exitWith {_group ctrlShow false};
    private _wide = (_orig select 2) - _listInset;
    private _high = _orig select 3;
    // close to whole rows it is a matter of rounding whether the engine counts the last one (axr_fnc_listView): a pixel more than whole rows
    private _rowH = ([ctrlIDC _list] call axr_fnc_listMetrics) select 2;
    if (!_table && {_rowH > 0.002} && {abs (_high / _rowH - round (_high / _rowH)) * _rowH < 1.5 * pixelH}) then {_high = (round (_high / _rowH)) * _rowH + pixelH};
    if (!_table) then {_wide = [_list, _high, _wide] call axr_fnc_listWide};
    for "_i" from 1 to 2 do {   // twice: see below
        _list ctrlSetPosition [(_orig select 0) + _listInset, _orig select 1, _wide, _high];
        _list ctrlCommit 0;
    };
    if (_table) then {[_st getOrDefault ["window", axr_ars]] call axr_fnc_tableFit};
    _group ctrlShow false;
    _group ctrlSetPosition [_orig select 0, (_orig select 1) + (_orig select 3), _orig select 2, 0];
    _group ctrlCommit 0;
    _st set ["height", 0];
    _headFold ctrlShow false;
    {_x ctrlShow false} forEach _chrome;
    if (_side == "left") then {aceax_arsenal_adjustedHeight = 0};
};

// shown before its controls are: ctrlShow true on a controls group shows every control in it again (measured in
// the in-game test: folded values came back). Hidden while its list is (axr_fnc_tick lays it out when it shows it).
private _visible = _isCat || {ctrlShown _list && {ctrlFade _list < 0.5} && {!(axr_ars getOrDefault ["loadouts", false])}};
if (_visible) then {
    if (!ctrlShown _group) then {_group ctrlShow true};
} else {
    _group ctrlShow false;
};
private _layout = axr_layout;
private _i = parseNumber !(_side in ["left", "vehL"]);
private _panelFolded = !_isCat && {(_layout select 2) select _i};
private _foldedKeys = if (_isCat || {_side == "vehC"}) then {_st getOrDefault ["folded", []]} else {_layout select 1};
private _w = _orig select 2;
private _wg = _w / _gw;

// spacing, grid units
private _barH = 6;
private _padL = 2;
private _padR = [2.5, 6.5] select _scroll;
private _padV = 2;
private _titleH = 5;
private _titleGap = 1.5;
private _cellH = (10 * axr_imageScale) max 6;
private _gap = 1;
private _blockGap = 3;
private _avail = (_wg - _padL - _padR) max 10;
private _cols = (floor ((_avail + _gap) / (16.5 * axr_imageScale + _gap) + 0.001)) max 1;
if ("cols" in _st) then {_cols = _st get "cols"};
private _cellW = (_avail - (_cols - 1) * _gap) / _cols;

// label and author stay hidden in the group (their IDCs are kept for scripts); the header bar shows them
private _idcGroup = _st get "idcGroup";
private _labelText = ctrlText (_group controlsGroupCtrl (_idcGroup + 1));
private _authorText = ctrlText (_group controlsGroupCtrl (_idcGroup + 2));
// at the top and tiny: the engine counts hidden controls when it decides whether the group scrolls
{
    private _ctrl = _group controlsGroupCtrl (_idcGroup + _x);
    _ctrl ctrlShow false;
    _ctrl ctrlSetPosition [0, 0, _gw, _gh];
    _ctrl ctrlCommit 0;
} forEach [1, 2];

private _y = _padV;
private _lastGap = 0;
// the engine draws a text control's text 0.008 inside its edge: titles and name start that much further left, so the
// letters stand exactly above the values' edge
private _inset = 0.008;
{
    _x params ["_title", "_cells", "_edit", ["_fold", controlNull], ["_arrow", controlNull], ["_line", controlNull]];
    private _showTitle = !_panelFolded;
    private _folded = (_fold getVariable ["axr_fold", []]) param [1, ""] in _foldedKeys;
    private _showValues = _showTitle && {!_folded};
    // hidden controls stand at the top: they must not stretch the scroll range
    private _ty = [0, _y * _gh] select _showTitle;
    _title ctrlShow _showTitle;
    _title ctrlSetPosition [_padL * _gw - _inset, _ty, _avail * _gw, _titleH * _gh];
    _title ctrlCommit 0;
    _fold ctrlShow _showTitle;
    _arrow ctrlShow _showTitle;
    _arrow ctrlSetAngle [[0, -90] select _folded, 0.5, 0.5];
    // ends with the line and the values; the arrow of the header bar stands exactly above it
    _arrow ctrlSetPosition [(_padL + _avail - 3.2) * _gw, _ty + 0.5 * (_titleH - 3.2) * _gh, 3.2 * _gw, 3.2 * _gh];
    _arrow ctrlCommit 0;
    _line ctrlShow _showTitle;
    _line ctrlSetPosition [_padL * _gw, _ty + (_titleH + 0.2) * _gh * ([0, 1] select _showTitle), _avail * _gw, pixelH];
    _line ctrlCommit 0;
    _fold ctrlSetPosition [_padL * _gw, _ty, _avail * _gw, _titleH * _gh];
    _fold ctrlCommit 0;
    if (_showTitle) then {_y = _y + _titleH + ([_titleGap, 0.5] select _folded)};
    if (!isNull _edit) then {
        private _cover = _edit getVariable ["axr_cover", controlNull];
        _edit setVariable ["axr_folded", !_showValues];
        _edit ctrlShow _showValues;
        // the cover only stands over a text box that is shown and greyed (axr_fnc_uiRefresh)
        _cover ctrlShow (_showValues && {_cover getVariable ["axr_blocked", false]});
        private _pos = [[0, 0, 1 * _gw, 1 * _gh], [_padL * _gw, _y * _gh, (_avail min 80) * _gw, 7 * _gh]] select _showValues;
        _cover ctrlSetPosition _pos;
        _cover ctrlCommit 0;
        _edit ctrlSetPosition _pos;
        _edit ctrlCommit 0;
        if (_showValues) then {_y = _y + 7};
    } else {
        private _col = 0;
        {
            _x params ["_picture", "_check", "_button", ["_text", controlNull], ["_tile", controlNull]];
            if (_showValues) then {
                private _cx = _padL + _col * (_cellW + _gap);
                {
                    _x ctrlShow true;
                    _x ctrlSetPosition [_cx * _gw, _y * _gh, _cellW * _gw, _cellH * _gh];
                    _x ctrlCommit 0;
                } forEach [_tile, _picture, _text, _button];
                _check ctrlShow true;
                _check ctrlSetPosition [_cx * _gw, _y * _gh, 4 * _gw, 4 * _gh];   // tick of the chosen value
                _check ctrlCommit 0;
                _col = _col + 1;
                if (_col == _cols) then {
                    _col = 0;
                    _y = _y + _cellH + _gap;
                };
            } else {
                {
                    _x ctrlShow false;
                    _x ctrlSetPosition [0, 0, _gw, _gh];
                    _x ctrlCommit 0;
                } forEach [_tile, _picture, _check, _button, _text];
            };
            [_button, nil, _showValues] call axr_fnc_uiBorder;
            [_button] call axr_fnc_uiStripes;
        } forEach _cells;
        if (_col != 0) then {_y = _y + _cellH + _gap};
        if (_showValues && {_cells isNotEqualTo []}) then {_y = _y - _gap};
    };
    if (_showTitle) then {
        _lastGap = [_blockGap, 1] select _folded;
        _y = _y + _lastGap;
    };
} forEach (_st get "blocks");
// the last block's gap becomes the bottom margin
private _content = if (_panelFolded) then {0} else {((_y - _lastGap) max 0) + _padV};

if (_isCat) exitWith {
    // more than fits: once more with room for the scroll bar
    if (!_scroll && {_content > (_orig select 3) / _gh + 0.01}) exitWith {[_side, true] call axr_fnc_uiLayout};
    _st set ["height", _content];
    _group ctrlSetPosition [_orig select 0, _orig select 1, _w, (_content * _gh) min (_orig select 3)];
    _group ctrlCommit 0;
};

private _listH = (_orig select 3) / _gh;
private _cap = 120 min (0.5 * _listH);
// a panel that would only just not fit is shown whole (15 grid more); only folded titles: they never scroll
if (_barH + _content <= _cap + 15) then {_cap = _cap + 15};
private _allFolded = (_st get "blocks") findIf {!((((_x param [3, controlNull]) getVariable ["axr_fold", []]) param [1, ""]) in _foldedKeys)} < 0;
if (_allFolded) then {_cap = 0.8 * _listH};
// as high as its content; the list above ends on a whole row, what is left between them (less than a row) is empty
private _height = if (_panelFolded) then {_barH} else {(_barH + _content) min _cap};
private _rowH = ([ctrlIDC _list] call axr_fnc_listMetrics) select 2;
private _listPx = (_orig select 3) - _height * _gh;
// more than fits: once more with room for the scroll bar, which would cover the last column
if (!_scroll && {!_panelFolded} && {_content > _height - _barH + 0.01}) exitWith {[_side, true] call axr_fnc_uiLayout};
_st set ["height", _height];
if (_side == "left") then {aceax_arsenal_adjustedHeight = _height};

private _x0 = _orig select 0;
private _barY = (_orig select 1) + _listPx;   // the bar of the panel
// a selected row that was in view stays there when the panel opens and the list gets shorter: axr_fnc_reveal, over the
// next frames, because the engine still works on the scroll position itself after a selection
private _sel = if (_table) then {lnbCurSelRow _list} else {lbCurSel _list};
([_list] call axr_fnc_listView) params ["_first", "_fits"];
private _seen = _sel >= 0 && {_sel > _first - 0.5} && {_sel < _first + _fits - 0.5};
private _rowsPx = _listPx;
// a pixel more than whole rows: the engine rounds down, and one row less would shift what it scrolls to
private _spare = ([1, 2] select _table) * pixelH;   // container list: axr_fnc_tableFit wants two, with one it took a whole row away
if (_rowH > 0.002 && {_rowsPx > _rowH}) then {_rowsPx = (floor ((_rowsPx - _spare) / _rowH + 0.01)) * _rowH + _spare};
private _wide = _w - _listInset;
if (!_table) then {_wide = [_list, _rowsPx, _wide] call axr_fnc_listWide};
// twice: a list that held all its rows works out its scroll range with the old height at the first commit and would get
// no scroll bar, the rows below its edge could not be reached (measured 2026-12-23, ListNBox 15)
for "_i" from 1 to 2 do {
    _list ctrlSetPosition [_x0 + _listInset, _orig select 1, _wide, _rowsPx];
    _list ctrlCommit 0;
};
if (_table) then {[_st getOrDefault ["window", axr_ars]] call axr_fnc_tableFit};
if (_seen) then {_st set ["reveal", [_sel, 4]]};
[_st] call axr_fnc_reveal;
// (folded it stands off screen: an empty group still draws a scroll arrow)
_group ctrlSetPosition [[_x0, safeZoneX - 2 * _w] select _panelFolded, _barY + _barH * _gh, _w, ((_height - _barH) max 0) * _gh];
_group ctrlCommit 0;

// header bar: the name (else the author, else "Options"), the author on the right when the name is there, the arrow
_chrome params [["_plate", controlNull], ["_bar", controlNull], ["_barTitle", controlNull], ["_barAuthor", controlNull], ["_barArrow", controlNull]];
private _name = [_labelText, _authorText] select (_labelText == "");
if (_name == "") then {_name = localize "STR_axr_panel_options"};
private _byline = ["", _authorText] select (_labelText != "");
private _arrowW = _wg - _padL - _avail + 3.8;   // the arrow (3.2) and what is right of it
private _font = getText (configFile >> "axr_ui_barTitle" >> "font");
private _nameW = if (_font == "") then {_wg * 0.6} else {(_name getTextWidth [_font, 5.5 * _gh]) / _gw + 1};
_barTitle ctrlSetFontHeight (5.5 * _gh);
_barAuthor ctrlSetFontHeight (4 * _gh);
private _byW = _wg - _padL - _nameW - _arrowW - 3;
if (_byW < 8) then {_byline = ""};
{
    _x params ["_ctrl", "_pos"];
    _ctrl ctrlSetPosition _pos;
    _ctrl ctrlCommit 0;
} forEach [
    [_plate, [_x0, _barY, _w, _height * _gh]],
    [_bar, [_x0, _barY, _w, _barH * _gh]],
    [_barTitle, [_x0 + _padL * _gw - _inset, _barY, (_wg - _padL - _arrowW - 1) * _gw, _barH * _gh]],
    [_barAuthor, [_x0 + (_wg - _arrowW - 1 - (_byW max 0)) * _gw, _barY, (_byW max 0) * _gw, _barH * _gh]],
    [_barArrow, [_x0 + (_wg - _arrowW + 0.6) * _gw, _barY + 0.5 * (_barH - 3.2) * _gh, 3.2 * _gw, 3.2 * _gh]],
    [_headFold, [_x0, _barY, _w, _barH * _gh]]
];
_barTitle ctrlSetText _name;
_barAuthor ctrlSetText _byline;
_barArrow ctrlSetText "\a3\ui_f\data\gui\rsccommon\rsccombo\arrow_combo_ca.paa";
_barArrow ctrlSetAngle [[0, -90] select _panelFolded, 0.5, 0.5];
_headFold ctrlSetText "";
{_x ctrlShow (_visible && {ctrlShown _group})} forEach [_plate, _bar, _barTitle];
_barAuthor ctrlShow (_visible && {ctrlShown _group} && {_byline != ""});
_barArrow ctrlShow (_visible && {ctrlShown _group});
_headFold ctrlShow (_visible && {ctrlShown _group});
