/*
 * axr_fnc_sortName - a name the way it is sorted: small letters, every number filled up to six digits, so that
 * "Rope 3.2 meters" comes before "Rope 12.2 meters". Digits after a decimal point stay as they are (5.56 before 5.7).
 * Letters with marks stand with their plain letter ("Überlebensweste" under U, not before A).
 * Kept for the rest of the game: every tab switch sorts thousands of the same names.
 * Arguments: 0: name <STRING> or item config <CONFIG>
 * Return: <STRING>
 */
params [["_name", "", ["", configNull]]];
if (_name isEqualType configNull) then {_name = getText (_name >> "displayName")};
private _cache = uiNamespace getVariable "axr_sortNames";
if (isNil "_cache") then {
    _cache = createHashMap;
    uiNamespace setVariable ["axr_sortNames", _cache];
};
private _known = _cache get _name;
if (!isNil "_known") exitWith {_known};
private _key = _name;
if (selectMax (toArray _name + [0]) > 127) then {
    {_name = _name regexReplace [_x select 0, _x select 1]} forEach [
        ["(Ä|ä|Á|á|À|à|Â|â|Å|å|Ą|ą)/g", "a"], ["(Ö|ö|Ó|ó|Ô|ô|Ø|ø|Ő|ő)/g", "o"], ["(Ü|ü|Ú|ú|Ů|ů|Ű|ű)/g", "u"], ["(ß)/g", "ss"],
        ["(É|é|È|è|Ê|ê|Ě|ě|Ę|ę)/g", "e"], ["(Í|í|Î|î)/g", "i"], ["(Č|č|Ć|ć|Ç|ç)/g", "c"], ["(Š|š|Ś|ś)/g", "s"],
        ["(Ž|ž|Ź|ź|Ż|ż)/g", "z"], ["(Ł|ł)/g", "l"], ["(Ń|ń|Ň|ň|Ñ|ñ)/g", "n"], ["(Ř|ř)/g", "r"], ["(Ý|ý)/g", "y"]
    ];
};
private _out = "";
private _from = 0;
{
    (_x select 0) params ["_digits", "_at"];
    private _decimal = _at > 1 && {_at - 1 == _from} && {_from > 0} && {(_name select [_at - 1, 1]) == "."};
    _out = _out + (_name select [_from, _at - _from]) + (["000000" select [0, (6 - count _digits) max 0], ""] select _decimal) + _digits;
    _from = _at + count _digits;
} forEach (_name regexFind ["[0-9]+"]);
private _sorted = toLowerANSI (_out + (_name select [_from]));
_cache set [_key, _sorted];
_sorted
