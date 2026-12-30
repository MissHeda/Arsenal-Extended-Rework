/*
 * axr_fnc_tableFit - width and columns of the container list (15). With a scroll bar the engine draws the rows that much shorter; without one the
 * list is therefore as much narrower, so that nothing moves when the option panel opens (Mia 2026-12-25). The picture starts at the - button,
 * the name behind it, the amount stands before the + and the logos at the right end (axr_fnc_rowEnds). Works only when something changed.
 * Arguments: 0: state of the window <HASHMAP> (default: the Arsenal's), as for axr_fnc_rowEnds; "picWide": how wide the pictures are, in rows (weapons 2);
 *               "digits": room for the amount ("000"), "amountGap": free room between it and the logos, in rows (0)
 */
params [["_ars", axr_ars]];
private _list = (_ars getOrDefault ["display", displayNull]) displayCtrl 15;
private _orig = (_ars getOrDefault ["right", createHashMap]) get "orig15";
if (isNull _list || {isNil "_orig"}) exitWith {};
private _pos = ctrlPosition _list;
private _rowH = ([15] call axr_fnc_listMetrics) select 2;
if (_rowH <= 0) exitWith {};
private _whole = _orig select 2;
private _scrolls = (([_list] call axr_fnc_listView) select 4) > 0;
private _client = _whole - ([] call axr_fnc_barWidth);
private _w = [_client, _whole] select _scrolls;
// whole rows and two pixels: with less room below it the engine draws no + and - on the lowest row (measured 2026-12-25)
private _h = (floor (((_pos select 3) - 2 * pixelH) / _rowH + 0.01)) * _rowH + 2 * pixelH;
if (abs ((_pos select 2) - _w) > 0.25 * pixelW || {(_pos select 3) - _h > 0.25 * pixelH && {_h > _rowH}}) then {
    _pos set [2, _w];
    if (_h > _rowH) then {_pos set [3, _h]};
    _list ctrlSetPosition _pos;
    _list ctrlCommit 0;
};
// ACE's columns are 0.07, 0.15 and 0.75 of the width without the scroll bar. The engine leaves 0.0078 before a picture or text; the - and +
// buttons are as wide as a row is high (Mia 2026-12-26: picture right at the -, + right at the scroll bar)
private _row = _rowH / pixelH * pixelW;
private _first = _row - 0.0078;
private _digits = (_ars getOrDefault ["digits", "000"]) getTextWidth [([15] call axr_fnc_listMetrics) select 0, ctrlFontHeight _list];
private _columns = [_first, _first + _row * (_ars getOrDefault ["picWide", 1]) + 0.003, _client - _row * (1 + (_ars getOrDefault ["amountGap", 0])) - _digits - 2 * 0.0078] apply {_x / _client};
private _now = lnbGetColumnsPosition _list;
private _off = count _now != 3;
if (!_off) then {{if (abs (_x - (_now select _forEachIndex)) > 0.0005) exitWith {_off = true}} forEach _columns};
if (_off) then {_list lnbSetColumnsPos _columns};
// a jump to a row further down (last row, arrow keys, a value picked in the panel) ends a fraction of a row short of the
// whole one, and then the lowest row has no + and - either: put the list on the whole row
private _sel = lnbCurSelRow _list;
if (_sel >= 0) then {
    ([_list] call axr_fnc_listView) params ["_top", "_fits", "", "", "_more"];
    private _over = _sel - _top + 1 - floor (_fits + 0.01);
    if (_more > 0 && {_over > 0.005} && {_over < 0.3}) then {
        _list ctrlSetScrollValues [((_top + _over + 0.001) / _more) min 1, -1];
    };
};
