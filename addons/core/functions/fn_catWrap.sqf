/*
 * axr_fnc_catWrap - breaks a name into lines that fit, the last one ends with "..." when there is more. The engine would
 * draw what does not fit over the edge.
 * Arguments: 0: text <STRING>  1: width <NUMBER> screen  2: font size <NUMBER>  3: most lines <NUMBER>
 * Return: lines <ARRAY of STRING>, at least one
 */
params [["_text", "", [""]], ["_width", 0, [0]], ["_size", 0, [0]], ["_max", 2, [0]]];
private _font = getText (configFile >> "axr_ui_catText" >> "font");
_width = 0.95 * (_width - 0.016);   // the engine leaves 0.008 free on both sides and breaks lines that just fit (2026-12-25)
if (_width <= 0 || {_size <= 0}) exitWith {[_text]};
forceUnicode 0;   // an umlaut is one letter
private _fnc_cut = {
    private _full = _this getTextWidth [_font, _size];
    if (_full <= _width) exitWith {_this};
    private _n = ((floor (count _this * _width / _full)) + 2) min (count _this - 1);
    while {_n > 1 && {((_this select [0, _n]) + "...") getTextWidth [_font, _size] > _width}} do {_n = _n - 1};
    (trim (_this select [0, _n])) + "..."
};
private _lines = [];
private _line = "";
{
    private _more = [_line + " " + _x, _x] select (_line == "");
    // the last line takes all the rest, a single long word is cut as well
    if (_line == "" || {count _lines >= _max - 1} || {_more getTextWidth [_font, _size] <= _width}) then {_line = _more} else {
        _lines pushBack (_line call _fnc_cut);
        _line = _x;
    };
} forEach (_text splitString toString [9, 10, 13, 32]);
_lines pushBack (_line call _fnc_cut);
forceUnicode -1;
_lines
