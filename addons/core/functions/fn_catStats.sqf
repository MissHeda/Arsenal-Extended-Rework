/*
 * axr_fnc_catStats - ACE's stats of the marked item at the bottom of the catalogue's right side, the lines of all its pages
 * below each other (Mia 2026-12-25): name on the left, value on the right, a thin bar below where ACE shows one.
 * Same lists, conditions and statements as ACE (fnc_handleStats). The area ends above the button and is as high as its lines,
 * at most what the options leave, but at least half of the room; more than fits scrolls.
 * Arguments: 0: item config <CONFIG>  1: height of the options <NUMBER> (0 = none)  2: room for the scroll bar <BOOL> (only the
 * function itself, second pass)
 * Return: whether the area for the options changed <BOOL>
 */
params [["_cfg", configNull, [configNull]], ["_options", 0, [0]], ["_scroll", false, [false]]];
private _cat = axr_cat;
if (count _cat == 0) exitWith {false};
private _display = _cat get "display";
private _group = _cat get "statGroup";
private _u = _cat get "unit";
(_cat get "panels") params ["_left", "_right"];
private _stats = [];
if (!isNull _cfg && {(_cat get "side") == "veh"}) then {
    _stats = ([configName _cfg] call axr_veh_fnc_statLines) apply {
        _x params ["_id", "_part", "_text"];
        ["", [_part, _text], localize ("STR_axr_veh_sort_" + _id), [true, true], [{_this select 0 select 0}, {_this select 0 select 1}]]
    };
};
if (!isNull _cfg && {(_cat get "side") != "veh"}) then {
    private _isRight = (_cat get "side") == "right";
    private _tab = if (_isRight) then {
        private _i = [[22], [24], [26], [28], [3002, 3004, 30, 32], [34], [36]] findIf {_right in _x};
        [_i, 7] select (_i < 0)
    } else {
        [2002, 2004, 2006, 2010, 2012, 2014, 2008, 2016, 2018, 2020, 2022, 2024, 2026, 2029, 2031] find _left
    };
    if (_tab < 0) exitWith {};   // faces, voices and insignia have none
    _stats = ((missionNamespace getVariable [["ace_arsenal_statsListLeftPanel", "ace_arsenal_statsListRightPanel"] select _isRight, []]) param [_tab, []]) select {
        [_x select 1, _cfg] call ((_x select 4) param [2, {true}])
    };
};

private _size = 4.5 * _u * pixelH;
private _font = getText (configFile >> "axr_ui_catText" >> "font");
(_cat get "statRoom") params ["_x0", "_y0", "_w", "_h"];   // from below author and mod to above the button (axr_fnc_catDetail)
private _pad = round (2 * _u) * pixelW;
private _lineH = round (4.8 * _u) * pixelH;
private _barH = (round (0.7 * _u) max 2) * pixelH;
private _inner = _w - _pad - round (([2, 6.5] select _scroll) * _u) * pixelW;   // the bar is 5.5 wide (axr_fnc_uiLayout)
private _pool = _cat get "statPool";
private _y = round (1.5 * _u) * pixelH;
{
    _x params ["", "_entry", "_title", "_shows", "_code"];
    _shows params [["_showBar", false], ["_showText", false]];
    private _value = "";
    if (_showText) then {
        _value = [_entry, _cfg] call (_code param [1, {""}]);
        if (isNil "_value") then {_value = ""};
        if (_value isEqualType []) then {_value = _value joinString toString [10]};
        if !(_value isEqualType "") then {_value = str _value};
    };
    if (_forEachIndex >= count _pool) then {
        private _new = ["axr_ui_catGrey", "axr_ui_catStat", "axr_ui_line", "axr_ui_border"] apply {_display ctrlCreate [_x, -1, _group]};
        {_x ctrlEnable false} forEach _new;
        _pool pushBack _new;
    };
    (_pool select _forEachIndex) params ["_name", "_text", "_track", "_bar"];
    _title = ([_title, 0.6 * _inner, _size, 1] call axr_fnc_catWrap) select 0;
    private _nameW = (_title getTextWidth [_font, _size]) + 0.02;
    private _lines = [];
    {
        _lines append ([_x, _inner - _nameW, _size, 2] call axr_fnc_catWrap);
    } forEach (_value splitString toString [10, 13]);
    if (_lines isEqualTo []) then {_lines = [""]};
    private _rowH = _lineH * count _lines;
    _name ctrlSetText _title;
    _text ctrlSetText (_lines joinString endl);
    private _part = 0;
    if (_showBar) then {
        _part = [_entry, _cfg] call (_code param [0, {0}]);
        if (isNil "_part" || {!(_part isEqualType 0)} || {!finite _part}) then {_part = 0};
        _part = (_part max 0) min 1;
    };
    {
        _x params ["_ctrl", "_pos", "_show"];
        _ctrl ctrlSetPosition _pos;
        _ctrl ctrlCommit 0;
        _ctrl ctrlShow _show;
    } forEach [
        [_name, [_pad - 0.008, _y, _nameW, _lineH], true],
        [_text, [_pad + _nameW, _y, _inner - _nameW + 0.008, _rowH], true],
        [_track, [_pad, _y + _rowH, _inner, _barH], _showBar],
        [_bar, [_pad, _y + _rowH, _part * _inner, _barH], _showBar && {_part > 0}]
    ];
    _y = _y + _rowH + ([0, _barH] select _showBar) + round (1.2 * _u) * pixelH;
} forEach _stats;
for "_i" from count _stats to count _pool - 1 do {
    {
        _x ctrlShow false;
        _x ctrlSetPosition [0, 0, 0, 0];   // the engine counts hidden controls for the scroll bar
        _x ctrlCommit 0;
    } forEach (_pool select _i);
};
_cat set ["statCount", count _stats];

private _gapH = round (2 * _u) * pixelH;
private _most = if (_options > 0) then {(_h - _options - _gapH) max (0.5 * _h)} else {_h};
if (!_scroll && {_y > _most + pixelH}) exitWith {[_cfg, _options, true] call axr_fnc_catStats};
private _high = if (_stats isEqualTo []) then {0} else {_y min _most};
_high = round (_high / pixelH) * pixelH;
private _line = _cat get "statLine";
_line ctrlShow (_high > 0);
_line ctrlSetPosition [_x0 + _pad, _y0 + _h - _high, _w - 2 * _pad, pixelH];
_line ctrlCommit 0;
_group ctrlSetPosition [_x0, _y0 + _h - _high, _w, _high];
_group ctrlCommit 0;
_group ctrlSetScrollValues [0, 0];
private _st = axr_ars get "cat";
private _area = [_x0, _y0, _w, _h - _high - ([0, _gapH] select (_high > 0))];
if ((_st get "orig") isEqualTo _area) exitWith {false};
_st set ["orig", _area];
true
