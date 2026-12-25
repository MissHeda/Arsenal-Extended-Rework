/*
 * axr_fnc_catRow - the row of a class in ACE's list, else the row its model is grouped into.
 * Arguments: 0: side <STRING> "left" / "right"  1: class <STRING> ("" = ACE's "Empty")
 * Return: [row <NUMBER> (-1: none), row of the class itself <BOOL>]
 */
params [["_side", "left", [""]], ["_class", "", [""]]];
private _ars = axr_ars;
private _display = _ars getOrDefault ["display", displayNull];
if (isNull _display) exitWith {[-1, false]};
private _isRight = _side == "right";
private _left = missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1];
private _table = _isRight && {_left in [2010, 2012, 2014]};
private _list = _display displayCtrl (if (_table) then {15} else {[13, 14] select _isRight});
private _count = if (_table) then {(lnbSize _list) select 0} else {lbSize _list};
private _row = -1;
if (_class == "") exitWith {
    if (!_table) then {
        for "_i" from 0 to _count - 1 do {if ((_list lbValue _i) == -1) exitWith {_row = _i}};
    };
    [_row, _row >= 0]
};
private _classes = [];
if (_table) then {
    for "_i" from 0 to _count - 1 do {_classes pushBack (_list lnbData [_i, 0])};
} else {
    for "_i" from 0 to _count - 1 do {_classes pushBack (_list lbData _i)};
};
_row = _classes find _class;
if (_row < 0) then {_row = _classes findIf {_x == _class}};
if (_row >= 0) exitWith {[_row, true]};

// grouped lists only: a row stands for its model there
private _root = "";
if (_isRight) then {
    private _st = _ars getOrDefault ["right", axr_emptyMap];
    if ((_st getOrDefault ["mode", ""]) != "") then {_root = _st getOrDefault ["root", ""]};
} else {
    private _tab = _ars get ("tab" + str _left);
    if (axr_enableArsenal && {!isNil "_tab"}) then {_root = _tab select 0};
};
if (_root == "") exitWith {[-1, false]};
private _m = [_root, _class] call axr_fnc_modelOf;
if (isNil "_m" || {((_m select 0) get "options") isEqualTo []}) exitWith {[-1, false]};
private _key = (_m select 0) get "key";
{
    private _r = [_root, _x, false] call axr_fnc_modelOf;
    if (!isNil "_r" && {((_r select 0) get "key") isEqualTo _key}) then {
        if (_row < 0) then {_row = _forEachIndex};
        // contents: best a row without an amount, it may change its class
        if (!_table || {parseNumber (_list lnbText [_forEachIndex, 2]) == 0}) then {
            _row = _forEachIndex;
            break;
        };
    };
} forEach _classes;
[_row, false]
