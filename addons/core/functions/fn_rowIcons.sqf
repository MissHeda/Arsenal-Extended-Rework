/*
 * axr_fnc_rowIcons - a small white corner on the top right of the picture of every visible row that has options (Mia
 * 2026-12-23). Called every frame by axr_fnc_tick, works only when list, rows or scroll position changed. A listbox
 * draws nothing over its pictures, so the marks are pictures on top; disabled, so mouse and wheel reach the list.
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
    ([_list] call axr_fnc_listView) params ["_first", "_fits", "_rowH", "", "_more"];
    if (_rowH <= 0) then {continue};
    // a picture is a row high and as wide as its texture; the engine's margin before it (0.0078) is in interface units,
    // not grid (measured 2026-12-23). In the container list it starts at the first column, which the scroll bar narrows
    private _x0 = _lx + 0.0078;
    if (_table) then {_x0 = _x0 + ((lnbGetColumnsPosition _list) select 0) * (_lw - ([0, 0.0205] select (_more > 0)))};
    private _s = (0.43 * _rowH / _gh) min 5;
    private _used = 0;
    for "_i" from floor _first to ((ceil (_first + _fits)) min _count) - 1 do {
        private _y = _ly + (_i - _first) * _rowH;
        // a row cut at the top or bottom has none
        if (_y < _ly - 0.1 * _rowH || {_y + _s * _gh > _ly + _lh}) then {continue};
        if !([_side == 1, _root, _i call _fnc_data] call axr_fnc_hasOptions) then {continue};
        private _picture = if (_table) then {_list lnbPicture [_i, 0]} else {_list lbPicture _i};
        private _aspect = axr_pictureAspect getOrDefaultCall [_picture, {
            if (_picture == "") exitWith {1};
            (getTextureInfo _picture) params [["_tw", 1], ["_th", 1]];
            if (_tw > 0 && {_th > 0}) then {(_tw / _th) min 4} else {1}
        }, true];
        if (_used >= count _pool) then {
            private _new = _display ctrlCreate ["axr_ui_mark", -1];
            _new ctrlEnable false;
            _pool pushBack _new;
        };
        private _mark = _pool select _used;
        _used = _used + 1;
        _mark setVariable ["axr_row", _i];
        _mark ctrlSetPosition [_x0 + (_aspect * _rowH / _gh - _s) * _gw, _y, _s * _gw, _s * _gh];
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
