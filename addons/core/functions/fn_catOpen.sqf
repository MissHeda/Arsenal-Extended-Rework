/*
 * axr_fnc_catOpen - the catalogue: the items of the open category as tiles in a window over almost the whole screen, with a
 * tab per mod, search, sorting and our options (Mia 2026-12-25; docs/catalog.md). A small display of its own over the
 * Arsenal, like the settings window: Esc closes only it.
 * Only as many tiles as fit are created, axr_fnc_catDraw fills them anew while scrolling. State: hashmap axr_cat (positions
 * of the tiles in whole pixels); the option field is the third side "cat" of the option panels in axr_ars.
 * Arguments: 0: side <STRING> "left" | "right"
 *            1: the open window shows another category <BOOL> (default false, axr_fnc_catGoto): its controls are made anew
 */
params [["_side", "left", [""]], ["_again", false, [false]]];
private _ars = axr_ars;
private _parent = _ars getOrDefault ["display", displayNull];
private _display = if (_again) then {axr_cat getOrDefault ["display", displayNull]} else {displayNull};
if (_again && {isNull _display}) exitWith {};
if (isNull _parent || {!_again && {"cat" in _ars}} || {!isNull (_ars getOrDefault ["settings", displayNull])} || {_ars getOrDefault ["loadouts", false]}) exitWith {};
private _u = pixelGridNoUIScale * 0.25;   // pixels per grid unit: 3 at 768 lines, 4 at 1080, 6 at 1440
if (!finite _u || {_u <= 0}) exitWith {};
private _start = diag_tickTime;
private _entries = [_side] call axr_fnc_catRead;   // takes the text out of ACE's search bar
if (_again) then {
    axr_cat = createHashMap;
    {_ars deleteAt _x} forEach ["cat", "hover"];
    {if (!isNull _x) then {ctrlDelete _x}} forEach allControls _display;
} else {
    _display = _parent createDisplay "axr_catDisplay";
};
if (isNull _display) exitWith {[_side, true] call axr_fnc_catSearch};

private _leftPanel = missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1];
private _rightPanel = missionNamespace getVariable ["ace_arsenal_currentRightPanel", -1];
private _isRight = _side == "right";
private _cargo = _isRight && {_leftPanel in [2010, 2012, 2014]};

// ----- sizes, grid units -----
private _w = (floor (safeZoneW / pixelW / _u + 0.01) - 12) min 600;
private _h = floor (safeZoneH / pixelH / _u + 0.01) - 12;
private _x0 = safeZoneX + round ((safeZoneW / pixelW - _w * _u) / 2) * pixelW;
private _y0 = safeZoneY + round ((safeZoneH / pixelH - _h * _u) / 2) * pixelH;
private _detailW = round ((0.28 * _w) max 90 min 130);
// row of ACE's left tabs, in its order: picture above the name, a second line only when a name needs it
private _tabs = [2002, 2004, 2006, 2008, 2010, 2012, 2014, 2016, 2018, 2020, 2022, 2024, 2026, 2029, 2031, 2033, 2035, 2037] apply {_parent displayCtrl _x};
_tabs = (_tabs select {!isNull _x && {ctrlShown _x}}) apply {[(ctrlPosition _x) select 1, ctrlIDC _x, _x]};
_tabs sort true;
private _navW = (_w - 6 + 1) / (count _tabs max 1) - 1;
private _navSize = ([4, 3.6] select (_navW < 22)) * _u * pixelH;
private _navNames = _tabs apply {[trim ctrlTooltip (_x select 2), round (_navW * _u) * pixelW, _navSize, 2] call axr_fnc_catWrap};
private _navLines = selectMax ([1] + (_navNames apply {count _x}));
private _navH = 10.5 + 4.2 * _navLines;
private _line1 = 11 + _navH + 2;    // search and sorting
private _line2 = _line1 + 9;        // tabs of the mods
private _top = _line2 + 9;
private _areaH = _h - _top - 3;
private _gridW = _w - 6 - _detailW - 3 - 5;   // 5: gap and scroll bar
private _detailX = _w - 3 - _detailW;

