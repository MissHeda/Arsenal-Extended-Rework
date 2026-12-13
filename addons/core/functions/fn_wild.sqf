/*
 * axr_fnc_wild - turns a list of wildcard patterns ("*" any text, "?" one character; separated by comma,
 * semicolon or space; case does not matter) into one regular expression for lower-case class names.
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
    if (_out != "") then {_parts pushBack _out};
} forEach (_text splitString ",; ");
if (_parts isEqualTo []) exitWith {""};
"(?:" + (_parts joinString "|") + ")"
