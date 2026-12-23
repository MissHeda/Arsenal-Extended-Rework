/*
 * axr_fnc_rowSymbol - the tooltip of the "has options" symbol of a row, "" when the row gets none: the setting is off,
 * the item has no options, or (right side) no second variant fits here, so there is no panel to open.
 * Arguments: 0: right side <BOOL>  1: root <STRING>  2: class <STRING>
 * Return: <STRING>
 */
params ["_isRight", "_root", "_cls"];
if (!axr_rowIcon || {_cls == ""} || {_root == ""}) exitWith {""};
private _m = [_root, _cls, false] call axr_fnc_modelOf;
if (isNil "_m") exitWith {""};
private _rec = _m select 0;
if (_isRight && {count ((((axr_ars get "right") getOrDefault ["attAllowed", createHashMap]) getOrDefault [_rec get "key", [0, []]]) select 1) < 2}) exitWith {""};
[_rec] call axr_fnc_rowTip
