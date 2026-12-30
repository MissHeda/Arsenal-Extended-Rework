/*
 * axr_veh_fnc_cargoFill - the list of items (15) with their amounts. Items of one family share a row, as in a container of the Arsenal (axr_fnc_rightFilled);
 * a row with an amount stays. The inventory (tab 4) shows every item by itself.
 * Arguments: 0: tab  1: text of the search bar  2: sorting <STRING>  3: 1 ascending, -1 descending  4: another tab than before <BOOL>
 */
params ["_tab", "_search", "_sort", "_dir", "_other"];
private _s = axr_veh_s;
private _amounts = (_s get "display") displayCtrl 15;
private _have = (_s get "record") get "cargo";
private _amountOf = createHashMap;
for "_kind" from 0 to 3 do {
    (_have select _kind) params ["_classes", "_numbers"];
    {_amountOf set [toLowerANSI _x, (_amountOf getOrDefault [toLowerANSI _x, 0]) + (_numbers select _forEachIndex)]} forEach _classes;
};
private _rows = [];   // [class, name, picture, mod, mass, kind]
if (_tab == 4) then {
    for "_kind" from 0 to 3 do {
        {
            private _cfg = [_x] call axr_veh_fnc_cargo;
            if (!isNull _cfg) then {_rows pushBack [configName _cfg, getText (_cfg >> "displayName"), getText (_cfg >> "picture"), [_cfg] call axr_cl_fnc_configMod, [_x] call axr_fnc_itemMass, _kind]};
        } forEach ((_have select _kind) select 0);
    };
} else {
    _rows = +([_tab] call axr_veh_fnc_cargoList);
};
// the row that was marked, or the variant just chosen (axr_veh_fnc_variant)
private _was = if (_other || {lnbCurSelRow _amounts < 0}) then {""} else {_amounts lnbData [lnbCurSelRow _amounts, 0]};
if ("pickClass" in _s) then {_was = _s deleteAt "pickClass"};

// families, over all rows; the search below decides which of their items is shown
private _table = _s get "table";
private _st = _table get "right";
private _root = switch (true) do {
    case (_tab == 11): {"CfgVehicles"};
    case (_tab == 12): {"CfgGlasses"};
    case (_tab in [24, 25, 26, 27]): {"CfgMagazines"};
    default {"CfgWeapons"};
};
private _families = createHashMap;   // model -> [[class, order], ...]
private _familyOf = createHashMap;
if (_tab > 4 && {axr_active} && {axr_enableContainerGroups}) then {
    {
        private _class = _x select 0;
        private _m = [_root, _class, false] call axr_fnc_modelOf;
        if (!isNil "_m" && {((_m select 0) get "options") isNotEqualTo []}) then {
            private _key = (_m select 0) get "key";
            (_families getOrDefault [_key, [], true]) pushBack [_class, _m select 1];
            _familyOf set [_class, [_key, _m select 1]];
        };
    } forEach _rows;
};
private _allowed = createHashMap;
{
    private _classes = _y apply {_x select 0};
    _allowed set [_x, [createHashMapFromArray (_classes apply {[_x, true]}), _classes]];
} forEach _families;
_st set ["mode", ["", "cargo"] select (count _families > 0)];
_st set ["root", _root];
_st set ["gen", (_st get "gen") + 1];
_st set ["attAllowed", _allowed];
axr_ars deleteAt "firstA2";   // the weak-match cache of the old list (axr_fnc_find)

if (_search != "") then {_rows = _rows select {_search in toLower (_x select 1) || {_search in toLower (_x select 0)} || {_search in toLower (_x select 3 select 1)}}};
// one row for a family: the first of those the search leaves; besides it what has an amount and what was marked
private _best = createHashMap;
private _shown = createHashMap;
{
    private _class = _x select 0;
    (_familyOf getOrDefault [_class, []]) params ["_key", "_order"];
    if (isNil "_key") then {continue};
    if ((_amountOf getOrDefault [toLowerANSI _class, 0]) > 0 || {_class == _was}) then {_shown set [_class, true]; _best set [_key, [-1, _class]]};
    if (_order < ((_best getOrDefault [_key, [1e10]]) select 0)) then {_best set [_key, [_order, _class]]};
} forEach _rows;
{_shown set [_y select 1, true]} forEach _best;
_rows = _rows select {!((_x select 0) in _familyOf) || {(_x select 0) in _shown}};

_rows = _rows apply {
    private _name = [_x select 1] call axr_fnc_sortName;
    private _value = switch (_sort) do {
        case "name": {_name};
        case "mod": {["", toLower (_x select 3 select 1)] select ((_x select 3 select 0) != "#vanilla")};
        case "mass": {_dir * (_x select 4)};
        case "amount": {_dir * (_amountOf getOrDefault [toLowerANSI (_x select 0), 0])};
    };
    [_value, _name, _x]
};
_rows sort (_sort in ["mass", "amount"] || {_dir > 0});
// logos and squares are set anew, also when the first and the last row stay the same (axr_fnc_rowEnds, axr_fnc_rowIcons)
_table set ["rowGen", (_table getOrDefault ["rowGen", 0]) + 1];
// weapons have pictures twice as wide as high: the names start behind them. In the inventory only theirs, by spaces
_table set ["picWide", [1, 2] select (_tab in [5, 6, 7])];
private _indent = "";
if (_tab == 4) then {
    private _size = ctrlFontHeight _amounts;
    private _space = ("a a" getTextWidth ["RobotoCondensed", _size]) - ("aa" getTextWidth ["RobotoCondensed", _size]);
    private _need = (([15] call axr_fnc_listMetrics) select 2) * pixelW / pixelH;
    if (_space > 0) then {for "_i" from 1 to ((ceil (_need / _space)) min 40) do {_indent = _indent + " "}};
};
lnbClear _amounts;
private _row = -1;
{
    (_x select 2) params ["_class", "_name", "_picture", "_mod", "", "_kind"];
    private _n = _amountOf getOrDefault [toLowerANSI _class, 0];
    private _i = _amounts lnbAddRow ["", (["", _indent] select (_tab == 4 && {_kind == 0})) + _name, [_n] call axr_veh_fnc_number];
    _amounts lnbSetPicture [[_i, 0], _picture];
    _amounts lnbSetData [[_i, 0], _class];
    _amounts lnbSetValue [[_i, 0], _kind];
    _amounts lnbSetTooltip [[_i, 0], format ["%1\n%2\n%3", _name, _class, _mod select 1]];
    if (_n == 0) then {{_amounts lnbSetColor [[_i, _x], [1, 1, 1, 0.5]]} forEach [1, 2]};
    if (_class == _was) then {_row = _i};
} forEach _rows;
_amounts lnbSetCurSelRow _row;
