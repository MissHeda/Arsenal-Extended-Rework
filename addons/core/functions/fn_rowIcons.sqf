/*
 * axr_fnc_rowIcons - a narrow light bar at the left edge of every visible row that has options (Mia 2026-12-23, chosen
 * from four: clear of long names, mod logos and amounts, the same in all lists). Called every frame by axr_fnc_tick,
 * works only when list, rows or scroll position changed. A listbox draws nothing over its rows, so the bars are
 * pictures on top; disabled, so mouse and wheel reach the list.
 */
private _ars = axr_ars;
private _display = _ars getOrDefault ["display", displayNull];
private _right = _ars get "right";
if (isNull _display || {isNil "_right"}) exitWith {};
private _pools = _ars getOrDefault ["marks", createHashMap, true];
private _bar = ctrlShown (_display displayCtrl 10) && {!(_ars getOrDefault ["loadouts", false])};
private _gw = pixelW * pixelGridNoUIScale * 0.25;
private _gh = pixelH * pixelGridNoUIScale * 0.25;
if (!finite _gw || {_gw <= 0}) exitWith {};
{
    _x params ["_idc", "_root", "_side"];
    private _list = _display displayCtrl _idc;
    private _pool = _pools getOrDefault [_idc, [], true];
    private _show = axr_rowIcon && {axr_enableArsenal} && {_bar} && {_root != ""} && {ctrlShown _list} && {ctrlFade _list < 0.5}
        && {(missionNamespace getVariable ["axr_cl_listSide", -1]) != _side};   // the open checklist covers the list
    private _pos = ctrlPosition _list;
    private _table = _idc == 15;
    private _fnc_data = {if (_table) then {_list lnbData [_this, 0]} else {_list lbData _this}};
    private _count = if (_table) then {(lnbSize _list) select 0} else {lbSize _list};
    private _sig = [_show, _pos, _count, 0 call _fnc_data, (_count - 1) call _fnc_data, (ctrlScrollValues _list) select 0, _ars getOrDefault ["rowGen", 0], _root];
    if (_sig isEqualTo (_ars getOrDefault ["markSig" + str _idc, []])) then {continue};
    _ars set ["markSig" + str _idc, _sig];
    if (!_show) then {
        {if (ctrlShown _x) then {_x ctrlShow false}} forEach _pool;
        continue;
    };
    _pos params ["_lx", "_ly", "_lw", "_lh"];
    ([_list] call axr_fnc_listView) params ["_first", "_fits", "_rowH"];
    if (_rowH <= 0) then {continue};
    private _top = (round (0.18 * _rowH / pixelH)) * pixelH;
    private _used = 0;
    for "_i" from floor _first to ((ceil (_first + _fits)) min _count) - 1 do {
        private _y = _ly + (_i - _first) * _rowH;
        // a row cut at the top or bottom has none
        if (_y < _ly - 0.1 * _rowH || {_y + _rowH - _top > _ly + _lh}) then {continue};
        if !([_side == 1, _root, _i call _fnc_data] call axr_fnc_hasOptions) then {continue};
        if (_used >= count _pool) then {
            private _new = _display ctrlCreate ["axr_ui_mark", -1];
            _new ctrlEnable false;
            _pool pushBack _new;
        };
        private _mark = _pool select _used;
        _used = _used + 1;
        _mark setVariable ["axr_row", _i];
        _mark ctrlSetPosition [_lx + pixelW, _y + _top, ((round (0.8 * _gw / pixelW)) max 2) * pixelW, _rowH - 2 * _top];
        _mark ctrlCommit 0;
        if (!ctrlShown _mark) then {_mark ctrlShow true};
    };
    for "_i" from _used to (count _pool) - 1 do {
        if (ctrlShown (_pool select _i)) then {(_pool select _i) ctrlShow false};
    };
} forEach [
    [13, (_ars getOrDefault ["tab" + str (missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1]), [""]]) select 0, 0],
    [14, ["", "CfgWeapons"] select (axr_enableRightPanel && {(_right get "mode") == "att"}), 1],
    [15, ["", "CfgWeapons"] select ((_right get "mode") == "cargo"), 1]
];
