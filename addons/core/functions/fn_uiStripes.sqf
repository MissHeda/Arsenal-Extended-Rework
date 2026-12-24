/*
 * axr_fnc_uiStripes - darkens a value that cannot be picked and lays fine slanted stripes over it, as Tarkov does (Mia
 * 2026-12-24; setting, on by default). One big picture, shown pixel for pixel in a group as large as the value: the
 * group cuts it off, so distance and width of the stripes are the same on every value.
 * Direction: the picture named in class axr_ui_stripes (config.cpp): stripes_ca.paa is /, stripes_back_ca.paa is \.
 * Empty instead of hidden, because ctrlShow true on the panel's group shows every control in it again.
 * Arguments: 0: button of the value <CONTROL>  1: striped (left out: as before) <BOOL>
 */
params [["_button", controlNull, [controlNull]], "_on"];
(_button getVariable ["axr_stripes", []]) params [["_group", controlNull], ["_picture", controlNull]];
if (isNull _group) exitWith {};
if (!isNil "_on") then {_button setVariable ["axr_striped", _on]};
private _show = (_button getVariable ["axr_striped", false]) && {_button getVariable ["axr_open", true]};
(ctrlPosition _button) params ["_x0", "_y0", "_w", "_h"];
_group ctrlSetPosition ([[0, 0, 0, 0], [_x0, _y0, _w, _h]] select _show);
_group ctrlCommit 0;
if (!_show) exitWith {_picture ctrlSetText ""};
// a grid unit is about 5 pixels at 1080 lines; on 4K every pixel of the picture is two by two
private _scale = (round (pixelGridNoUIScale * 0.25 / 5)) max 1;
_picture ctrlSetPosition [0, 0, 512 * _scale * pixelW, 512 * _scale * pixelH];
_picture ctrlCommit 0;
_picture ctrlSetText (missionNamespace getVariable ["axr_stripePicture", getText (configFile >> "axr_ui_stripes" >> "text")]);