private _fnc_at = {   // grid units in the window -> screen, whole pixels
    params ["_gx", "_gy", "_pw", "_ph"];
    [_x0 + round (_gx * _u) * pixelW, _y0 + round (_gy * _u) * pixelH, round (_pw * _u) * pixelW, round (_ph * _u) * pixelH]
};
private _fnc_ctrl = {
    params ["_class", "_pos", ["_text", ""], ["_idc", -1]];
    private _ctrl = _display ctrlCreate [_class, _idc];
    _ctrl ctrlSetPosition (_pos call _fnc_at);
    _ctrl ctrlCommit 0;
    if (_text != "") then {_ctrl ctrlSetText _text};
    _ctrl
};

private _cat = createHashMapFromArray [
    ["display", _display], ["side", _side], ["cargo", _cargo], ["panels", [_leftPanel, _rightPanel]],
    ["entries", _entries], ["shown", []], ["mod", ""], ["text", ""], ["typed", ""], ["typedAt", 0], ["reading", false], ["onlyOptions", false],
    ["sort", ""], ["up", false], ["mark", -1], ["cls", ""], ["own", createHashMap], ["scroll", 0], ["target", 0], ["max", 0],
    ["drag", []], ["click", [-1, -1]], ["takenAt", -1], ["shift", false], ["focus", -1], ["wheelFrame", -1], ["wraps", createHashMap]
];
axr_cat = _cat;

// ----- head -----
private _area = _display ctrlCreate ["axr_ui_setArea", -1];
_area ctrlSetPosition [safeZoneX, safeZoneY, safeZoneW, safeZoneH];
_area ctrlCommit 0;
["axr_ui_catBack", [0, 0, _w, _h]] call _fnc_ctrl;
private _fnc_tabName = {trim ctrlTooltip (_parent displayCtrl _this)};
private _category = ([_leftPanel, _rightPanel] select _isRight) call _fnc_tabName;
if (_isRight) then {_category = format ["%1 (%2)", _category, _leftPanel call _fnc_tabName]};
["axr_ui_setHead", [0, 0, _w, 9], format [localize "STR_axr_cat_title", _category]] call _fnc_ctrl;
private _shut = ["axr_ui_catClose", [_w - 8, 1, 7, 7], "", 9990120] call _fnc_ctrl;
_shut ctrlSetTooltip localize "STR_axr_set_close";
_shut ctrlAddEventHandler ["ButtonClick", {[] call axr_fnc_catClose}];

// ----- categories -----
private _nav = [];
{
    _x params ["", "_idc", "_tab"];
    private _gx = 3 + _forEachIndex * (_navW + 1);
    private _on = _idc == _leftPanel;
    private _button = ["axr_ui_catTab", [_gx, 11, _navW, _navH]] call _fnc_ctrl;
    private _icon = ["axr_ui_setPicture", [_gx + 0.5, 12, _navW - 1, 8], ctrlText _tab] call _fnc_ctrl;
    private _name = ["axr_ui_catName", [_gx, 20.5, _navW, 4.2 * _navLines + 0.5], (_navNames select _forEachIndex) joinString endl] call _fnc_ctrl;
    _name ctrlSetFontHeight _navSize;
    private _line = ["axr_ui_border", [_gx, 11 + _navH - 0.7, _navW, 0.7]] call _fnc_ctrl;
    _line ctrlShow _on;
    if (_on) then {_button ctrlSetBackgroundColor [0.3, 0.3, 0.3, 1]};
    if (!ctrlEnabled _tab) then {
        _button ctrlEnable false;
        {_x ctrlSetTextColor [1, 1, 1, 0.3]} forEach [_icon, _name];
    };
    {_x ctrlEnable false} forEach [_icon, _name, _line];
    _button ctrlSetTooltip trim ctrlTooltip _tab;
    _button setVariable ["axr_tab", _idc];
    _button ctrlAddEventHandler ["ButtonClick", {if (count axr_cat > 0) then {axr_cat set ["goto", (_this select 0) getVariable "axr_tab"]}}];
    _nav pushBack [_idc, _button, _icon, _name, _line];
} forEach _tabs;

