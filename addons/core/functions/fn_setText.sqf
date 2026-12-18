/*
 * axr_fnc_setText - a text box of the settings window was confirmed: Enter, focus lost or window closed.
 * A broad blacklist pattern (a lone *, the prefix of a whole mod) gives every matching grouped class a row of its
 * own; with a large mod ACE then lists hundreds of thousands of rows and the game freezes. Above 10,000 such classes
 * in one tab the change is not applied: the window says so, and a second Enter applies it.
 * Arguments: 0: settings display <DISPLAY>  1: setting <STRING>  2: text <STRING>  3: "enter", "focus" or "close"
 */
params ["_display", "_name", "_text", ["_how", "focus"]];
private _note = _display getVariable ["axr_note", controlNull];
private _waiting = _display getVariable ["axr_sureText", 0];
if ((missionNamespace getVariable [_name, ""]) isEqualTo _text) exitWith {
    // back to the value in force: nothing waits any more
    if (_waiting isEqualType "") then {_display setVariable ["axr_sureText", nil]; _note ctrlSetText ""};
};
private _confirmed = _how == "enter" && {_waiting isEqualTo _text};
private _rows = 0;
if (!_confirmed && {_name in ["axr_blacklistGroup", "axr_blacklistAuto"]}) then {
    _rows = [_text, _name == "axr_blacklistAuto"] call axr_fnc_setBroad;
};
if (_rows > 10000) exitWith {
    if (_how == "close") exitWith {};   // never applied without the second Enter
    _display setVariable ["axr_sureText", _text];
    _note ctrlSetText format [localize "STR_axr_set_broad", _rows toFixed 0];
};
_display setVariable ["axr_sureText", nil];
if ([_name, _text] call axr_fnc_setWrite) then {
    _note ctrlSetText "";
    // the game may block now: the changes so far go to CBA first
    if (_confirmed) then {call axr_fnc_setFlush};
};
