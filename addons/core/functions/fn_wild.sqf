/*
 * axr_fnc_wild - turns a list of wildcard patterns ("*" any text, "?" one character; separated by comma,
 * semicolon or space; case does not matter) into one regular expression for lower-case class names.
 * A pattern is a part of the name, also with a wildcard inside: "pilot" is the same as "*pilot*", "AK12*545" finds
 * arifle_AK12_GL_545_F. Only a * at the end alone means "starts with" ("H_*"), one at the start alone "ends with"
 * ("*_tna_F"). The same for the whitelist and both blacklists (Mia 2026-12-28, wildcard inside 2026-12-30).
 * Arguments: 0: patterns <STRING>      Return: <STRING> "" when the list is empty
 */
params [["_text", "", [""]]];
private _parts = [];
{
    private _out = "";
    private _start = (_x select [0, 1]) == "*";
    private _end = (_x select [count _x - 1]) == "*";
    private _core = _x trim ["*", 0];
    {
        _out = _out + (switch (true) do {
            case (_x == "*"): {".*"};
            case (_x == "?"): {"."};
            case (_x in [".", "+", "(", ")", "[", "]", "{", "}", "^", "$", "|", "\", "/"]): {"\" + _x};
            default {_x};
        });
    } forEach ((toLowerANSI _core) splitString "");
    private _whole = _start isNotEqualTo _end && {(_core find "*") == -1};
    if (!_whole || _start) then {_out = ".*" + _out};
    if (!_whole || _end) then {_out = _out + ".*"};
    _parts pushBack _out;
} forEach (_text splitString ",; ");
if (_parts isEqualTo []) exitWith {""};
"(?:" + (_parts joinString "|") + ")"
