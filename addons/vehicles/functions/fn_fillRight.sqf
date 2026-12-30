/*
 * axr_veh_fnc_fillRight - right side: 0 paint, 1 parts, 2 pylons, 3 crew, 4 what lies in the vehicle, 5-8 weapons, magazines, items, backpacks.
 * "rightRows" says for every row of the list what a click does (axr_veh_fnc_selRight).
 * Arguments: 0: tab <NUMBER> (default: the open one)
 */
params [["_tab", -1]];
if (isNil "axr_veh_s") exitWith {};
private _s = axr_veh_s;
private _display = _s get "display";
private _v = _s get "preview";
private _record = _s get "record";
private _info = [typeOf _v] call axr_veh_fnc_info;
private _seats = [_v] call axr_veh_fnc_seats;
// what this vehicle has
private _has = [_info get "paints" isNotEqualTo [], _info get "parts" isNotEqualTo [], _info get "pylons" > 0, _seats isNotEqualTo []];
private _room = (_info get "values") select 4;
private _cargo = _room > 0 || {(_record get "cargo") findIf {(_x select 0) isNotEqualTo []} >= 0};
{_has pushBack _cargo} forEach [4, 5, 6, 7, 8];
if (_tab < 0) then {_tab = _s get "tabR"};
if !(_has select _tab) then {_tab = (_has find true) max 0};
private _other = _tab != (_s get "tabR");
_s set ["tabR", _tab];
{
    private _back = _display displayCtrl (2300 + _forEachIndex);
    _back ctrlSetFade ([1, 0] select (_forEachIndex == _tab));
    _back ctrlCommit 0.1;
    private _button = _display displayCtrl (2200 + _forEachIndex);
    _button ctrlEnable _x;
    _button ctrlSetFade ([0.6, 0] select _x);
    _button ctrlCommit 0;
} forEach _has;
if (_other) then {(_display displayCtrl 19) ctrlSetText ""};
["fill", "right"] call axr_veh_fnc_sorts;
(["get", "right"] call axr_veh_fnc_sorts) params ["_sort", "_dir"];
private _search = toLower trim ctrlText (_display displayCtrl 19);
private _list = _display displayCtrl 14;
private _amounts = _display displayCtrl 15;
private _isCargo = _tab >= 4;
private _shown = !(_s get "hidden");
_list ctrlShow (_shown && !_isCargo);
_amounts ctrlShow (_shown && _isCargo);
(_display displayCtrl 7) ctrlShow (_shown && _cargo);

private _was = _s get "filling";
_s set ["filling", true];
if (_isCargo) exitWith {
    private _have = _record get "cargo";
    private _amountOf = createHashMap;
    for "_kind" from 0 to 3 do {
        (_have select _kind) params ["_classes", "_numbers"];
        {_amountOf set [toLowerANSI _x, (_amountOf getOrDefault [toLowerANSI _x, 0]) + (_numbers select _forEachIndex)]} forEach _classes;
    };
    private _rows = [];
    if (_tab == 4) then {
        for "_kind" from 0 to 3 do {
            {
                private _cfg = [_x] call axr_veh_fnc_cargo;
                if (!isNull _cfg) then {_rows pushBack [_kind, [configName _cfg, getText (_cfg >> "displayName"), getText (_cfg >> "picture"), [_cfg] call axr_cl_fnc_configMod, [_x] call axr_fnc_itemMass]]};
            } forEach ((_have select _kind) select 0);
        };
    } else {
        // some of ACE's items are magazines for the game (painkillers, notepad): they lie with those
        _rows = ([_tab - 5] call axr_veh_fnc_cargoList) apply {[[_tab - 5, 1] select (_tab == 7 && {isClass (configFile >> "CfgMagazines" >> (_x select 0))}), _x]};
    };
    if (_search != "") then {_rows = _rows select {private _item = _x select 1; _search in toLower (_item select 1) || {_search in toLower (_item select 0)} || {_search in toLower (_item select 3 select 1)}}};
    _rows = _rows apply {
        _x params ["_kind", "_item"];
        private _name = [_item select 1] call axr_fnc_sortName;
        private _value = switch (_sort) do {
            case "name": {_name};
            case "mod": {["", toLower (_item select 3 select 1)] select ((_item select 3 select 0) != "#vanilla")};
            case "mass": {_dir * (_item select 4)};
            case "amount": {_dir * (_amountOf getOrDefault [toLowerANSI (_item select 0), 0])};
        };
        [_value, _name, _item select 0, _kind, _item]
    };
    _rows sort (_sort in ["mass", "amount"] || {_dir > 0});
    private _row = lnbCurSelRow _amounts;
    lnbClear _amounts;
    {
        _x params ["", "", "_class", "_kind", "_item"];
        private _n = _amountOf getOrDefault [toLowerANSI _class, 0];
        private _i = _amounts lnbAddRow ["", _item select 1, str _n];
        _amounts lnbSetPicture [[_i, 0], _item select 2];
        _amounts lnbSetData [[_i, 0], _class];
        _amounts lnbSetValue [[_i, 0], _kind];
        _amounts lnbSetTooltip [[_i, 0], format ["%1\n%2\n%3", _item select 1, _class, _item select 3 select 1]];
        if (_n == 0) then {{_amounts lnbSetColor [[_i, _x], [1, 1, 1, 0.5]]} forEach [1, 2]};
    } forEach _rows;
    if (_row >= 0 && {_rows isNotEqualTo []} && {!_other}) then {_amounts lnbSetCurSelRow (_row min (count _rows - 1))};
    _s set ["filling", _was];
    [0] call axr_veh_fnc_amount;
};

