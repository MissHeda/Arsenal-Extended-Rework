/*
 * axr_veh_fnc_fillLeft - list of the vehicles of one kind, the versions of a vehicle in one row and in the panel below the list. The row of the current vehicle is marked without choosing it anew: a refill (sorting,
 * search) never touches the vehicle.
 * Arguments: 0: tab <NUMBER> (default: the open one)
 */
params [["_tab", -1]];
if (isNil "axr_veh_s") exitWith {};
private _s = axr_veh_s;
private _display = _s get "display";
if (_tab < 0) then {_tab = _s get "tabL"};
private _other = _tab != (_s get "tabL");
_s set ["tabL", _tab];
for "_i" from 0 to 5 do {
    private _back = _display displayCtrl (2100 + _i);
    _back ctrlSetFade ([1, 0] select (_i == _tab));
    _back ctrlCommit 0.1;
};
if (_other) then {["fill", "left"] call axr_veh_fnc_sorts};
private _index = call axr_veh_fnc_index;
private _filter = _s get "filter";
private _class = typeOf (_s get "preview");
private _start = (_s get "start") getOrDefault ["class", ""];
private _search = toLowerANSI trim ctrlText (_display displayCtrl 18);
(["get", "left"] call axr_veh_fnc_sorts) params ["_sort", "_dir"];
private _place = ["speed", "armor", "seats", "fuel", "cargo", "pylons", "lift"] find _sort;

private _rows = [];
{
    private _classes = [];
    {_classes append (((_index get "rows") get _x) select {_x == _start || {[_x, _filter] call axr_veh_fnc_allowed}})} forEach ((_index get "family") get _x);
    if (_search != "") then {
        _classes = _classes select {
            private _info = [_x] call axr_veh_fnc_info;
            _search in toLower (_info get "name") || {_search in toLowerANSI _x} || {_search in toLower ((_info get "mod") select 1)}
        };
    };
    if (_classes isNotEqualTo []) then {
        private _i = _classes findIf {_x == _class};
        // the one in the picture, else the plain one: that with the shortest name
        private _shown = "";
        if (_i >= 0) then {_shown = _classes select _i} else {
            private _least = 1e9;
            {
                private _long = count (([_x] call axr_veh_fnc_info) get "name");
                if (_long < _least) then {_least = _long; _shown = _x};
            } forEach _classes;
        };
        private _info = [_shown] call axr_veh_fnc_info;
        // several versions: what their names have in common, the marked row says which one it is
        private _title = "";
        if (_i < 0 && {count _classes > 1}) then {
            private _names = _classes apply {([_x] call axr_veh_fnc_info) get "name"};
            _title = [_names] call axr_fnc_familyName;
            // KamAZ and Zamak are one truck: then of those that start as the shown one
            if (_title == "") then {
                private _first = ((([_shown] call axr_veh_fnc_info) get "name") splitString " ") param [0, ""];
                _title = [_names select {((_x splitString " ") param [0, ""]) == _first}] call axr_fnc_familyName;
            };
        };
        if (_title == "") then {_title = _info get "name"};
        private _name = [_title] call axr_fnc_sortName;
        private _value = switch (_sort) do {
            case "name": {_name};
            case "mod": {["", toLower ((_info get "mod") select 1)] select (((_info get "mod") select 0) != "#vanilla")};
            case "faction": {toLower (_info get "faction")};
            default {_dir * ((_info get "values") select _place)};
        };
        _rows pushBack [_value, _name, _shown, _i >= 0, _info, count _classes, _title];
    };
} forEach ((_index get "families") select _tab);
_rows sort (_place >= 0 || {_dir > 0});

private _seen = false;
private _list = _display displayCtrl 13;
private _logos = !((missionNamespace getVariable ["ace_arsenal_enableModIcons", 1]) in [0, false]);
_s set ["filling", true];
lbClear _list;
{
    _x params ["", "", "_shown", "_current", "_info", "_count", "_title"];
    private _i = _list lbAdd _title;
    _list lbSetData [_i, _shown];
    _list lbSetPicture [_i, _info get "picture"];
    if (_logos) then {_list lbSetPictureRight [_i, (_info get "mod") select 2]};
    private _tip = format ["%1\n%2\n%3 - %4", _info get "name", _shown, _info get "faction", (_info get "mod") select 1];
    if (_count > 1) then {_tip = _tip + "\n" + format [localize "STR_axr_veh_variants", _count]};
    _list lbSetTooltip [_i, _tip];
    if (_current) then {_list lbSetCurSel _i; _seen = true};
} forEach _rows;
_s set ["filling", false];
private _table = _s get "table";
_table set ["rowGen", (_table getOrDefault ["rowGen", 0]) + 1];
private _record = if (_seen) then {[_class] call axr_veh_fnc_versions} else {createHashMap};
if (_record isEqualTo createHashMap) then {["vehL"] call axr_fnc_uiShow} else {
    private _members = _record get "members";
    ["vehL", _record, _class, [2, createHashMapFromArray (_members apply {[_x, true]}), _members], _record get "key"] call axr_fnc_uiShow;
};
[0] call axr_veh_fnc_stats;
