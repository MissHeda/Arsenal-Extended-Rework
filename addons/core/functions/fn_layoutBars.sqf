/*
 * axr_fnc_layoutBars - what stands in ACE's weight field and load bar, every frame, works only when a value changed.
 *  - weight (801): ACE writes it right-aligned; as wide as its text it stands on the left, like the item's name opposite
 *  - load bar (701 in group 7): a thin bar with its name and the per cent above it
 * Called by axr_fnc_layoutBack.
 */
private _ars = axr_ars;
private _display = _ars get "display";
private _gw = pixelW * pixelGridNoUIScale * 0.25;
private _gh = pixelH * pixelGridNoUIScale * 0.25;

private _weight = _display displayCtrl 801;
private _text = ctrlText _weight;
if (_text isNotEqualTo (_ars getOrDefault ["weightText", ""])) then {
    _ars set ["weightText", _text];
    private _max = ((_ars get "base") getOrDefault [8, [0, 0, 80 * _gw, 0]]) select 2;
    // ctrlTextWidth holds the 0.008 the engine leaves free on both sides
    _weight ctrlSetPosition [0, 0, (ctrlTextWidth _weight) min _max, 7 * _gh];
    _weight ctrlCommit 0;
};

private _bar = _display displayCtrl 701;
private _group = _display displayCtrl 7;
if (isNull _bar || {isNull _group}) exitWith {};
private _words = _ars getOrDefault ["loadWords", []];
if (_words isEqualTo []) then {
    private _w = (ctrlPosition _group) select 2;
    private _track = _display ctrlCreate ["axr_ui_line", -1, _group];
    _track ctrlSetPosition [2 * _gw, 4.4 * _gh, _w - 4 * _gw, 1 * _gh];
    _bar ctrlSetPosition [2 * _gw, 4.4 * _gh, _w - 4 * _gw, 1 * _gh];
    private _name = _display ctrlCreate ["axr_ui_loadWord", -1, _group];
    _name ctrlSetPosition [2 * _gw - 0.008, 0, 0.6 * _w, 4.4 * _gh];
    _name ctrlSetText localize "STR_axr_load";
    private _value = _display ctrlCreate ["axr_ui_loadValue", -1, _group];
    _value ctrlSetPosition [0.6 * _w, 0, 0.4 * _w - 2 * _gw + 0.008, 4.4 * _gh];
    {_x ctrlCommit 0} forEach [_track, _bar, _name, _value];
    _words = [_name, _value];
    _ars set ["loadWords", _words];
    _ars set ["loadValue", -1];
};
private _load = round (100 * progressPosition _bar);
if (_load != (_ars get "loadValue")) then {
    _ars set ["loadValue", _load];
    (_words select 1) ctrlSetText format ["%1 %2", _load, "%"];
};
