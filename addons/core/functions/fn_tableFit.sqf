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
private _w = _whole - ([0.0217, 0] select ((([_list] call axr_fnc_listView) select 4) > 0));
if (abs ((_pos select 2) - _w) > 0.25 * pixelW) then {
    _pos set [2, _w];
    _list ctrlSetPosition _pos;
    _list ctrlCommit 0;
};
// ACE's columns are 0.07, 0.15 and 0.75 of the whole width; the engine leaves 0.0078 before picture and name
private _first = 0.07 * _whole;
private _columns = [_first, (0.15 * _whole) max (_first + _rowH / pixelH * pixelW + 0.003), 0.75 * _whole] apply {_x / _w};
private _now = lnbGetColumnsPosition _list;
if (count _now != 3 || {_columns findIf {abs (_x - (_now select _forEachIndex)) > 0.0005} != -1}) then {_list lnbSetColumnsPos _columns};
