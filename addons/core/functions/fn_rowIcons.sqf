/*
 * axr_fnc_rowIcons - a small symbol (sliders) in every visible row that has variants, left of the mod icon (called every frame by
 * axr_fnc_tick, works only when list, rows or scroll position changed). A listbox row has one picture on each side and
 * both are taken, so the symbols are buttons on top: the tooltip says what can be changed, a click selects the row and
 * opens a folded option panel.
 */
private _ars = axr_ars;
private _display = _ars getOrDefault ["display", displayNull];
private _right = _ars get "right";
if (isNull _display || {isNil "_right"}) exitWith {};
private _pools = _ars getOrDefault ["brushes", createHashMap, true];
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
    private _count = lbSize _list;
    private _sig = [_show, _pos, _count, _list lbData 0, _list lbData (_count - 1), (ctrlScrollValues _list) select 0, _ars getOrDefault ["rowGen", 0], _root];
    if (_sig isEqualTo (_ars getOrDefault ["brushSig" + str _idc, []])) then {continue};
    _ars set ["brushSig" + str _idc, _sig];
    if (!_show) then {
        {if (ctrlShown _x) then {_x ctrlShow false}} forEach _pool;
        continue;
    };
    _pos params ["_lx", "_ly", "_lw", "_lh"];
    ([_idc] call axr_fnc_listMetrics) params ["_font", "", "_rowH"];
    if (_rowH <= 0) then {continue};
    private _fits = _lh / _rowH;
    private _scrolls = _count > _fits + 0.01;
    private _first = if (_scrolls) then {(((ctrlScrollValues _list) select 0) max 0) * (_count - _fits)} else {0};
    private _s = (0.72 * _rowH / _gh) min 7;
    // the mod icon is a row high; the engine keeps 2 grid to the edge, 5.1 with a scroll bar
    private _edge = _lx + _lw - ([2, 5.1] select _scrolls) * _gw;
    private _iconW = _rowH / _gh * _gw;
    private _used = 0;
    for "_i" from floor _first to ((ceil (_first + _fits)) min _count) - 1 do {
        private _y = _ly + (_i - _first) * _rowH;
        // a row cut at the top or bottom has none
        if (_y < _ly - 0.2 * _rowH || {_y + _rowH > _ly + _lh + 0.2 * _rowH}) then {continue};
        private _cls = _list lbData _i;
        if (_cls == "") then {continue};
        private _m = [_root, _cls, false] call axr_fnc_modelOf;
        if (isNil "_m") then {continue};
        // attachments: only with a second variant that fits this weapon, or there is no panel to open
        if (_idc == 14 && {count (((_right getOrDefault ["attAllowed", createHashMap]) getOrDefault [(_m select 0) get "key", [0, []]]) select 1) < 2}) then {continue};
        private _tip = [_m select 0] call axr_fnc_rowTip;
        if (_tip == "") then {continue};
        private _x1 = _edge - _iconW - 1 * _gw;
        private _label = _list lbTextRight _i;
        if (_label != "" && {_font != ""}) then {
            private _end = if ((_list lbPictureRight _i) == "") then {_edge} else {_edge - _iconW - 1.5 * _gw};
            _x1 = _end - (_label getTextWidth [_font, ctrlFontHeight _list]) - 3 * _gw;
        };
        if (_used >= count _pool) then {
            private _new = _display ctrlCreate ["axr_ui_adjust", -1];
            _new setVariable ["axr_list", _list];
            _new setVariable ["axr_side", _side];
            _new ctrlAddEventHandler ["ButtonClick", {
                params ["_brush"];
                private _list = _brush getVariable ["axr_list", controlNull];
                private _row = _brush getVariable ["axr_row", -1];
                if (_row < 0 || {_row >= lbSize _list}) exitWith {};
                if (lbCurSel _list != _row) then {_list lbSetCurSel _row};
                private _i = _brush getVariable ["axr_side", 0];
                if (axr_enableLayout && {(axr_layout select 2) select _i}) then {
                    [(axr_ars get (["left", "right"] select _i)) get "headFold"] call axr_fnc_uiFold;
                };
            }];
            _new ctrlAddEventHandler ["MouseEnter", {(_this select 0) ctrlSetTextColor [0.96, 0.65, 0.14, 1]}];
            _new ctrlAddEventHandler ["MouseExit", {(_this select 0) ctrlSetTextColor [1, 1, 1, 1]}];
            // the wheel keeps scrolling the list below
            _new ctrlAddEventHandler ["MouseZChanged", {
                params ["_brush", "_z"];
                private _list = _brush getVariable ["axr_list", controlNull];
                private _h = ([ctrlIDC _list] call axr_fnc_listMetrics) select 2;
                private _more = lbSize _list - (((ctrlPosition _list) select 3) / (_h max 0.001));
                if (_more > 0) then {
                    _list ctrlSetScrollValues [((((ctrlScrollValues _list) select 0) - ([-3, 3] select (_z > 0)) / _more) max 0) min 1, -1];
                };
                true
            }];
            _pool pushBack _new;
        };
        private _brush = _pool select _used;
        _used = _used + 1;
        _brush setVariable ["axr_row", _i];
        _brush ctrlSetTooltip _tip;
        _brush ctrlSetPosition [_x1 - _s * _gw, _y + 0.5 * (_rowH - _s * _gh), _s * _gw, _s * _gh];
        _brush ctrlCommit 0;
        if (!ctrlShown _brush) then {_brush ctrlShow true};
    };
    for "_i" from _used to (count _pool) - 1 do {
        if (ctrlShown (_pool select _i)) then {(_pool select _i) ctrlShow false};
    };
} forEach [
    [13, (_ars getOrDefault ["tab" + str (missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1]), [""]]) select 0, 0],
    [14, ["", "CfgWeapons"] select (axr_enableRightPanel && {(_right get "mode") == "att"}), 1]
];