// ----- search, sorting, filter, number of items -----
private _searchW = (_w - 6 - 34 - 44 - 44 - 56 - 8) min 130 max 40;
private _gx = 3;
["axr_ui_catPlate", [_gx, _line1, _searchW, 7]] call _fnc_ctrl;
private _hint = ["axr_ui_catGrey", [_gx + 0.5, _line1, _searchW - 1, 7], localize "STR_axr_cat_search"] call _fnc_ctrl;
private _edit = ["axr_ui_catEdit", [_gx, _line1, _searchW, 7], "", 9990121] call _fnc_ctrl;
_gx = _gx + _searchW + 2;
private _sortBox = ["axr_ui_catCombo", [_gx, _line1, 56, 7], "", 9990122] call _fnc_ctrl;
_gx = _gx + 58;
private _dirBox = ["axr_ui_catCombo", [_gx, _line1, 44, 7], "", 9990123] call _fnc_ctrl;
_gx = _gx + 46;
private _only = ["axr_ui_catTab", [_gx, _line1, 44, 7], localize "STR_axr_cat_only", 9990124] call _fnc_ctrl;
private _onlyLine = ["axr_ui_border", [_gx, _line1 + 6.5, 44, 0.5]] call _fnc_ctrl;
_onlyLine ctrlShow false;
private _count = ["axr_ui_catCount", [_w - 3 - 34, _line1, 34, 7], "", 9990125] call _fnc_ctrl;

// as ACE's fields of this side stand
private _aceSort = _parent displayCtrl ([16, 17] select _isRight);
private _aceDir = _parent displayCtrl ([161, 171] select _isRight);
private _nowSort = _aceSort lbData (0 max lbCurSel _aceSort);
private _select = 0;
{
    _x params ["_id", "_title"];
    private _i = _sortBox lbAdd _title;
    _sortBox lbSetData [_i, _id];
    if (_id == _nowSort) then {_select = _i};
} forEach ([_side] call axr_fnc_catSorts);
if (lbSize _sortBox > 0) then {
    _sortBox lbSetCurSel _select;
    _cat set ["sort", _sortBox lbData _select];
} else {_sortBox ctrlEnable false};
for "_i" from 0 to (lbSize _aceDir) - 1 do {
    _dirBox lbSetValue [_dirBox lbAdd (_aceDir lbText _i), _aceDir lbValue _i];
};
if (lbSize _dirBox > 0) then {
    _dirBox lbSetCurSel (0 max lbCurSel _aceDir);
    _cat set ["up", (_dirBox lbValue lbCurSel _dirBox) == 0];   // 0 is what ACE calls ascending
} else {_dirBox ctrlEnable false};
_sortBox ctrlAddEventHandler ["LBSelChanged", {
    params ["_box", "_i"];
    if (count axr_cat == 0 || {_i < 0}) exitWith {};
    axr_cat set ["focus", diag_frameNo + 2];
    if ((_box lbData _i) isEqualTo (axr_cat get "sort")) exitWith {};
    axr_cat set ["sort", _box lbData _i];
    ["top"] call axr_fnc_catList;
}];
_dirBox ctrlAddEventHandler ["LBSelChanged", {
    params ["_box", "_i"];
    if (count axr_cat == 0 || {_i < 0}) exitWith {};
    axr_cat set ["focus", diag_frameNo + 2];
    if (((_box lbValue _i) == 0) isEqualTo (axr_cat get "up")) exitWith {};
    axr_cat set ["up", (_box lbValue _i) == 0];
    ["top"] call axr_fnc_catList;
}];
_only ctrlAddEventHandler ["ButtonClick", {
    if (count axr_cat == 0) exitWith {};
    private _on = !(axr_cat get "onlyOptions");
    axr_cat set ["onlyOptions", _on];
    (axr_cat get "onlyLine") ctrlShow _on;
    ["top"] call axr_fnc_catList;
}];

// ----- tabs (axr_fnc_catTabs) -----
private _prev = ["axr_ui_catTab", [_w - 3 - 17, _line2, 8, 7], "<", 9990126] call _fnc_ctrl;
private _next = ["axr_ui_catTab", [_w - 3 - 8, _line2, 8, 7], ">", 9990127] call _fnc_ctrl;
_prev ctrlAddEventHandler ["ButtonClick", {["back"] call axr_fnc_catTabs}];
_next ctrlAddEventHandler ["ButtonClick", {["on"] call axr_fnc_catTabs}];

