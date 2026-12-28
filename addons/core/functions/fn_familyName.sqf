/*
 * axr_fnc_familyName - what display names have in common at the start, cut back to whole words and closed brackets
 * ("EOTech XPS3 (Schwarz)" / "EOTech XPS3 (Sand)" -> "EOTech XPS3", not "EOTech XPS3 (S").
 * Arguments: 0: display names <ARRAY of STRING>      Return: <STRING> "" when less than 3 characters are left
 */
params ["_names"];
if (_names isEqualTo []) exitWith {""};
// (the slash is written as \x2F: a "/" in a pattern starts its flags)
private _separator = "[\s\(\)\[\]\-,:\x2F+|]";
private _word = "[^\s\(\)\[\]\-,:\x2F+|]";
forceUnicode 0;
private _label = _names select 0;
{
    private _n = (count _label) min (count _x);
    private _i = 0;
    while {_i < _n && {(_label select [_i, 1]) isEqualTo (_x select [_i, 1])}} do {_i = _i + 1};
    _label = _label select [0, _i];
} forEach _names;
private _n = count _label;
private _inWord = false;
if (_n > 0 && {!((_label select [_n - 1, 1]) regexMatch _separator)}) then {
    {if (count _x > _n && {!((_x select [_n, 1]) regexMatch _separator)}) exitWith {_inWord = true}} forEach _names;
};
if (_inWord) then {_label = _label regexReplace [_word + "+$", ""]};
_label = _label regexReplace [_separator + "+$", ""];
_label = _label regexReplace ["[\(\[][^\)\]]*$", ""];
_label = _label regexReplace [_separator + "+$", ""];
if (count _label < 3) then {_label = ""};
forceUnicode -1;
_label
