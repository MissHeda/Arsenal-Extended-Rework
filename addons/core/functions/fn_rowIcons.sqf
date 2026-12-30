/*
 * axr_fnc_rowIcons - three small squares, one above the other, left of the picture of every visible row that has
 * options, as far from the edge as from the picture (setting, on by default; axr_fnc_iconInset makes the room). Called every frame by axr_fnc_tick, works only when list, rows or scroll
 * position changed. A listbox draws nothing over its rows, so the squares are pictures on top; disabled, so mouse and
 * wheel reach the list.
 * Arguments: 0: state of the window <HASHMAP> (default: the Arsenal's)  1: its lists [[IDC, root of the classes, side], ...] (default: ACE's three)
 */
params [["_ars", axr_ars], ["_lists", []]];
private _display = _ars getOrDefault ["display", displayNull];
private _right = _ars get "right";
if (isNull _display || {isNil "_right"}) exitWith {};
private _pools = _ars getOrDefault ["marks", createHashMap, true];
private _bar = ctrlShown (_display displayCtrl 10) && {!(_ars getOrDefault ["loadouts", false])};
private _gw = pixelW * pixelGridNoUIScale * 0.25;
private _gh = pixelH * pixelGridNoUIScale * 0.25;
if (!finite _gw || {_gw <= 0}) exitWith {};
if (_lists isEqualTo []) then {
    _lists = [
        [13, (_ars getOrDefault ["tab" + str (missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1]), [""]]) select 0, 0],
        [14, ["", "CfgWeapons"] select (axr_enableRightPanel && {(_right get "mode") == "att"}), 1],
        [15, ["", _right getOrDefault ["root", "CfgWeapons"]] select ((_right get "mode") == "cargo"), 1]
    ];
};
{
    _x params ["_idc", "_root", "_side"];
    private _list = _display displayCtrl _idc;
    private _pool = _pools getOrDefault [_idc, [], true];
    private _show = axr_showIcon && {axr_enableArsenal} && {_bar} && {_root != ""} && {ctrlShown _list} && {ctrlFade _list < 0.5}
        && {(missionNamespace getVariable ["axr_cl_listSide", -1]) != _side};   // the open checklist covers the list
    private _there = _bar && {ctrlShown _list} && {ctrlFade _list < 0.5} && {(missionNamespace getVariable ["axr_cl_listSide", -1]) != _side};
    if (_idc == 15) then {
        if (ctrlShown _list) then {[_ars] call axr_fnc_tableFit};
        [_there, _ars] call axr_fnc_rowEnds;
    };
    ([_idc] call axr_fnc_iconInset) params ["_shift", "_sq", "_gap", "_left"];
    // the setting changed, or ACE placed the list anew: move it to its place
    private _orig = if (_side == 0) then {(_ars get "left") get "orig"} else {_right get ("orig" + str _idc)};
    private _pos = ctrlPosition _list;
    private _wide = if (isNil "_orig" || {_idc == 15}) then {0} else {[_list, _pos select 3, (_orig select 2) - _shift] call axr_fnc_listWide};
    if (_idc != 15 && {!isNil "_orig"} && {abs ((_pos select 0) - (_orig select 0) - _shift) > 0.5 * pixelW || {abs ((_pos select 2) - _wide) > 0.25 * pixelW}}) then {
        _pos set [0, (_orig select 0) + _shift];
        _pos set [2, _wide];
        _list ctrlSetPosition _pos;
        _list ctrlCommit 0;
    };
    private _table = _idc == 15;
    private _fnc_data = {if (_table) then {_list lnbData [_this, 0]} else {_list lbData _this}};
    private _count = if (_table) then {(lnbSize _list) select 0} else {lbSize _list};
    private _sig = [_show, _pos, _count, 0 call _fnc_data, (_count - 1) call _fnc_data, (ctrlScrollValues _list) select 0, _ars getOrDefault ["rowGen", 0], _root, if (_table) then {lnbCurSelRow _list} else {lbCurSel _list}];
    if (_sig isEqualTo (_ars getOrDefault ["markSig" + str _idc, []])) then {continue};
    _ars set ["markSig" + str _idc, _sig];
    // the bright bar of the selected row reaches to the edge, behind the squares
    private _strips = _ars getOrDefault ["strips", createHashMap, true];
    private _strip = _strips getOrDefault [_idc, controlNull];
    if (!_show) then {
        _strip ctrlShow false;
        {if (ctrlShown _x) then {{_x ctrlShow false} forEach (_x getVariable "axr_squares")}} forEach _pool;
        continue;
    };
    _pos params ["_lx", "_ly", "_lw", "_lh"];
    ([_list] call axr_fnc_listView) params ["_first", "_fits", "_rowH"];
    if (_rowH <= 0) then {continue};
    // whole pixels, so that they stay sharp squares
    private _step = _sq + ((round (0.6 * _sq)) max 2);
    private _px = round ((_lx - _shift - safeZoneX) / pixelW) + _left;
    if (!_table) then {
        if (isNull _strip) then {
            _strip = _display ctrlCreate ["axr_ui_plate", -1];
            _strip ctrlEnable false;
            _strips set [_idc, _strip];
        };
        private _top = _ly + ((lbCurSel _list) - _first) * _rowH;
        private _bottom = (_top + _rowH) min (_ly + _lh);
        _top = _top max _ly;
        private _seen = lbCurSel _list >= 0 && {_shift > 0} && {_bottom - _top > pixelH};
        if (_seen) then {
            _strip ctrlSetBackgroundColor (([_idc] call axr_fnc_listMetrics) select 3);
            // the engine starts the bar two pixels inside the list, at every resolution measured
            _strip ctrlSetPosition [_lx - _shift + 2 * pixelW, _top, _shift, _bottom - _top];
            _strip ctrlCommit 0;
        };
        _strip ctrlShow _seen;
    };
    private _used = 0;
    for "_i" from floor _first to ((ceil (_first + _fits)) min _count) - 1 do {
        private _y = _ly + (_i - _first) * _rowH;
        // a row cut at the top or bottom has none
        if (_y < _ly - 0.1 * _rowH || {_y + 0.9 * _rowH > _ly + _lh}) then {continue};
        // the - button of the selected row stands there
        if (_table && {_i == lnbCurSelRow _list}) then {continue};
        if !([_side == 1, _root, _i call _fnc_data, _ars] call axr_fnc_hasOptions) then {continue};
        if (_used >= count _pool) then {
            private _squares = [0, 0, 0] apply {_display ctrlCreate ["axr_ui_mark", -1]};
            {_x ctrlEnable false} forEach _squares;
            (_squares select 0) setVariable ["axr_squares", _squares];
            _pool pushBack (_squares select 0);
        };
        private _mark = _pool select _used;
        _used = _used + 1;
        _mark setVariable ["axr_row", _i];
        private _py = round ((_y + 0.5 * _rowH - safeZoneY) / pixelH - 0.5 * (3 * _sq + 2 * (_step - _sq)));
        {
            _x ctrlSetPosition [safeZoneX + _px * pixelW, safeZoneY + (_py + _forEachIndex * _step) * pixelH, _sq * pixelW, _sq * pixelH];
            _x ctrlCommit 0;
            if (!ctrlShown _x) then {_x ctrlShow true};
        } forEach (_mark getVariable "axr_squares");
    };
    for "_i" from _used to (count _pool) - 1 do {
        if (ctrlShown (_pool select _i)) then {{_x ctrlShow false} forEach ((_pool select _i) getVariable "axr_squares")};
    };
} forEach _lists;
