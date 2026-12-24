/*
 * axr_fnc_rowIcons - three small squares before the mod logo of every visible row that has options (Mia 2026-12-24, chosen
 * from four). Where a long name reaches them they stand lower, below the text; a model label stands behind them. Called every frame by
 * axr_fnc_tick, works only when list, rows or scroll position changed. A listbox draws nothing over its rows, so the
 * squares are pictures on top; disabled, so mouse and wheel reach the list.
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
    private _show = axr_rowMark != "off" && {axr_enableArsenal} && {_bar} && {_root != ""} && {ctrlShown _list} && {ctrlFade _list < 0.5}
        && {(missionNamespace getVariable ["axr_cl_listSide", -1]) != _side};   // the open checklist covers the list
    private _pos = ctrlPosition _list;
    private _table = _idc == 15;
    private _fnc_data = {if (_table) then {_list lnbData [_this, 0]} else {_list lbData _this}};
    private _count = if (_table) then {(lnbSize _list) select 0} else {lbSize _list};
    private _sig = [_show, _pos, _count, 0 call _fnc_data, (_count - 1) call _fnc_data, (ctrlScrollValues _list) select 0, _ars getOrDefault ["rowGen", 0], _root, axr_rowMark];
    if (_sig isEqualTo (_ars getOrDefault ["markSig" + str _idc, []])) then {continue};
    _ars set ["markSig" + str _idc, _sig];
    if (!_show) then {
        {if (ctrlShown _x) then {{_x ctrlShow false} forEach (_x getVariable "axr_squares")}} forEach _pool;
        continue;
    };
    _pos params ["_lx", "_ly", "_lw", "_lh"];
    ([_list] call axr_fnc_listView) params ["_first", "_fits", "_rowH", "", "_more"];
    if (_rowH <= 0) then {continue};
    // the column of the dots: before the logo (a row wide), in the container list before the amount
    private _inner = _lw - ([0, 0.0205] select (_more > 0));
    private _side1 = _rowH * _gw / _gh;   // a row's height as a width
    // whole pixels, so that they stay sharp squares: an eighth of the row, a gap of about half a square
    private _sq = (round (0.125 * _rowH / pixelH)) max 3;
    private _step = _sq + ((round (0.55 * _sq)) max 2);
    private _dotsX = _lx + (if (_table) then {0.72 * _lw - 7 * _gw} else {_inner - _side1 - 0.006 - 7 * _gw});
    private _font = (([_idc] call axr_fnc_listMetrics) select 0);
    private _size = ctrlFontHeight _list;
    private _columns = if (_table) then {lnbGetColumnsPosition _list} else {[]};
    private _used = 0;
    for "_i" from floor _first to ((ceil (_first + _fits)) min _count) - 1 do {
        private _y = _ly + (_i - _first) * _rowH;
        // a row cut at the top or bottom has none
        if (_y < _ly - 0.1 * _rowH || {_y + 0.9 * _rowH > _ly + _lh}) then {continue};
        if !([_side == 1, _root, _i call _fnc_data] call axr_fnc_hasOptions) then {continue};
        // text instead of dots: only a row without a text (no label, no room, container list) keeps the dots
        if (axr_rowMark == "text" && {!_table} && {(_list lbTextRight _i) != ""}) then {continue};
        if (_used >= count _pool) then {
            private _squares = [0, 0, 0] apply {_display ctrlCreate ["axr_ui_mark", -1]};
            {_x ctrlEnable false} forEach _squares;
            (_squares select 0) setVariable ["axr_squares", _squares];
            _pool pushBack (_squares select 0);
        };
        private _mark = _pool select _used;
        _used = _used + 1;
        _mark setVariable ["axr_row", _i];
        // where the name ends: a picture is as wide as its texture, 0.0078 before it (measured 2026-12-23)
        private _name = if (_table) then {_list lnbText [_i, 1]} else {_list lbText _i};
        private _start = if (_table) then {0.0078 + (_columns param [1, 0]) * _inner} else {
            private _picture = _list lbPicture _i;
            0.0117 + _side1 * (axr_pictureAspect getOrDefaultCall [_picture, {
                if (_picture == "") exitWith {1};
                (getTextureInfo _picture) params [["_tw", 1], ["_th", 1]];
                if (_tw > 0 && {_th > 0}) then {(_tw / _th) min 4} else {1}
            }, true])
        };
        private _nameW = if (_font == "" || {_size <= 0}) then {0} else {_name getTextWidth [_font, _size]};
        // icon and text: the dots stand before the text, which ends at the logo or at the end of the row
        private _x1 = _dotsX;
        private _label = if (_table) then {""} else {_list lbTextRight _i};
        if (_label != "") then {
            private _logo = [_side1 + 0.005, 0] select ((_list lbPictureRight _i) == "");
            _x1 = _lx + _inner - _logo - 0.0117 - (_label getTextWidth [_font, _size]) - 7 * _gw;
        };
        private _low = _lx + _start + _nameW > _x1 - 1.5 * _gw;
        _mark setVariable ["axr_low", _low];
        private _px = round ((_x1 - safeZoneX) / pixelW);
        private _py = round ((_y + ([0.5, 0.86] select _low) * _rowH - safeZoneY) / pixelH - 0.5 * _sq);
        {
            _x ctrlSetPosition [safeZoneX + (_px + _forEachIndex * _step) * pixelW, safeZoneY + _py * pixelH, _sq * pixelW, _sq * pixelH];
            _x ctrlCommit 0;
            if (!ctrlShown _x) then {_x ctrlShow true};
        } forEach (_mark getVariable "axr_squares");
    };
    for "_i" from _used to (count _pool) - 1 do {
        if (ctrlShown (_pool select _i)) then {{_x ctrlShow false} forEach ((_pool select _i) getVariable "axr_squares")};
    };
} forEach [
    [13, (_ars getOrDefault ["tab" + str (missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1]), [""]]) select 0, 0],
    [14, ["", "CfgWeapons"] select (axr_enableRightPanel && {(_right get "mode") == "att"}), 1],
    [15, ["", "CfgWeapons"] select ((_right get "mode") == "cargo"), 1]
];
