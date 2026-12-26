/*
 * axr_fnc_listWide - width of the left list (13) or the attachment list (14). Without a scroll bar a list is as much narrower as one takes:
 * its rows look the same, whether it scrolls or not (Mia 2026-12-26). The container list has axr_fnc_tableFit for it.
 * Arguments: 0: list <CONTROL>  1: height it gets <NUMBER>  2: width with the scroll bar <NUMBER>
 * Return: <NUMBER> screen
 */
params ["_list", "_h", "_w"];
private _rowH = ([ctrlIDC _list] call axr_fnc_listMetrics) select 2;
if (_rowH <= 0 || {lbSize _list > floor (_h / _rowH + 0.01)}) exitWith {_w};
_w - ([] call axr_fnc_barWidth)