// ----- tiles -----
private _gridPos = [3, _top, _gridW, _areaH] call _fnc_at;
private _gridPx = round (_gridW * _u);
private _viewPx = round (_areaH * _u);
private _gap = round (1.5 * _u);
private _cols = (floor ((_gridPx + _gap) / (42 * _u + _gap))) max 1;
private _tileW = floor ((_gridPx - (_cols - 1) * _gap) / _cols);
// faces and voices have no pictures: low tiles with the name alone. Weapons are drawn twice as wide as high
private _wide = !_isRight && {_leftPanel in [2002, 2004, 2006]};
private _hasPictures = _entries findIf {(_x select 2) != ""} >= 0;
private _picH = if (_hasPictures) then {round (_tileW * ([0.78, 0.5] select _wide))} else {0};
private _nameH = round (10.5 * _u);
private _tileH = if (_hasPictures) then {round (2 * _u) + _picH + round (_u) + _nameH} else {round (14 * _u)};
private _rowH = _tileH + _gap;
private _rows = ceil (_viewPx / _rowH) + 1;
private _group = _display ctrlCreate ["axr_ui_catGroup", 9990130];
_group ctrlSetPosition _gridPos;
_group ctrlCommit 0;
private _sq = round (0.8 * _u) max 2;
private _margin = round (1.5 * _u);
private _tiles = [];
for "_i" from 0 to _rows * _cols - 1 do {
    private _px = (_i mod _cols) * (_tileW + _gap);
    private _fnc_part = {
        params ["_class", "_dx", "_pw", "_ph"];
        private _ctrl = _display ctrlCreate [_class, -1, _group];
        _ctrl ctrlSetPosition [(_px + _dx) * pixelW, 0, _pw * pixelW, _ph * pixelH];
        _ctrl ctrlCommit 0;
        _ctrl ctrlShow false;
        _ctrl
    };
    private _plate = ["axr_ui_catPlate", 0, _tileW, _tileH] call _fnc_part;
    _plate ctrlSetBackgroundColor [0.24, 0.24, 0.24, 1];   // black weapons have to stand out
    private _picture = ["axr_ui_setPicture", _margin, _tileW - 2 * _margin, _picH] call _fnc_part;
    private _name = ["axr_ui_catName", 0, _tileW, _nameH] call _fnc_part;
    private _marks = [0, 1, 2] apply {["axr_ui_mark", _margin, _sq, _sq] call _fnc_part};
    private _amount = controlNull;
    if (_cargo) then {_amount = ["axr_ui_catCount", _tileW - round (22 * _u), round (21 * _u), round (6 * _u)] call _fnc_part};
    private _hit = ["axr_ui_catHit", 0, _tileW, _tileH] call _fnc_part;
    _hit setVariable ["axr_tile", _i];
    _hit ctrlAddEventHandler ["ButtonClick", {[_this select 0] call axr_fnc_catClick}];
    _hit ctrlAddEventHandler ["MouseButtonDblClick", {[_this select 0, true] call axr_fnc_catClick}];
    {if (!isNull _x) then {_x ctrlEnable false}} forEach ([_plate, _picture, _name, _amount] + _marks);
    // axr_fnc_catDraw: controls, entry shown (-1 none), y in pixels, y of the name in the tile, picture, squares, amount, chosen
    _tiles pushBack [_plate, _picture, _name, _marks, _amount, _hit, -1, -1, 0, false, false, false, false];
};
// outlines: the marked tile white, the one worn when the window opened amber (both: amber inside)
private _fnc_frame = {
    [0, 0, 0, 0] apply {
        private _strip = _display ctrlCreate ["axr_ui_border", -1, _group];
        _strip ctrlSetBackgroundColor _this;
        _strip ctrlEnable false;
        _strip
    }
};
private _wornFrame = [1, 0.72, 0.2, 1] call _fnc_frame;
private _frame = [1, 1, 1, 1] call _fnc_frame;
private _none = ["axr_ui_catCenter", [3, _top + 0.3 * _areaH, _gridW, 8], localize "STR_axr_cat_none", 9990131] call _fnc_ctrl;
_none ctrlShow false;
private _barPos = [3 + _gridW + 1, _top, 4, _areaH];
private _track = ["axr_ui_catPlate", _barPos] call _fnc_ctrl;
private _thumb = ["axr_ui_border", _barPos] call _fnc_ctrl;
_thumb ctrlSetBackgroundColor [0.85, 0.85, 0.85, 1];
private _barHit = ["axr_ui_catHit", _barPos, "", 9990132] call _fnc_ctrl;
_barHit ctrlAddEventHandler ["MouseButtonDown", {if ((_this select 1) == 0) then {["down"] call axr_fnc_catMouse}}];

