/*
 * axr_fnc_layoutClean - checks a stored layout and returns a valid one. Pure: reads and writes nothing else.
 * Whatever is wrong (not an array, other version, wrong type, not finite, out of range, too long) falls back to the
 * default of that part, the rest is kept.
 * Layout (profileNamespace "axr_layout", grid units of the ACE Arsenal, -1 = ACE's / Arsenal Extended's size):
 *   [1, folded option keys <ARRAY of STRING>, panel folded [left, right] <BOOL>,
 *    panel height [left, right] <NUMBER>, list width [left, right] <NUMBER>]
 * Arguments: 0: stored value <ANY>
 * Return: layout <ARRAY>
 */
params [["_raw", []]];
private _default = [1, [], [false, false], [-1, -1], [-1, -1]];
if !(_raw isEqualType [] && {count _raw == 5} && {(_raw param [0, 0]) isEqualTo 1}) exitWith {_default};
_raw params ["", ["_folded", []], ["_panel", []], ["_height", []], ["_width", []]];

private _keys = [];
if (_folded isEqualType []) then {
    {
        if (!isNil "_x" && {_x isEqualType ""} && {count _x > 2} && {count _x <= 80}) then {_keys pushBackUnique toLowerANSI _x};
        if (count _keys >= 500) exitWith {};
    } forEach _folded;
};

private _fnc_pair = {
    params ["_value", "_check", "_fallback"];
    if !(_value isEqualType [] && {count _value == 2}) exitWith {[_fallback, _fallback]};
    _value apply {if (isNil "_x") then {_fallback} else {[_fallback, _x] select (_x call _check)}}
};
private _isBool = {_this isEqualType false};
// -1 or a size in range (heights: header 12 up to a 4k screen at the smallest interface, widths: ACE's 80 and more)
private _isHeight = {_this isEqualType 0 && {finite _this} && {_this == -1 || {_this >= 12 && {_this <= 2000}}}};
private _isWidth = {_this isEqualType 0 && {finite _this} && {_this == -1 || {_this >= 80 && {_this <= 2000}}}};

[
    1,
    _keys,
    [_panel, _isBool, false] call _fnc_pair,
    [_height, _isHeight, -1] call _fnc_pair,
    [_width, _isWidth, -1] call _fnc_pair
]
