/*
 * axr_fnc_wild - turns a list of wildcard patterns ("*" any text, "?" one character; separated by comma,
 * semicolon or space; case does not matter) into one regular expression for lower-case class names.
 * A pattern without * and ? is a part of the name: "pilot" is the same as "*pilot*". With one it has to match the whole
 * name. The same for the whitelist and both blacklists (Mia 2026-12-28).
 * Arguments: 0: patterns <STRING>      Return: <STRING> "" when the list is empty
 */
params [["_text", "", [""]]];
private _parts = [];
{
    private _out = "";
    {
        _out = _out + (switch (true) do {
            case (_x == "*"): {".*"};
            case (_x == "?"): {"."};
            case (_x in [".", "+", "(", ")", "[", "]", "{", "}", "^", "$", "|", "\", "/"]): {"\" + _x};
            default {_x};
        });
    } forEach ((toLowerANSI _x) splitString "");
    if (_out != "") then {
        if (_x find "*" == -1 && {_x find "?" == -1}) then {_out = ".*" + _out + ".*"};
        _parts pushBack _out;
    };
} forEach (_text splitString ",; ");
if (_parts isEqualTo []) exitWith {""};
"(?:" + (_parts joinString "|") + ")"
