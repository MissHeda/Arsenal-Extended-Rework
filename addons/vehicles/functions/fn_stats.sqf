/*
 * axr_veh_fnc_stats - values of the vehicle, five to a page; the bars compare with the best one of the same kind.
 * Arguments: 0: pages forwards or back <NUMBER> (0: only refresh)
 */
params [["_by", 0]];
if (isNil "axr_veh_s") exitWith {};
private _s = axr_veh_s;
private _display = _s get "display";
private _v = _s get "preview";
if (isNull _v) exitWith {};
private _class = typeOf _v;
private _info = [_class] call axr_veh_fnc_info;
private _index = call axr_veh_fnc_index;
private _tab = ((_index get "row") getOrDefault [toLowerANSI _class, ["", 0]]) select 1;
private _max = (_index get "max") select _tab;
(_info get "values") params ["_speed", "_armor", "_seats", "_fuel", "_room", "_pylons", "_lift"];
(boundingBoxReal _v) params ["_low", "_high"];
private _dim = _high vectorDiff _low;
private _weapons = _info get "weapons";
private _fnc_n = {(round _this) toFixed 0};
private _lines = [
    ["speed", _speed / (_max select 0), format ["%1 km/h", _speed call _fnc_n]],
    ["armor", _armor / (_max select 1), _armor call _fnc_n],
    ["seats", _seats / (_max select 2), str _seats],
    ["fuel", _fuel / (_max select 3), _fuel call _fnc_n],
    ["mass", (getMass _v) / 60000, format ["%1 t", (getMass _v / 1000) toFixed 1]],
    ["cargo", _room / (_max select 4), _room call _fnc_n],
    ["weapons", (count _weapons) / 8, [_weapons joinString ", ", "-"] select (_weapons isEqualTo [])],
    ["pylons", _pylons / (_max select 5), str _pylons],
    ["lift", _lift / (_max select 6), [format ["%1 kg", _lift call _fnc_n], "-"] select (_lift <= 0)],
    ["size", (_dim select 1) / 40, format ["%1 x %2 x %3 m", (_dim select 1) toFixed 1, (_dim select 0) toFixed 1, (_dim select 2) toFixed 1]]
];
private _pages = ceil (count _lines / 5);
private _page = ((_s get "page") + _by + _pages) mod _pages;
_s set ["page", _page];
private _box = _display displayCtrl 51;
(_box controlsGroupCtrl 54) ctrlSetText format [localize "STR_axr_veh_page", _page + 1, _pages];
for "_i" from 0 to 4 do {
    private _line = _lines param [_page * 5 + _i, []];
    private _show = _line isNotEqualTo [];
    {(_box controlsGroupCtrl (5100 + _x + _i * 10)) ctrlShow _show} forEach [0, 1, 2, 3];
    if (_show) then {
        _line params ["_name", "_part", "_text"];
        _part = 0 max _part min 1;
        (_box controlsGroupCtrl (5100 + _i * 10)) ctrlSetText localize ("STR_axr_veh_sort_" + _name);
        (_box controlsGroupCtrl (5102 + _i * 10)) progressSetPosition _part;
        private _ctrl = _box controlsGroupCtrl (5103 + _i * 10);
        _ctrl ctrlSetText _text;
        _ctrl ctrlSetTooltip (["", _text] select (count _text > 24));
        // black on the bar; if it is too short, white beside it
        private _gw = pixelW * pixelGridNoUIScale * 0.25;
        private _on = _part * 45 * _gw > ctrlTextWidth _ctrl;
        private _x0 = [_part * 45, 0] select _on;
        _ctrl ctrlSetTextColor ([[1, 1, 1, 1], [0, 0, 0, 1]] select _on);
        _ctrl ctrlSetPositionX (_x0 * _gw);
        _ctrl ctrlSetPositionW ((46 - _x0) * _gw);
        _ctrl ctrlCommit 0;
    };
};
private _box2 = _display displayCtrl 11;
(_box2 controlsGroupCtrl 1102) ctrlSetText (_info get "name");
(_box2 controlsGroupCtrl 1103) ctrlSetText format ["%1  -  %2", _class, [_info get "author", (_info get "mod") select 1] select ((_info get "author") == "")];
private _logo = (_info get "mod") select 2;
(_box2 controlsGroupCtrl 1105) ctrlSetText _logo;
(_box2 controlsGroupCtrl 1105) ctrlSetTooltip ((_info get "mod") select 1);
{(_box2 controlsGroupCtrl _x) ctrlShow (_logo != "")} forEach [1104, 1105];
