/*
 * axr_fnc_hasOptions - whether a row has options (squares, model name): not when the item has no options, or (right side) no second variant fits here, so there is no panel to open.
 * Arguments: 0: right side <BOOL>  1: root <STRING>  2: class <STRING>  3: state of the window <HASHMAP> (default: the Arsenal's)
 * Return: <BOOL>
 */
params ["_isRight", "_root", "_cls", ["_ars", axr_ars]];
if (_cls == "" || {_root == ""}) exitWith {false};
if (_root == "axr_veh") exitWith {([_cls] call axr_veh_fnc_versions) isNotEqualTo createHashMap};   // a row of the Vehicle Arsenal
private _m = [_root, _cls, false] call axr_fnc_modelOf;
if (isNil "_m") exitWith {false};
private _rec = _m select 0;
if ((_rec get "options") isEqualTo []) exitWith {false};
!_isRight || {count ((((_ars get "right") getOrDefault ["attAllowed", createHashMap]) getOrDefault [_rec get "key", [0, []]]) select 1) >= 2}
