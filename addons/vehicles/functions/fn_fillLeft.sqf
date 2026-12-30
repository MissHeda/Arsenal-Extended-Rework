/*
 * axr_veh_fnc_fillLeft - list of the vehicles of one kind. The row of the current vehicle is marked without choosing it anew: a refill (sorting,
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
private _favorites = _s get "favorites";
(["get", "left"] call axr_veh_fnc_sorts) params ["_sort", "_dir"];
private _place = ["speed", "armor", "seats", "fuel", "cargo", "pylons", "lift"] find _sort;

private _rows = [];
{
    private _classes = ((_index get "rows") get _x) select {_x == _start || {[_x, _filter] call axr_veh_fnc_allowed}};
    if (_s get "favOnly") then {_classes = _classes select {(toLowerANSI _x) in _favorites}};
    if (_search != "") then {
        _classes = _classes select {
            private _info = [_x] call axr_veh_fnc_info;
            _search in toLower (_info get "name") || {_search in toLowerANSI _x} || {_search in toLower ((_info get "mod") select 1)}
        };
    };
    if (_classes isNotEqualTo []) then {
        private _i = _classes findIf {_x == _class};
        private _shown = _classes select (_i max 0);
        private _info = [_shown] call axr_veh_fnc_info;
        private _name = [_info get "name"] call axr_fnc_sortName;
        private _value = switch (_sort) do {
            case "name": {_name};
            case "mod": {["", toLower ((_info get "mod") select 1)] select (((_info get "mod") select 0) != "#vanilla")};
            case "faction": {toLower (_info get "faction")};
            default {_dir * ((_info get "values") select _place)};
        };
        _rows pushBack [_value, _name, _shown, _i >= 0, _info, count _classes];
    };
} forEach ((_index get "tabs") select _tab);
_rows sort (_place >= 0 || {_dir > 0});

private _list = _display displayCtrl 13;
private _color = (missionNamespace getVariable ["ace_arsenal_favoritesColor", [0.9, 0.875, 0.6]]) select [0, 3];
private _logos = !((missionNamespace getVariable ["ace_arsenal_enableModIcons", 1]) in [0, false]);
_s set ["filling", true];
lbClear _list;
{
    _x params ["", "", "_shown", "_current", "_info", "_count"];
    private _i = _list lbAdd (_info get "name");
    _list lbSetData [_i, _shown];
    _list lbSetPicture [_i, _info get "picture"];
    if (_logos) then {_list lbSetPictureRight [_i, (_info get "mod") select 2]};
    private _tip = format ["%1\n%2\n%3 - %4", _info get "name", _shown, _info get "faction", (_info get "mod") select 1];
    if (_count > 1) then {_tip = _tip + "\n" + format [localize "STR_axr_veh_variants", _count]};
    _list lbSetTooltip [_i, _tip];
    if ((toLowerANSI _shown) in _favorites) then {
        _list lbSetColor [_i, _color + [1]];
        _list lbSetSelectColor [_i, _color + [1]];
    };
    if (_current) then {_list lbSetCurSel _i};
} forEach _rows;
_s set ["filling", false];
call axr_veh_fnc_panel;
[0] call axr_veh_fnc_stats;
