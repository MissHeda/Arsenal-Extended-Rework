/*
 * axr_fnc_catTabs - the row of tabs, "All" first, then every mod with something in this category and how much. Only whole
 * tabs are shown; with more than fit, two arrows (a row on) and the mouse wheel (a tab on) move them.
 * Arguments: 0: what <STRING> "new" (other entries) | "draw" | "show" (the chosen tab comes into view) | "back" | "on" (arrows)
 *            | "step" (wheel)  1: tabs to move for "step" <NUMBER>
 */
params [["_what", "draw", [""]], ["_by", 0, [0]]];
private _cat = axr_cat;
if (count _cat == 0) exitWith {};
private _display = _cat get "display";
private _u = _cat get "unit";
(_cat get "tabPos") params ["_x0", "_y0", "_areaW", "_h"];
private _size = 5 * _u * pixelH;
private _small = 4 * _u * pixelH;
private _font = getText (configFile >> "axr_ui_catText" >> "font");
private _pw = _u * pixelW;

if (_what == "new") then {
    private _entries = _cat get "entries";
    private _rows = [["", localize "STR_axr_cat_all", "", {(_x select 0) != ""} count _entries]] + ([_entries] call axr_fnc_catMods);
    // [key, short name, width of the name, number, width of the whole tab, full name]
    _cat set ["tabs", _rows apply {
        _x params ["_key", "_name", "", "_count"];
        private _short = ([_name, 45 * _pw, _size, 1] call axr_fnc_catWrap) select 0;
        private _nameW = (_short getTextWidth [_font, _size]) + 0.017;
        private _countW = ((str _count) getTextWidth [_font, _small]) + 0.017;
        [_key, _short, _nameW, str _count, round ((_nameW + _countW + 3 * _pw) / pixelW) * pixelW, _name, _countW]
    }];
    if (_rows findIf {(_x select 0) == (_cat get "mod")} < 0) then {_cat set ["mod", ""]};
};
private _tabs = _cat get "tabs";
private _last = count _tabs - 1;
private _gap = _u * pixelW;
private _whole = -_gap;
{_whole = _whole + (_x select 4) + _gap} forEach _tabs;
private _scrolls = _whole > _areaW;
if (_scrolls) then {_areaW = _areaW - 18 * _pw};
// how many whole tabs fit from tab _from on (_dir 1) or up to it (_dir -1): the last one of them
private _fnc_reach = {
    params ["_from", "_dir"];
    private _sum = (_tabs select _from) select 4;
    private _i = _from;
    while {_i + _dir >= 0 && {_i + _dir <= _last}} do {
        _sum = _sum + _gap + ((_tabs select (_i + _dir)) select 4);
        if (_sum > _areaW) then {break};
        _i = _i + _dir;
    };
    _i
};
private _first = _cat get "tabFirst";
private _chosen = _tabs findIf {(_x select 0) == (_cat get "mod")};
switch (_what) do {
    case "new": {_first = 0};
    case "on": {_first = ((_cat get "tabLast") + 1) min _last};
    case "back": {_first = [(_first - 1) max 0, -1] call _fnc_reach};
    case "step": {_first = _first + _by};
    case "show": {
        if (_chosen < _first) then {_first = _chosen};
        if (_chosen > ([_first, 1] call _fnc_reach)) then {_first = [_chosen, -1] call _fnc_reach};
    };
};
// the last tab ends the row
_first = (_first min ([_last, -1] call _fnc_reach)) max 0;
if (!_scrolls) then {_first = 0};
private _until = [_first, 1] call _fnc_reach;
_cat set ["tabFirst", _first];
_cat set ["tabLast", _until];
(_cat get "arrows") params ["_prev", "_next"];
{_x ctrlShow _scrolls} forEach [_prev, _next];
_prev ctrlEnable (_first > 0);
_next ctrlEnable (_until < _last);

private _pool = _cat get "tabPool";
private _x1 = _x0;
for "_i" from _first to _until do {
    private _n = _i - _first;
    if (_n >= count _pool) then {
        private _new = ["axr_ui_catTab", "axr_ui_catText", "axr_ui_catCount", "axr_ui_border"] apply {_display ctrlCreate [_x, -1]};
        (_new select 0) ctrlAddEventHandler ["ButtonClick", {[(_this select 0) getVariable "axr_mod"] call axr_fnc_catTab}];
        (_new select 1) ctrlSetFontHeight _size;
        (_new select 2) ctrlSetFontHeight _small;
        {_x ctrlEnable false} forEach (_new select [1, 3]);
        _pool pushBack _new;
    };
    (_pool select _n) params ["_button", "_label", "_number", "_line"];
    (_tabs select _i) params ["_key", "_short", "_nameW", "_count", "_w", "_name", "_countW"];
    _button setVariable ["axr_mod", _key];
    _button ctrlSetTooltip _name;
    _label ctrlSetText _short;
    _number ctrlSetText _count;
    {
        _x params ["_ctrl", "_pos"];
        _ctrl ctrlSetPosition _pos;
        _ctrl ctrlCommit 0;
        _ctrl ctrlShow true;
    } forEach [
        [_button, [_x1, _y0, _w, _h]],
        [_label, [_x1 + _pw, _y0, _nameW, _h]],
        [_number, [_x1 + _w - _countW - _pw, _y0, _countW, _h]],
        [_line, [_x1, _y0 + _h - 2 * pixelH, _w, 2 * pixelH]]
    ];
    _line ctrlShow (_i == _chosen);
    _x1 = _x1 + _w + _gap;
};
for "_n" from _until - _first + 1 to count _pool - 1 do {{_x ctrlShow false} forEach (_pool select _n)};
