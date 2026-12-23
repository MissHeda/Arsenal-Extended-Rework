/*
 * axr_fnc_layoutClean - checks a stored layout and returns a valid one. Pure: reads and writes nothing else.
 * Whatever is wrong (not an array, other version, wrong type, not finite, out of range, too long) falls back to the
 * default of that part, the rest is kept.
 * Layout (profileNamespace "axr_layout", the format of earlier versions is kept):
 *   [1, folded option keys <ARRAY of STRING>, panel folded [left, right] <BOOL>,
 *    [-1, -1], [-1, -1]]   panel heights and list widths: could be dragged until 2026-12-23, always the default now
 * Arguments: 0: stored value <ANY>
 * Return: layout <ARRAY>
 */
params [["_raw", []]];
private _default = [1, [], [false, false], [-1, -1], [-1, -1]];
if !(_raw isEqualType [] && {count _raw == 5} && {(_raw param [0, 0]) isEqualTo 1}) exitWith {_default};
_raw params ["", ["_folded", []], ["_panel", []], "", ""];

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

[
    1,
    _keys,
    [_panel, _isBool, false] call _fnc_pair,
    [-1, -1],
    [-1, -1]
]