private _on = "\a3\Ui_f\data\GUI\RscCommon\RscCheckBox\CheckBox_checked_ca.paa";
private _off = "\a3\Ui_f\data\GUI\RscCommon\RscCheckBox\CheckBox_unchecked_ca.paa";
private _rows = [];   // [text, picture, click, tooltip, grey]
switch (_tab) do {
    case 0: {
        private _is = _record get "paint";
        _rows = (_info get "paints") apply {[_x select 1, [_off, _on] select (_x select 0 == _is), ["paint", _x select 0], _x select 0, false]};
    };
    case 1: {
        private _parts = _record get "parts";
        _rows = (_info get "parts") apply {
            _x params ["_class", "_name"];
            private _i = _parts findIf {(_x select 0) == _class};
            [_name, [_off, _on] select (_i >= 0 && {(_parts select _i select 1) > 0.5}), ["part", _class], _class, false]
        };
    };
    case 2: {
        private _open = _s get "open";
        private _cfg = configOf _v >> "Components" >> "TransportPylonsComponent";
        private _gunner = [0] in allTurrets _v;
        private _fnc_magazine = {
            if (_this == "") exitWith {localize "STR_axr_veh_empty"};
            getText (configFile >> "CfgMagazines" >> _this >> "displayName")
        };
        _rows pushBack [localize "STR_axr_veh_mirror", [_off, _on] select (_s get "mirror"), ["mirror"], localize "STR_axr_veh_mirror_tip", false];
        private _presets = configProperties [_cfg >> "Presets", "isClass _x", true];
        if (_presets isNotEqualTo []) then {
            _rows pushBack [localize "STR_axr_veh_presets", "", ["open", 100], "", false];
            if (_open == 100) then {
                {_rows pushBack ["      " + getText (_x >> "displayName"), "", ["preset", getArray (_x >> "attachment")], "", false]} forEach _presets;
            };
        };
        {
            _x params ["_magazine", "_turret", "_rounds"];
            private _pylon = _forEachIndex;
            _rows pushBack [format ["%1:  %2", _pylon + 1, _magazine call _fnc_magazine], getText (configFile >> "CfgMagazines" >> _magazine >> "picture"), ["open", _pylon], format [localize "STR_axr_veh_rounds", _rounds], _magazine == ""];
            if (_open == _pylon) then {
                if (_gunner && {_magazine != ""}) then {
                    private _pilot = _turret isEqualTo [];
                    _rows pushBack ["      " + format [localize "STR_axr_veh_fires", localize (["STR_GUNNER", "STR_PILOT"] select _pilot)], "", ["pylon", _pylon, _magazine, [[], [0]] select _pilot], localize "STR_axr_veh_fires_tip", false];
                };
                {
                    if (_search == "" || {_search in toLower (_x call _fnc_magazine)}) then {
                        _rows pushBack ["      " + (_x call _fnc_magazine), [_off, _on] select (_x == _magazine), ["pylon", _pylon, _x, _turret], getText (configFile >> "CfgMagazines" >> _x >> "descriptionShort"), false];
                    };
                } forEach ([""] + (_v getCompatiblePylonMagazines (_pylon + 1)));
            };
        } forEach (_record get "pylons");
    };
    case 3: {
        private _crew = (_record get "crew") apply {_x select [1, 3]};
        _rows pushBack [localize "STR_axr_veh_crew_all", "", ["crewAll", true], localize "STR_axr_veh_crew_all_tip", false];
        _rows pushBack [localize "STR_axr_veh_crew_none", "", ["crewAll", false], "", false];
        {
            _x params ["_role", "_index", "_path", "_name"];
            _rows pushBack [_name, [_off, _on] select ([_role, _index, _path] in _crew), ["seat", ["", _role, _index, _path]], "", false];
        } forEach _seats;
    };
};
if (_tab != 2 && {_search != ""}) then {_rows = _rows select {_search in toLower (_x select 0)}};
if (_tab < 2) then {
    if (_sort == "name") then {
        private _sorted = [];
        {_sorted pushBack [[_x select 0] call axr_fnc_sortName, _forEachIndex]} forEach _rows;
        _sorted sort (_dir > 0);
        _rows = _sorted apply {_rows select (_x select 1)};
    } else {
        if (_dir < 0) then {reverse _rows};
    };
};
private _scroll = (ctrlScrollValues _list) select 0;
lbClear _list;
{
    _x params ["_text", "_picture", "", "_tip", "_grey"];
    private _i = _list lbAdd _text;
    if (_picture != "") then {_list lbSetPicture [_i, _picture]};
    _list lbSetTooltip [_i, _tip];
    if (_grey) then {_list lbSetColor [_i, [1, 1, 1, 0.5]]};
} forEach _rows;
_list lbSetCurSel -1;
if (!_other && {_scroll > 0}) then {_list ctrlSetScrollValues [_scroll, -1]};
_s set ["rightRows", _rows apply {_x select 2}];
_s set ["filling", _was];
if (_cargo) then {[0] call axr_veh_fnc_amount};