// ----- right side: picture, name, author, class, options, stats, Select -----
(["axr_ui_catPlate", [_detailX, _top, _detailW, _areaH]] call _fnc_ctrl) ctrlSetBackgroundColor [0.24, 0.24, 0.24, 1];
private _bigH = if (!_hasPictures) then {0} else {([_detailW - 6, 0.5 * (_detailW - 6)] select _wide) min (0.27 * _areaH)};
private _big = ["axr_ui_setPicture", [_detailX + 3, _top + 2, _detailW - 6, _bigH]] call _fnc_ctrl;
private _nameY = _top + 2 + _bigH + ([0, 2] select _hasPictures);
private _bigName = ["axr_ui_catTitle", [_detailX + 2, _nameY, _detailW - 4, 13], "", 9990133] call _fnc_ctrl;
private _author = ["axr_ui_catGrey", [_detailX + 2, _nameY + 12, _detailW - 4, 6], "", 9990134] call _fnc_ctrl;
private _class = ["axr_ui_catGrey", [_detailX + 2, _nameY + 17.5, _detailW - 4, 6], "", 9990138] call _fnc_ctrl;
private _optY = _nameY + 25;
private _buttonY = _top + _areaH - 12;
private _optPos = [_detailX, _optY, _detailW, _buttonY - 2 - _optY] call _fnc_at;
private _optGroup = _display ctrlCreate ["RscControlsGroupNoHScrollbars", 9500000];
_optGroup ctrlSetPosition _optPos;
_optGroup ctrlShow false;
_optGroup ctrlCommit 0;
private _statGroup = _display ctrlCreate ["RscControlsGroupNoHScrollbars", 9990139];
_statGroup ctrlSetPosition [_optPos select 0, _optPos select 1, _optPos select 2, 0];
_statGroup ctrlCommit 0;
private _statLine = ["axr_ui_line", [_detailX, _optY, 0, 0]] call _fnc_ctrl;
{(_display ctrlCreate [_x, 9500001 + _forEachIndex, _optGroup]) ctrlShow false} forEach ["axr_ui_label", "axr_ui_author"];
_ars set ["cat", createHashMapFromArray [
    ["side", "cat"], ["display", _display], ["group", _optGroup], ["list", controlNull], ["orig", _optPos], ["idcGroup", 9500000],
    ["titleBase", 9510000], ["valueBase", 9520000], ["overflowBase", 9560000],
    ["ctrls", []], ["blocks", []], ["cells", []], ["cfgOf", createHashMap], ["sig", ""], ["mode", ""], ["stamp", ""],
    ["height", 0], ["folded", []]
]];
private _bx = _detailX + 2;
private _bw = _detailW - 4;
private _buttons = if (_cargo) then {
    private _minus = ["axr_ui_catSelect", [_bx, _buttonY, 0.3 * _bw, 10], "-", 9990135] call _fnc_ctrl;
    private _number = ["axr_ui_catCenter", [_bx + 0.3 * _bw, _buttonY, 0.4 * _bw, 10], "", 9990136] call _fnc_ctrl;
    _number ctrlSetFontHeight (6 * _u * pixelH);
    _number ctrlSetTextColor [1, 1, 1, 1];
    private _plus = ["axr_ui_catSelect", [_bx + 0.7 * _bw, _buttonY, 0.3 * _bw, 10], "+", 9990137] call _fnc_ctrl;
    _minus ctrlAddEventHandler ["ButtonClick", {[-1] call axr_fnc_catSelect}];
    _plus ctrlAddEventHandler ["ButtonClick", {[1] call axr_fnc_catSelect}];
    {_x ctrlSetTooltip localize "STR_axr_cat_shift_tip"} forEach [_minus, _plus];
    [_minus, _number, _plus]
} else {
    private _take = ["axr_ui_catSelect", [_bx, _buttonY, _bw, 10], localize "STR_axr_cat_select", 9990137] call _fnc_ctrl;
    _take ctrlAddEventHandler ["ButtonClick", {[1] call axr_fnc_catSelect}];
    [_take]
};
// takes the keyboard when nothing else should have it: Space would press the button that was clicked last
private _park = _display ctrlCreate ["axr_ui_button", -1];
_park ctrlSetPosition [safeZoneX - 1, safeZoneY - 1, pixelW, pixelH];
_park ctrlCommit 0;

