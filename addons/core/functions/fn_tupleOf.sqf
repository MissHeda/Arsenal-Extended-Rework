/*
 * axr_fnc_tupleOf - the option values of a class.
 * Arguments: 0: record <HASHMAP>  1: class <STRING>
 * Return: [values <ARRAY of STRING>, ids <ARRAY of NUMBER>] (id -1: a value no indexed class has)
 */
params ["_rec", "_cls"];
private _values = if (_rec get "auto") then {
    [(_rec get "valueOf") getOrDefault [toLowerANSI _cls, ""]]
} else {
    private _root = _rec get "root";
    private _info = configFile >> "XtdGearInfos" >> _root >> _cls;
    if (!isClass _info) then {_info = configFile >> _root >> _cls >> "XtdGearInfo"};
    (_rec get "options") apply {getText (_info >> _x)}
};
private _intern = _rec get "intern";
private _ids = [];
{_ids pushBack ((_intern select _forEachIndex) getOrDefault [_x, -1])} forEach _values;
[_values, _ids]
