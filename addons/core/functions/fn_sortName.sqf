/*
 * axr_fnc_sortName - a name the way it is sorted: small letters, every number filled up to six digits, so that
 * "Rope 3.2 meters" comes before "Rope 12.2 meters". Digits after a decimal point stay as they are (5.56 before 5.7).
 * Arguments: 0: name <STRING> or item config <CONFIG>
 * Return: <STRING>
 */
params [["_name", "", ["", configNull]]];
if (_name isEqualType configNull) then {_name = getText (_name >> "displayName")};
private _out = "";
private _from = 0;
{
    (_x select 0) params ["_digits", "_at"];
    private _decimal = _at > 1 && {_at - 1 == _from} && {_from > 0} && {(_name select [_at - 1, 1]) == "."};
    _out = _out + (_name select [_from, _at - _from]) + (["000000" select [0, (6 - count _digits) max 0], ""] select _decimal) + _digits;
    _from = _at + count _digits;
} forEach (_name regexFind ["[0-9]+"]);
toLowerANSI (_out + (_name select [_from]))
