/*
 * axr_fnc_rowEnds - right end of the rows of the container list (15): the mod's logo as in the left list, on the selected row the +
 * button instead (Mia 2026-12-26). The engine keeps its own + a scroll bar's width away from the scroll bar and cannot be told
 * otherwise, so that one is made invisible and ours stands at the scroll bar; ACE enables and disables its own, ours follows.
 * Pictures on top of the list, as axr_fnc_rowIcons does it. Called by it every frame, works only when something changed.
 * Arguments: 0: whether the list is there to be seen <BOOL>
 *            1: state of the window <HASHMAP> (default: the Arsenal's; axr_veh_fnc_onLoad makes one with "display" and "right" > "orig15")
 *               "plusClick": what a click on the + does <CODE> (default: ACE's)
 */
params [["_show", false, [false]], ["_ars", axr_ars]];
private _display = _ars get "display";
private _list = _display displayCtrl 15;
private _engine = _display displayCtrl 102;
private _right = _ars get "right";
if (isNull _list || {isNil "_right"} || {!("orig15" in _right)}) exitWith {};
private _orig = _right get "orig15";
private _ends = _ars getOrDefault ["ends", []];
if (_ends isEqualTo []) then {
    private _strip = _display ctrlCreate ["axr_ui_plate", -1];
    _strip ctrlEnable false;
    private _plus = _display ctrlCreate ["axr_ui_plus", -1];
    _plus ctrlAddEventHandler ["ButtonClick", _ars getOrDefault ["plusClick", {[ctrlParent (_this select 0), 1] call ace_arsenal_fnc_buttonCargo}]];
    {_x ctrlShow false} forEach [_strip, _plus];
    _ends = [_strip, _plus, []];
    _ars set ["ends", _ends];
    // faded as well: switched off (the item does not fit) it has a dark background no command changes
    _engine ctrlSetFade 1;
    _engine ctrlCommit 0;
    _engine ctrlSetText "";
    {_engine call _x} forEach [{_this ctrlSetBackgroundColor [0, 0, 0, 0]}, {_this ctrlSetActiveColor [0, 0, 0, 0]}];
};
_ends params ["_strip", "_plus", "_pool"];
private _on = ctrlEnabled _engine;
if (ctrlEnabled _plus isNotEqualTo _on) then {_plus ctrlEnable _on};
private _count = (lnbSize _list) select 0;
private _sel = lnbCurSelRow _list;
private _mode = missionNamespace getVariable ["ace_arsenal_enableModIcons", 1];
private _pos = ctrlPosition _list;
private _sig = [_show, _pos, _count, _list lnbData [0, 0], _list lnbData [_count - 1, 0], (ctrlScrollValues _list) select 0, _ars getOrDefault ["rowGen", 0], _sel, _mode, ctrlPosition _engine];
if (_sig isEqualTo (_ars getOrDefault ["endSig", []])) exitWith {};
_ars set ["endSig", _sig];
private _fnc_hide = {
    params ["_from"];
    for "_i" from _from to (count _pool) - 1 do {if (ctrlShown (_pool select _i)) then {(_pool select _i) ctrlShow false}};
};
([_list] call axr_fnc_listView) params ["_first", "_fits", "_rowH", "", "_more"];
if (!_show || {_rowH <= 0}) exitWith {
    {_x ctrlShow false} forEach [_strip, _plus];
    [0] call _fnc_hide;
};
_pos params ["_lx", "_ly", "", "_lh"];
private _row = (round (_rowH / pixelH)) * pixelW;
private _bar = [false] call axr_fnc_barWidth;
private _px = _lx + (_orig select 2) - _bar - _row;   // left edge of the + and of the logos
private _pw = _row + (round ((_bar - ([true] call axr_fnc_barWidth)) / pixelW)) * pixelW;   // up to the scroll bar
private _in = (floor (0.5 * (_pw - _row) / pixelW)) * pixelW;   // the logos end inside the edges of the + (Mia 2026-12-26)
private _used = 0;
private _selShown = false;
for "_i" from floor _first to ((ceil (_first + _fits)) min _count) - 1 do {
    private _y = _ly + (_i - _first) * _rowH;
    if (_y < _ly - 0.1 * _rowH || {_y + 0.9 * _rowH > _ly + _lh}) then {continue};   // cut at the top or bottom
    if (_i == _sel) then {
        _selShown = true;
        // the engine places its own on whole pixels, now and then one beside the row's; the bright bar ends one pixel further
        (ctrlPosition _engine) params ["_from", "_ey", "", "_eh"];
        private _h = _rowH;
        if (abs (_ey - _y) < 3 * pixelH && {abs (_eh - _rowH) < 3 * pixelH}) then {_y = _ey; _h = _eh};
        _plus ctrlSetPosition [_px, _y, _pw, _h];
        // where it stands is only right while the engine draws it: else the place it had, or the measured one
        private _froms = _ars getOrDefault ["plusFrom", createHashMap, true];
        _from = _from - _lx;
        if (_px - _lx - _from > -2 * pixelW && {_px - _lx - _from < 0.03}) then {
            _froms set [_more > 0, _from];
        } else {
            _from = _froms getOrDefault [_more > 0, [_px - _lx, (_orig select 2) - 2 * _bar] select (_more > 0)];
        };
        _from = _lx + _from + pixelW;
        private _gap = _px - _from;
        private _fill = _gap > 0.5 * pixelW;
        if (_fill) then {
            _strip ctrlSetBackgroundColor (([15] call axr_fnc_listMetrics) select 3);
            _strip ctrlSetPosition [_from, _y, _gap, _h];
            _strip ctrlCommit 0;
        };
        _strip ctrlShow _fill;
        _plus ctrlCommit 0;
        continue;
    };
    private _logo = [_list lnbData [_i, 0], _mode] call axr_fnc_rowLogo;
    if (_logo == "") then {continue};
    if (_used >= count _pool) then {
        private _new = _display ctrlCreate ["axr_ui_logo", -1];
        _new ctrlEnable false;
        _pool pushBack _new;
    };
    private _picture = _pool select _used;
    _used = _used + 1;
    if (ctrlText _picture != _logo) then {_picture ctrlSetText _logo};
    _picture ctrlSetPosition [_px + _in, _y, _row, _rowH];
    _picture ctrlCommit 0;
    if (!ctrlShown _picture) then {_picture ctrlShow true};
};
if (!_selShown) then {_strip ctrlShow false};
if (ctrlShown _plus isNotEqualTo _selShown) then {_plus ctrlShow _selShown};
[_used] call _fnc_hide;
