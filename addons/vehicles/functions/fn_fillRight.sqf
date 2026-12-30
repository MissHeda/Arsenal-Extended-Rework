/*
 * axr_veh_fnc_fillRight - right side: 0 variant and paint, 1 parts, 2 pylons, 3 crew, 4 what lies in the vehicle, 5-24 items (axr_veh_fnc_cargoList).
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
// classes with the same model, a row of the left list
private _index = call axr_veh_fnc_index;
private _class = typeOf _v;
private _start = (_s get "start") getOrDefault ["class", ""];
private _variants = ((_index get "rows") getOrDefault [((_index get "row") getOrDefault [toLowerANSI _class, ["", 0]]) select 0, []]) select {_x == _start || {_x == _class} || {[_x, _s get "filter"] call axr_veh_fnc_allowed}};
// what this vehicle has
private _has = [_info get "paints" isNotEqualTo [] || {count _variants > 1}, _info get "parts" isNotEqualTo [], _info get "pylons" > 0, _seats isNotEqualTo []];
private _room = (_info get "values") select 4;
private _cargo = _room > 0 || {(_record get "cargo") findIf {(_x select 0) isNotEqualTo []} >= 0};
for "_i" from 4 to 24 do {_has pushBack _cargo};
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
{(_display displayCtrl _x) ctrlShow (_shown && _isCargo)} forEach [101, 102];
// how full it is, only where something can be put in; else the list takes the place
(_display displayCtrl 7) ctrlShow (_shown && _isCargo);
private _gh = pixelH * pixelGridNoUIScale * 0.25;
{
    _x params ["_idc", "_less"];
    private _ctrl = _display displayCtrl _idc;
    _ctrl ctrlSetPositionH (safeZoneH - (_less + ([0, 6.5] select _isCargo)) * _gh);
    _ctrl ctrlCommit 0;
} forEach [[5, 30], [6, 30], [14, 30.5], [15, 30.5]];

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
        _rows = ([_tab] call axr_veh_fnc_cargoList) apply {[_x select 5, _x]};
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
    // the logos are set anew, also when the first and the last row stay the same (axr_fnc_rowEnds)
    if ("table" in _s) then {private _table = _s get "table"; _table set ["rowGen", (_table getOrDefault ["rowGen", 0]) + 1]};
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
private _rows = [];   // [text, picture, click ([] = a heading), tooltip, grey, text on the right]
private _mark = -1;   // row that stays marked
private _fnc_head = {_rows pushBack [_this, "", [], "", true, ""]};
private _fnc_sorted = {
    if (_sort == "name") exitWith {
        private _sorted = [];
        {_sorted pushBack [[_x select 0] call axr_fnc_sortName, _forEachIndex]} forEach _this;
        _sorted sort (_dir > 0);
        _sorted apply {_this select (_x select 1)}
    };
    if (_dir < 0) then {reverse _this};
    _this
};
private _fnc_found = {_search == "" || {_search in toLower _this}};
switch (_tab) do {
    case 0: {
        if (count _variants > 1) then {
            private _names = _variants apply {([_x] call axr_veh_fnc_info) get "name"};
            private _list = _variants apply {
                private _one = [_x] call axr_veh_fnc_info;
                private _name = _one get "name";
                // the same name twice: the faction tells them apart
                if ({_x == _name} count _names > 1) then {_name = _one get "faction"};
                [_name, [_off, _on] select (_x == _class), ["class", _x], format ["%1\n%2\n%3", _one get "name", _one get "faction", _x], false, ""]
            };
            _list = (_list select {(_x select 0) call _fnc_found}) call _fnc_sorted;
            if (_list isNotEqualTo []) then {
                (localize "STR_axr_veh_variant") call _fnc_head;
                _rows append _list;
            };
        };
        private _is = _record get "paint";
        private _list = (_info get "paints") apply {[_x select 1, [_off, _on] select (_x select 0 == _is), ["paint", _x select 0], _x select 0, false, ""]};
        _list = (_list select {(_x select 0) call _fnc_found}) call _fnc_sorted;
        if (_list isNotEqualTo []) then {
            if (_rows isNotEqualTo []) then {(localize "STR_axr_veh_paint") call _fnc_head};
            _rows append _list;
        };
    };
    case 1: {
        private _parts = _record get "parts";
        private _list = (_info get "parts") apply {
            _x params ["_part", "_name"];
            private _i = _parts findIf {(_x select 0) == _part};
            [_name, [_off, _on] select (_i >= 0 && {(_parts select _i select 1) > 0.5}), ["part", _part], _part, false, ""]
        };
        _rows = (_list select {(_x select 0) call _fnc_found}) call _fnc_sorted;
    };
    // above the pylons, one of them marked; below what can hang on that one
    case 2: {
        private _pylons = _record get "pylons";
        private _cfg = configOf _v >> "Components" >> "TransportPylonsComponent";
        private _gunner = [0] in allTurrets _v;
        private _presets = configProperties [_cfg >> "Presets", "isClass _x", true];
        private _open = _s get "open";   // number of the pylon from 0, 100 presets, 101 all
        if (_open < 0 || {_open < 100 && {_open >= count _pylons}} || {_open == 100 && {_presets isEqualTo []}}) then {_open = 0; _s set ["open", 0]};
        private _fnc_magazine = {
            if (_this == "") exitWith {localize "STR_axr_veh_empty"};
            private _name = getText (configFile >> "CfgMagazines" >> _this >> "displayName");
            [_name, _this] select (_name == "")
        };
        private _fnc_count = {
            private _n = getNumber (configFile >> "CfgMagazines" >> _this >> "count");
            ["", format ["%1x", _n]] select (_this != "" && {_n > 1})
        };
        _rows pushBack [localize "STR_axr_veh_mirror", [_off, _on] select (_s get "mirror"), ["mirror"], localize "STR_axr_veh_mirror_tip", false, ""];
        (localize "STR_axr_veh_pylon_pick") call _fnc_head;
        if (_presets isNotEqualTo []) then {
            if (_open == 100) then {_mark = count _rows};
            _rows pushBack [localize "STR_axr_veh_presets", "", ["open", 100], "", false, ""];
        };
        if (count _pylons > 1) then {
            if (_open == 101) then {_mark = count _rows};
            _rows pushBack [localize "STR_axr_veh_pylon_all", "", ["open", 101], "", false, ""];
        };
        {
            _x params ["_magazine", "_turret", "_rounds"];
            if (_open == _forEachIndex) then {_mark = count _rows};
            private _who = ["", localize (["STR_GUNNER", "STR_PILOT"] select (_turret isEqualTo []))] select (_gunner && {_magazine != ""});
            _rows pushBack [format ["%1:  %2", _forEachIndex + 1, _magazine call _fnc_magazine], "", ["open", _forEachIndex], format [localize "STR_axr_veh_rounds", _rounds], false, _who];
        } forEach _pylons;
        switch (true) do {
            case (_open == 100): {
                (localize "STR_axr_veh_presets") call _fnc_head;
                private _now = _pylons apply {toLowerANSI (_x select 0)};
                {
                    private _set = getArray (_x >> "attachment");
                    private _full = [];
                    {_full pushBack toLowerANSI (_set param [_forEachIndex, ""])} forEach _pylons;
                    _rows pushBack [getText (_x >> "displayName"), [_off, _on] select (_full isEqualTo _now), ["preset", _set], "", false, ""];
                } forEach (_presets select {(getText (_x >> "displayName")) call _fnc_found});
            };
            case (_open == 101): {
                (localize "STR_axr_veh_pylon_every") call _fnc_head;
                private _fits = [];
                {_fits pushBack (_v getCompatiblePylonMagazines (_forEachIndex + 1))} forEach _pylons;
                private _every = [""];
                {{_every pushBackUnique _x} forEach _x} forEach _fits;
                {
                    private _magazine = _x;
                    // on all that can take it
                    private _all = true;
                    {if ((_magazine == "" || {_magazine in (_fits select _forEachIndex)}) && {(_x select 0) != _magazine}) then {_all = false}} forEach _pylons;
                    _rows pushBack [_magazine call _fnc_magazine, [_off, _on] select _all, ["pylonAll", _magazine], getText (configFile >> "CfgMagazines" >> _magazine >> "descriptionShort"), false, _magazine call _fnc_count];
                } forEach (_every select {(_x call _fnc_magazine) call _fnc_found});
            };
            case (_pylons isNotEqualTo []): {
                (_pylons select _open) params ["_magazine", "_turret"];
                (format [localize "STR_axr_veh_pylon_one", _open + 1]) call _fnc_head;
                if (_gunner && {_magazine != ""}) then {
                    private _pilot = _turret isEqualTo [];
                    _rows pushBack [format [localize "STR_axr_veh_fires", localize (["STR_GUNNER", "STR_PILOT"] select _pilot)], "\a3\Ui_f\data\IGUI\Cfg\Actions\reammo_ca.paa", ["pylon", _open, _magazine, [[], [0]] select _pilot], localize "STR_axr_veh_fires_tip", false, ""];
                };
                {
                    _rows pushBack [_x call _fnc_magazine, [_off, _on] select (_x == _magazine), ["pylon", _open, _x, _turret], getText (configFile >> "CfgMagazines" >> _x >> "descriptionShort"), false, _x call _fnc_count];
                } forEach (([""] + (_v getCompatiblePylonMagazines (_open + 1))) select {(_x call _fnc_magazine) call _fnc_found});
            };
        };
    };
    case 3: {
        private _crew = (_record get "crew") apply {_x select [1, 3]};
        _rows pushBack [localize "STR_axr_veh_crew_all", "", ["crewAll", true], localize "STR_axr_veh_crew_all_tip", false, ""];
        _rows pushBack [localize "STR_axr_veh_crew_none", "", ["crewAll", false], "", false, ""];
        {
            _x params ["_role", "_index", "_path", "_name"];
            _rows pushBack [_name, [_off, _on] select ([_role, _index, _path] in _crew), ["seat", ["", _role, _index, _path]], "", false, ""];
        } forEach _seats;
        _rows = _rows select {(_x select 0) call _fnc_found};
    };
};
private _scroll = (ctrlScrollValues _list) select 0;
lbClear _list;
{
    _x params ["_text", "_picture", "", "_tip", "_grey", "_right"];
    private _i = _list lbAdd _text;
    if (_picture != "") then {_list lbSetPicture [_i, _picture]};
    if (_right != "") then {
        _list lbSetTextRight [_i, _right];
        _list lbSetColorRight [_i, [0.75, 0.75, 0.75, 1]];
    };
    _list lbSetTooltip [_i, _tip];
    if (_grey) then {_list lbSetColor [_i, [0.6, 0.6, 0.6, 1]]};
} forEach _rows;
_list lbSetCurSel _mark;
if (!_other && {_scroll > 0}) then {_list ctrlSetScrollValues [_scroll, -1]};
_s set ["rightRows", _rows apply {_x select 2}];
_s set ["rightMark", _mark];
_s set ["filling", _was];
