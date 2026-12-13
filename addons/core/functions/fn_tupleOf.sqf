/*
 * axr_fnc_tupleOf - the option values of a class.
 * A class of the index is answered from the index (no config access); any other class from its config.
 * Arguments: 0: record <HASHMAP>  1: class <STRING>
 * Return: [values <ARRAY of STRING>, ids <ARRAY of NUMBER>] (id -1: a value no indexed class has)
 */
params ["_rec", "_cls"];
if (_rec get "auto") exitWith {
    private _value = (_rec get "valueOf") getOrDefault [toLowerANSI _cls, ""];
    [[_value], [((_rec get "intern") select 0) getOrDefault [_value, -1]]]
};
private _root = _rec get "root";
private _seq = (axr_classSeq getOrDefault [_root, axr_emptyMap]) get (toLowerANSI _cls);
private _key = "?";
if (!isNil "_seq" && {(axr_seqRec select _seq) isEqualRef _rec}) then {_key = axr_seqKey param [_seq, "?"]};
if (_key != "?") exitWith {
    private _ids = (_key splitString ",") apply {parseNumber _x};
    private _strings = _rec get "strings";
    private _values = [];
    {_values pushBack ((_strings select _forEachIndex) select _x)} forEach _ids;
    [_values, _ids]
};
private _info = configFile >> "XtdGearInfos" >> _root >> _cls;
if (!isClass _info) then {_info = configFile >> _root >> _cls >> "XtdGearInfo"};
private _values = (_rec get "options") apply {getText (_info >> _x)};
private _intern = _rec get "intern";
private _ids = [];
{_ids pushBack ((_intern select _forEachIndex) getOrDefault [_x, -1])} forEach _values;
[_values, _ids]
