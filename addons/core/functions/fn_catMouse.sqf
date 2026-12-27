/*
 * axr_fnc_catMouse - mouse wheel and scroll bar of the catalogue.
 *   "wheel"  over the tabs: a tab on; over the tiles or their scroll bar: most of a row. Options and stats scroll by themselves
 *   "down"   on the scroll bar: takes hold of the thumb, beside it the thumb jumps to the mouse
 *   "move"   the thumb follows   "up" lets go
 * Arguments: 0: what <STRING>  1: turn of the wheel <NUMBER>  2: place of the mouse [x, y] <ARRAY> (default: where it is)
 */
params [["_what", "", [""]], ["_turn", 0, [0]], ["_mouse", getMousePosition, [[]]]];
private _cat = axr_cat;
if (count _cat == 0) exitWith {};
_mouse params ["_mx", "_my"];
private _fnc_in = {
    params ["_x", "_y", "_w", "_h"];
    _mx >= _x && {_mx <= _x + _w} && {_my >= _y} && {_my <= _y + _h}
};
if (_what == "up") exitWith {
    _cat set ["drag", []];
    if ("takeAt" in _cat) then {_cat set ["takeAt", -1]};   // a double click let go: axr_fnc_catTick takes the item
};
if (_what == "wheel") exitWith {
    // window and tiles both report the same turn
    if (_turn == 0 || {(_cat get "wheelFrame") == diag_frameNo}) exitWith {};
    // an open sort field scrolls its own list
    if (ctrlType focusedCtrl (_cat get "display") == 4) exitWith {};
    _cat set ["wheelFrame", diag_frameNo];
    private _way = [1, -1] select (_turn > 0);
    if ((_cat get "tabPos") call _fnc_in) exitWith {["step", _way] call axr_fnc_catTabs};
    if ((_cat get "gridPos") call _fnc_in || {(_cat get "barPos") call _fnc_in}) then {
        [(_cat get "target") + _way * 0.75 * (_cat get "rowH")] call axr_fnc_catScroll;
    };
};
private _max = _cat get "max";
if (_max <= 0) exitWith {};
(_cat get "barPos") params ["", "_by", "", "_bh"];
private _thumbH = _cat get "thumbH";
if (_what == "down") then {
    private _top = (ctrlPosition (_cat get "thumb")) select 1;
    private _on = _my >= _top && {_my <= _top + _thumbH};
    // [distance from the thumb's top, the engine reported the button pressed]
    _cat set ["drag", [[0.5 * _thumbH, _my - _top] select _on, false]];
};
private _drag = _cat get "drag";
if (_drag isEqualTo []) exitWith {};
[_max * (_my - (_drag select 0) - _by) / ((_bh - _thumbH) max pixelH), true] call axr_fnc_catScroll;
