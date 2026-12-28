/*
 * axr_fnc_setText - a text box of the settings window was confirmed: Enter, focus lost or window closed.
 * A broad blacklist pattern (a lone *, the prefix of a whole mod) gives every matching grouped class a row of its
 * own; with a large mod ACE then lists hundreds of thousands of rows and the game freezes. While the left list is
 * grouped, a pattern that does this to more than 10,000 classes of a tab is not applied: the window says so, and a
 * second Enter in the same box applies it. (With the grouping off nothing is filled again; switching it on asks then,
 * axr_fnc_setToggle.)
 * Arguments: 0: settings display <DISPLAY>  1: setting <STRING>  2: text <STRING>  3: "enter", "focus" or "close"
 */
params ["_display", "_name", "_text", ["_how", "focus"]];
private _note = _display getVariable ["axr_note", controlNull];
private _waiting = _display getVariable ["axr_sureText", []];   // [setting, text] waiting for its second Enter
if ((missionNamespace getVariable [_name, ""]) isEqualTo _text) exitWith {
    // back to the value in force: nothing of this box waits any more
    if ((_waiting param [0, ""]) == _name) then {_display setVariable ["axr_sureText", nil]; _note ctrlSetText ""};
};
private _confirmed = _how == "enter" && {_waiting isEqualTo [_name, _text]};
private _rows = 0;
if (!_confirmed && {axr_enableArsenal} && {_name in ["axr_blacklistGroup", "axr_blacklistAuto"]}) then {
    _rows = [_text, _name == "axr_blacklistAuto"] call axr_fnc_setBroad;
};
if (_rows > 10000) exitWith {
    if (_how == "close") exitWith {};   // never applied without the second Enter
    _display setVariable ["axr_sureText", [_name, _text]];
    _display setVariable ["axr_sure", ""];
    _note ctrlSetText format [localize "STR_axr_set_broad", _rows toFixed 0];
};
if ((_waiting param [0, ""]) == _name) then {_display setVariable ["axr_sureText", nil]};
// the game may block now: the other changes go to CBA first (this one when the window closes)
if (_confirmed) then {[_name] call axr_fnc_setFlush};
if ([_name, _text] call axr_fnc_setWrite) then {
    private _say = "";
    if (_name == "axr_whitelistGroup") then {
        // which entries made no group; the first two, the box is small
        call axr_fnc_autoApply;
        _say = ((axr_groupNotes select [0, 2]) apply {
            _x params ["_entry", "_n"];
            format [localize (["STR_axr_set_white_few", "STR_axr_set_white_many"] select (_n > axr_groupMax)), _entry, _n, axr_groupMax]
        }) joinString " ";
    };
    _note ctrlSetText _say;
    _display setVariable ["axr_sure", ""];
};