{_cat set _x} forEach [
    ["edit", _edit], ["hint", _hint], ["only", _only], ["onlyLine", _onlyLine], ["count", _count], ["sortBox", _sortBox], ["dirBox", _dirBox],
    ["arrows", [_prev, _next]], ["tabPos", [3, _line2, _w - 6, 7] call _fnc_at], ["tabPool", []], ["tabFirst", 0], ["tabLast", 0],
    ["group", _group], ["gridPos", _gridPos], ["tiles", _tiles], ["frame", _frame], ["wornFrame", _wornFrame], ["worn", -1], ["nav", _nav], ["goto", -1],
    ["class", _class], ["statGroup", _statGroup], ["statLine", _statLine], ["statRoom", _optPos], ["statPool", []], ["statCount", 0], ["none", _none], ["cols", _cols], ["rows", _rows],
    ["tileW", _tileW], ["tileH", _tileH], ["rowH", _rowH], ["gap", _gap], ["viewH", _viewPx], ["picH", _picH], ["nameH", _nameH], ["unit", _u],
    ["track", _track], ["thumb", _thumb], ["barHit", _barHit], ["barPos", _barPos call _fnc_at],
    ["big", _big], ["bigName", _bigName], ["author", _author], ["buttons", _buttons], ["park", _park], ["rect", [0, 0, _w, _h] call _fnc_at]
];

_group ctrlAddEventHandler ["MouseZChanged", {["wheel", _this select 1] call axr_fnc_catMouse}];
if (!_again) then {   // a window that changes its category has them
    _display displayAddEventHandler ["KeyDown", {_this call axr_fnc_catKey}];
    _display displayAddEventHandler ["KeyUp", {if (count axr_cat > 0) then {axr_cat set ["shift", _this select 2]}; false}];
    _display displayAddEventHandler ["MouseZChanged", {["wheel", _this select 1] call axr_fnc_catMouse; false}];
    _display displayAddEventHandler ["MouseButtonDown", {
        params ["", "_button", "_mx", "_my"];
        if (_button == 0 && {count axr_cat > 0}) then {
            (axr_cat get "barPos") params ["_bx", "_by", "_bw", "_bh"];
            if (_mx >= _bx && {_mx <= _bx + _bw} && {_my >= _by} && {_my <= _by + _bh}) then {["down"] call axr_fnc_catMouse};
        };
        false
    }];
    _display displayAddEventHandler ["MouseMoving", {["move"] call axr_fnc_catMouse; false}];
    _display displayAddEventHandler ["MouseButtonUp", {if ((_this select 1) == 0) then {["up"] call axr_fnc_catMouse}; false}];
    _display displayAddEventHandler ["Unload", {
        if ((axr_cat getOrDefault ["display", displayNull]) isEqualTo (_this select 0)) then {[] call axr_fnc_catClosed};
    }];
};

// ----- content: the item worn is marked and in view -----
["new"] call axr_fnc_catTabs;
private _current = [_side] call axr_fnc_catCurrent;
private _mark = _entries findIf {(_x select 0) == _current};
_cat set ["mark", _mark];
if (!_cargo) then {_cat set ["worn", _mark]};
["mark"] call axr_fnc_catList;
[_mark] call axr_fnc_catMark;
ctrlSetFocus _park;
_cat set ["ms", 1000 * (diag_tickTime - _start)];
if (axr_debug) then {[0, format ["catalogue: %1 entries, %2 x %3 tiles, open after %4 ms", count _entries, _cols, _rows, round (_cat get "ms")]] call axr_fnc_log};
