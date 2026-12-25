/*
 * axr_fnc_sortName - display name of an item the way it is sorted: small letters, every number filled up to six digits, so
 * that "Rope 3.2 meters" comes before "Rope 12.2 meters".
 * Arguments: 0: item config <CONFIG>
 * Return: <STRING>
 */
params [["_cfg", configNull, [configNull]]];
private _name = getText (_cfg >> "displayName");
private _out = "";
private _from = 0;
{
    (_x select 0) params ["_digits", "_at"];
    _out = _out + (_name select [_from, _at - _from]) + ("000000" select [0, (6 - count _digits) max 0]) + _digits;
    _from = _at + count _digits;
} forEach (_name regexFind ["[0-9]+"]);
toLowerANSI (_out + (_name select [_from]))
