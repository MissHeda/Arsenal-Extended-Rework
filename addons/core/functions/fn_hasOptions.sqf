/*
 * axr_fnc_hasOptions - whether a row gets the "has options" mark: not when the setting is off, the item has no
 * options, or (right side) no second variant fits here, so there is no panel to open.
 * Arguments: 0: right side <BOOL>  1: root <STRING>  2: class <STRING>
 * Return: <BOOL>
 */
params ["_isRight", "_root", "_cls"];
if (axr_rowMark == "off" || {_cls == ""} || {_root == ""}) exitWith {false};
private _m = [_root, _cls, false] call axr_fnc_modelOf;
if (isNil "_m") exitWith {false};
private _rec = _m select 0;
if ((_rec get "options") isEqualTo []) exitWith {false};
!_isRight || {count ((((axr_ars get "right") getOrDefault ["attAllowed", createHashMap]) getOrDefault [_rec get "key", [0, []]]) select 1) >= 2}
