// Phase scroll: squares and bright bar on their rows wherever the list stands (Mia 2026-12-26, dragged scroll bar). The
// pictures 120-... are measured by tools/ingame_test/scroll_check.py: the engine's own bright row against our strip
axrtest_shotWait = 0.9;
private _d = displayNull;
player addWeapon "arifle_MX_F";
call axrtest_open;
_d = call axrtest_display;
sleep 1;
private _n = 120;
private _fnc_row = {
    params ["_list", "_name", "_first", "_part"];
    private _view = [_list] call axr_fnc_listView;
    _view params ["", "_fits", "_rowH", "_count", "_more"];
    if (_more < _first + 1) exitWith {format ["scroll %1: nothing to scroll %2", _name, _view] call axrtest_log};
    private _table = ctrlIDC _list == 15;
    _list ctrlSetScrollValues [(_first + _part) / _more, -1];
    sleep 0.3;
    private _p = ctrlPosition _list;
    private _px = {params ["_x", "_y"]; [round ((_x - safeZoneX) / pixelW), round ((_y - safeZoneY) / pixelH)]};
    private _strip = if (_table) then {controlNull} else {(axr_ars get "strips") getOrDefault [ctrlIDC _list, controlNull]};
    private _q = ctrlPosition _strip;
    format ["scroll shot %1 %2 part %3 value %4 more %5 view %6 rowpx %7 list %8 %9 strip %10 %11", _n, _name, _part, (ctrlScrollValues _list) select 0, _more, ([_list] call axr_fnc_listView) select [0, 2],
        _rowH / pixelH, [_p select 0, _p select 1] call _px, [(_p select 2) / pixelW, (_p select 3) / pixelH], [_q select 0, _q select 1] call _px, [(_q select 2) / pixelW, (_q select 3) / pixelH]] call axrtest_log;
    (format ["%1_sc_%2", _n, _name]) call axrtest_shot;
    _n = _n + 1;
};
private _list = _d displayCtrl 13;
private _fnc_log = {
    params ["_name"];
    private _p = ctrlPosition _list;
    format ["scroll shot %1 %2 value %3 view %4 px %5 sel %6 strip %7", _n, _name, (ctrlScrollValues _list) select 0, [_list] call axr_fnc_listView, (_p select 3) / pixelH, lbCurSel _list,
        round (((ctrlPosition ((axr_ars get "strips") get 13)) select 1) / pixelH - safeZoneY / pixelH)] call axrtest_log;
    (format ["%1_sc_%2", _n, _name]) call axrtest_shot;
    _n = _n + 1;
};
private _fnc_kind = {params ["_from", "_want"]; private _r = -1; for "_i" from _from to lbSize _list - 1 do {if (_r < 0 && {([false, "CfgWeapons", _list lbData _i] call axr_fnc_hasOptions) isEqualTo _want}) then {_r = _i}}; _r};
// 1. clicks at a standing list: options -> none (the list gets higher) and back
{
    private _opt = [_x, true] call _fnc_kind;
    private _plain = [_x, false] call _fnc_kind;
    if (_opt < 0 || {_plain < 0}) then {continue};
    _list lbSetCurSel _opt;
    sleep 0.6;
    private _more = ([_list] call axr_fnc_listView) select 4;
    _list ctrlSetScrollValues [((((_opt min _plain) - 4) max 0) + 0.3) / _more min 1, -1];
    sleep 0.4;
    _list lbSetCurSel _plain;
    sleep 0.3;
    ["grow"] call _fnc_log;
    _list lbSetCurSel _opt;
    sleep 0.3;
    ["shrink"] call _fnc_log;
} forEach [15, 30, 50, 70];
// 2. the list as high as it can be happens to end next to a whole row: the layout keeps clear of it
private _st = axr_ars get "left";
private _wasHigh = (_st get "orig") select 3;
private _row13 = ([13] call axr_fnc_listMetrics) select 2;
{
    (_st get "orig") set [3, _x * _row13];
    private _opt = [30, true] call _fnc_kind;
    _list lbSetCurSel _opt;
    sleep 0.6;
    _list ctrlSetScrollValues [0.36, -1];
    sleep 0.3;
    private _first = ceil (([_list] call axr_fnc_listView) select 0);
    _list lbSetCurSel ([_first + 2, false] call _fnc_kind);
    sleep 0.3;
    private _fits = ([_list] call axr_fnc_listView) select 1;
    [_fits - floor _fits > 0.01 && {_fits - floor _fits < 0.99}, format ["height of %1 rows: clear of whole rows", _x], str _fits] call axrtest_check;
    ["full"] call _fnc_log;
} forEach [26.98, 26.995, 26.9999, 27, 27.02];
(_st get "orig") set [3, _wasHigh];
// 3. heights around whole rows, set past the layout
private _plain = [40, false] call _fnc_kind;
_list lbSetCurSel _plain;
sleep 0.6;
private _rowH = ([13] call axr_fnc_listMetrics) select 2;
{
    private _p = ctrlPosition _list;
    _p set [3, (20 + _x) * _rowH];
    for "_k" from 1 to 2 do {_list ctrlSetPosition _p; _list ctrlCommit 0};   // the engine works out the scroll range with the old height at the first
    _list ctrlSetScrollValues [0.5, -1];
    sleep 0.3;
    [format ["fit%1", _x]] call _fnc_log;
} forEach [-0.02, -0.009, -0.004, -0.001, 0, 0.004, 0.03, 0.86, 0.95, 0.98];
call axrtest_close;
