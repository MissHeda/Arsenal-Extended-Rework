/*
 * axr_fnc_setText - a text box of the settings window was confirmed: Enter, focus lost or window closed.
 * "Never group" with a broad pattern (a lone *, the prefix of a whole mod) gives every matching class a row of its
 * own; with a large mod ACE then lists hundreds of thousands of rows and the game freezes. Above 10,000 such
 * classes in one tab the change is not applied: the window says so, and a second Enter applies it.
 * Arguments: 0: settings display <DISPLAY>  1: setting <STRING>  2: text <STRING>  3: "enter", "focus" or "close"
 */
params ["_display", "_name", "_text", ["_how", "focus"]];
if ((missionNamespace getVariable [_name, ""]) isEqualTo _text) exitWith {};
private _note = _display getVariable ["axr_note", controlNull];
private _ok = true;
if (
    _name == "axr_blacklistGroup" && {axr_enableArsenal}
    && {!(_how == "enter" && {(_display getVariable ["axr_sureText", 0]) isEqualTo _text})}
) then {
    private _rows = [_text] call axr_fnc_setBroad;
    if (_rows > 10000) then {
        _ok = false;
        if (_how != "close") then {
            _display setVariable ["axr_sureText", _text];
            _note ctrlSetText format [localize "STR_axr_set_broad", _rows];
        };
    };
};
if (!_ok) exitWith {};
_display setVariable ["axr_sureText", nil];
if ([_name, _text] call axr_fnc_setWrite) then {_note ctrlSetText ""};
