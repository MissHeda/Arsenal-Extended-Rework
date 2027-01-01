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
private _lines = [_class, _v] call axr_veh_fnc_statLines;
private _pages = ceil (count _lines / 5);
private _page = ((_s get "page") + _by + _pages) mod _pages;
_s set ["page", _page];
private _box = _display displayCtrl 51;
(_box controlsGroupCtrl 54) ctrlSetText format [localize "STR_axr_veh_page", _page + 1, _pages];
for "_i" from 0 to 4 do {
    private _line = _lines param [_page * 5 + _i, []];
    private _show = _line isNotEqualTo [];
    {(_box controlsGroupCtrl (5100 + _x + _i * 10)) ctrlShow _show} forEach [0, 1, 2, 3, 4];
    if (_show) then {
        _line params ["_name", "_part", "_text"];
        _part = 0 max _part min 1;
        (_box controlsGroupCtrl (5100 + _i * 10)) ctrlSetText localize ("STR_axr_veh_sort_" + _name);
        (_box controlsGroupCtrl (5102 + _i * 10)) progressSetPosition _part;
        // always at the start: white, and the same text in black as far as the bar reaches
        private _over = _box controlsGroupCtrl (5104 + _i * 10);
        {
            _x ctrlSetText _text;
            _x ctrlSetTooltip (["", _text] select (count _text > 24));
        } forEach [_box controlsGroupCtrl (5103 + _i * 10), _over controlsGroupCtrl (5105 + _i * 10)];
        _over ctrlSetPositionW (_part * 45 * pixelW * pixelGridNoUIScale * 0.25);
        _over ctrlCommit 0;
    };
};
private _box2 = _display displayCtrl 11;
(_box2 controlsGroupCtrl 1102) ctrlSetText (_info get "name");
(_box2 controlsGroupCtrl 1103) ctrlSetText format ["%1  -  %2", _class, [_info get "author", (_info get "mod") select 1] select ((_info get "author") == "")];
private _logo = (_info get "mod") select 2;
(_box2 controlsGroupCtrl 1105) ctrlSetText _logo;
(_box2 controlsGroupCtrl 1105) ctrlSetTooltip ((_info get "mod") select 1);
{(_box2 controlsGroupCtrl _x) ctrlShow (_logo != "")} forEach [1104, 1105];
(_box2 controlsGroupCtrl 1106) ctrlSetTooltip format [localize "STR_axr_veh_cat_mod_tip", (_info get "mod") select 1];
