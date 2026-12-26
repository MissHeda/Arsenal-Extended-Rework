/*
 * axr_fnc_listBar - the scroll bar of an item list that has none because all its rows fit: every list looks the same, whether it scrolls or
 * not (Mia 2026-12-26). It is the engine's own bar, of an empty list box beside the rows with a little more in it than fits; disabled,
 * so it takes no clicks. The list itself is narrower meanwhile (axr_fnc_rowIcons, axr_fnc_tableFit). Called every frame.
 * Arguments: 0: IDC of the list <NUMBER>  1: whether the list is there to be seen <BOOL>  2: right edge of the list's place <NUMBER>
 */
params ["_idc", "_show", "_right"];
private _display = axr_ars get "display";
private _list = _display displayCtrl _idc;
private _bars = axr_ars getOrDefault ["bars", createHashMap, true];
private _bar = _bars getOrDefault [_idc, controlNull];
_show = _show && {(([_list] call axr_fnc_listView) select 4) == 0};
if (!_show) exitWith {if (ctrlShown _bar) then {_bar ctrlShow false}};
if (isNull _bar) then {
    _bar = _display ctrlCreate [["axr_ui_scroll", "axr_ui_scrollTable"] select (_idc == 15), -1];
    _bar ctrlEnable false;
    _bars set [_idc, _bar];
};
if (!ctrlShown _bar) then {_bar ctrlShow true};
(ctrlPosition _list) params ["", "_y", "", "_h"];
private _w = 3 * ([] call axr_fnc_barWidth);
private _pos = [_right - _w, _y, _w, _h];
if ((_bar getVariable ["axr_pos", []]) isEqualTo _pos) exitWith {};
_bar setVariable ["axr_pos", _pos];
_bar ctrlSetPosition _pos;
_bar ctrlCommit 0;
private _rowH = 2 * pixelH * pixelGridNoUIScale * 0.25;   // sizeEx of axr_ui_scroll
if (!finite _rowH || {_rowH <= 0}) exitWith {};
private _rows = 1 + ceil (_h / _rowH);
for "_i" from lbSize _bar to _rows - 1 do {_bar lbAdd ""};
for "_i" from (lbSize _bar) - 1 to _rows step -1 do {_bar lbDelete _i};
