/*
 * axr_veh_fnc_number - an amount for the list of items (15), with spaces in front so that the numbers stand below each other on the right: a cell
 * of that list only knows left. Room for four digits (axr_fnc_tableFit, "digits").
 * Arguments: 0: amount <NUMBER>
 * Return: text <STRING>
 */
params ["_n"];
private _text = str _n;
if (isNil "axr_veh_s") exitWith {_text};
private _font = ["RobotoCondensed", ctrlFontHeight ((axr_veh_s get "display") displayCtrl 15)];
private _space = ("0 0" getTextWidth _font) - ("00" getTextWidth _font);
if (_space <= 0) exitWith {_text};
for "_i" from 1 to ((round ((("0000" getTextWidth _font) - (_text getTextWidth _font)) / _space)) min 20) do {_text = " " + _text};
_text
