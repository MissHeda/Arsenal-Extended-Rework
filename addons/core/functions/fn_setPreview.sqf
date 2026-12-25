/*
 * axr_fnc_setPreview - the box "Preview" of the settings window: what the setting under the mouse does, with two pictures
 * from the game, off on the left and on on the right (Mia 2026-12-25). It takes the place of tooltips.
 * Pictures: \axr_core\ui\preview\<setting>_0.paa and _1.paa; a setting without them (nothing to see) shows its text alone.
 * Arguments: 0: settings display <DISPLAY>  1: setting <STRING>, "" = none (left out: the same again)
 */
params [["_display", displayNull, [displayNull]], "_name"];
if (isNull _display) exitWith {};
if (isNil "_name") then {_name = _display getVariable ["axr_preview", ""]} else {_display setVariable ["axr_preview", _name]};
(_display getVariable ["axr_previewCtrls", []]) params [["_title", controlNull], ["_pictures", []], ["_words", []], ["_text", controlNull], ["_places", [[0, 0, 0, 0], [0, 0, 0, 0]]]];
if (isNull _title) exitWith {};
private _files = [0, 1] apply {format ["\axr_core\ui\preview\%1_%2.paa", _name, _x]};
private _seen = _name != "" && {fileExists (_files select 0)} && {fileExists (_files select 1)};
{
    _x ctrlShow _seen;
    if (_seen) then {_x ctrlSetText (_files select _forEachIndex)};
} forEach _pictures;
{_x ctrlShow _seen} forEach _words;
if (_seen) then {
    private _labels = [localize "STR_axr_preview_off", localize "STR_axr_preview_on"];
    if (_name == "axr_imageScale") then {_labels = ["90 %", "150 %"]};
    {_x ctrlSetText (_labels select _forEachIndex)} forEach _words;
};
_title ctrlSetText (if (_name == "") then {localize "STR_axr_preview"} else {localize ("STR_axr_set_" + _name)});
private _say = localize "STR_axr_preview_none";
if (_name != "") then {
    _say = localize ("STR_axr_set_" + _name + "_tip");
    // locked by the server or mission, or without effect here
    private _why = (_display getVariable ["axr_whys", createHashMap]) getOrDefault [_name, ""];
    if (_why != "") then {_say = _say + endl + endl + localize _why};
};
_text ctrlSetText _say;
_text ctrlSetPosition (_places select parseNumber _seen);   // below the pictures, or in their place
_text ctrlCommit 0;
