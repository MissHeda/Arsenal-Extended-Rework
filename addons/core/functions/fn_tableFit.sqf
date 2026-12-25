/*
 * axr_fnc_tableFit - width and columns of the container list (15). With a scroll bar the engine draws rows, amounts and
 * the + button further left than without; as soon as the option panel opened, the + jumped away under the mouse (Mia
 * 2026-12-25). Without a scroll bar the list is therefore as much narrower, so everything keeps its place. The name
 * starts behind the picture (ACE's column runs into it). Works only when something changed.
 */
private _list = (axr_ars getOrDefault ["display", displayNull]) displayCtrl 15;
private _orig = (axr_ars getOrDefault ["right", createHashMap]) get "orig15";
if (isNull _list || {isNil "_orig"}) exitWith {};
private _pos = ctrlPosition _list;
private _rowH = ([15] call axr_fnc_listMetrics) select 2;
if (_rowH <= 0) exitWith {};
private _whole = _orig select 2;
private _scrolls = (([_list] call axr_fnc_listView) select 4) > 0;
// measured 2026-12-25: with a scroll bar (0.0202) the columns end in front of it, the + button another 0.0202 before
// that. The distance of the + is read from the engine as soon as it shows one next to a scroll bar
if (_scrolls && {lnbCurSelRow _list >= 0} && {abs ((_pos select 2) - _whole) < 0.25 * pixelW}) then {
    (ctrlPosition (ctrlParent _list displayCtrl 102)) params ["_px", "", "_pw"];
    private _off = (_pos select 0) + _whole - _px - _pw;
    if (_off > 0.02 && {_off < 0.07}) then {axr_plusOff = _off};
};
private _w = _whole - ([missionNamespace getVariable ["axr_plusOff", 0.0404], 0] select _scrolls);
private _client = [_w, _whole - 0.0202] select _scrolls;
// whole rows and two pixels: with less room below it the engine draws no + and - on the lowest row (measured 2026-12-25)
private _h = (floor (((_pos select 3) - 2 * pixelH) / _rowH + 0.01)) * _rowH + 2 * pixelH;
if (abs ((_pos select 2) - _w) > 0.25 * pixelW || {(_pos select 3) - _h > 0.25 * pixelH && {_h > _rowH}}) then {
    _pos set [2, _w];
    if (_h > _rowH) then {_pos set [3, _h]};
    _list ctrlSetPosition _pos;
    _list ctrlCommit 0;
};
// ACE's columns are 0.07, 0.15 and 0.75 of the width without the scroll bar. The - button (as wide as a row is high) then
// covers the picture's edge: here the picture starts behind it, with the squares' double gap (Mia 2026-12-25)
private _row = _rowH / pixelH * pixelW;
private _gap = 2 * ((round (1.25 * ((round (0.13 * _rowH / pixelH)) max 2))) max 3);
private _first = _row + _gap * pixelW - 0.0078;
// three digits have room before the + button (as wide as a row is high), on small screens too
private _digits = "000" getTextWidth [([15] call axr_fnc_listMetrics) select 0, ctrlFontHeight _list];
private _third = (0.75 * (_whole - 0.0202)) min (_whole - (missionNamespace getVariable ["axr_plusOff", 0.0404]) - _row - _digits - 0.0078);
private _columns = [_first, _first + _row + 0.003, _third] apply {_x / _client};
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
