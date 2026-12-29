/*
 * axr_veh_fnc_panel - the options below the left list, as below the lists of the ACE Arsenal: variants of the row (classes with the same model),
 * paint and parts as values to click. The list above gets shorter by the height of the panel. A click on the header folds it.
 * Arguments: none
 */
if (isNil "axr_veh_s") exitWith {};
private _s = axr_veh_s;
private _display = _s get "display";
private _gw = pixelW * pixelGridNoUIScale * 0.25;
private _gh = pixelH * pixelGridNoUIScale * 0.25;
private _group = _s getOrDefault ["panel", controlNull];
private _scroll = if (isNull _group) then {0} else {(ctrlScrollValues _group) select 0};
{ctrlDelete _x} forEach (_s getOrDefault ["panelCtrls", []]);
_s set ["panelCtrls", []];
private _list = _display displayCtrl 13;
private _x0 = safeZoneX + 13 * _gw;
private _y0 = safeZoneY + 14 * _gh;
private _all = safeZoneH - 16.5 * _gh;
private _v = _s get "preview";
private _class = typeOf _v;
private _info = [_class] call axr_veh_fnc_info;
private _record = _s get "record";
private _index = call axr_veh_fnc_index;

// ----- what there is to choose: [title, [[text, picture, chosen, click, tooltip], ...]] -----
private _blocks = [];
private _start = (_s get "start") getOrDefault ["class", ""];
private _variants = ((_index get "rows") getOrDefault [((_index get "row") getOrDefault [toLowerANSI _class, ["", 0]]) select 0, []]) select {_x == _start || {[_x, _s get "filter"] call axr_veh_fnc_allowed}};
if (count _variants > 1) then {
    private _names = _variants apply {([_x] call axr_veh_fnc_info) get "name"};
    _blocks pushBack [localize "STR_axr_veh_variant", _variants apply {
        private _one = [_x] call axr_veh_fnc_info;
        private _name = _one get "name";
        // the same name twice: the faction tells them apart
        if ({_x == _name} count _names > 1) then {_name = _one get "faction"};
        [_name, _one get "preview", _x == _class, ["class", _x], format ["%1\n%2\n%3", _one get "name", _one get "faction", _x]]
    }];
};
if (count (_info get "paints") > 1) then {
    private _paint = _record get "paint";
    _blocks pushBack [localize "STR_axr_veh_paint", (_info get "paints") apply {
        _x params ["_source", "_name"];
        private _pictures = getArray (configOf _v >> "textureSources" >> _source >> "textures");
        [_name, _pictures param [_pictures findIf {_x isEqualType "" && {_x != ""}}, ""], _source == _paint, ["paint", _source], _name]
    }];
};
if (_info get "parts" isNotEqualTo []) then {
    private _parts = _record get "parts";
    _blocks pushBack [localize "STR_axr_veh_parts", (_info get "parts") apply {
        _x params ["_source", "_name"];
        private _i = _parts findIf {(_x select 0) == _source};
        [_name, "", _i >= 0 && {(_parts select _i select 1) > 0.5}, ["part", _source], _name + "\n" + _source]
    }];
};
if (_blocks isEqualTo []) exitWith {
    _s set ["panel", controlNull];
    _list ctrlSetPosition [_x0, _y0, 80 * _gw, _all];
    _list ctrlCommit 0;
};

// ----- header -----
private _ctrls = [];
private _folded = uiNamespace getVariable ["axr_veh_folded", false];
private _cellW = 19.25;
private _cellH = 10;
private _need = 1;
{_need = _need + 6 + (ceil (count (_x select 1) / 4)) * (_cellH + 0.75)} forEach _blocks;
private _height = [_need min 120 min (0.5 * _all / _gh), 0] select _folded;
private _top = _y0 + _all - (_height + 6) * _gh;
_list ctrlSetPosition [_x0, _y0, 80 * _gw, _all - (_height + 6.5) * _gh];
_list ctrlCommit 0;
private _fnc_add = {
    params ["_type", "_position", ["_parent", controlNull]];
    private _ctrl = if (isNull _parent) then {_display ctrlCreate [_type, -1]} else {_display ctrlCreate [_type, -1, _parent]};
    if (isNull _parent) then {_ctrls pushBack _ctrl};
    _ctrl ctrlSetPosition _position;
    _ctrl ctrlCommit 0;
    _ctrl
};
["axr_ui_bar", [_x0, _top, 80 * _gw, 6 * _gh]] call _fnc_add;
private _title = ["axr_ui_barTitle", [_x0, _top, 56 * _gw, 6 * _gh]] call _fnc_add;
_title ctrlSetText (_info get "name");
private _mod = ["axr_ui_barAuthor", [_x0 + 45 * _gw, _top, 30 * _gw, 6 * _gh]] call _fnc_add;
_mod ctrlSetText ((_info get "mod") select 1);
private _arrow = ["axr_ui_barArrow", [_x0 + 75.5 * _gw, _top + 1.4 * _gh, 3.2 * _gw, 3.2 * _gh]] call _fnc_add;
_arrow ctrlSetText "\a3\ui_f\data\gui\rsccommon\rsccombo\arrow_combo_ca.paa";
_arrow ctrlSetAngle [[0, -90] select _folded, 0.5, 0.5];
private _fold = ["axr_ui_fold", [_x0, _top, 80 * _gw, 6 * _gh]] call _fnc_add;
_fold ctrlAddEventHandler ["ButtonClick", {
    uiNamespace setVariable ["axr_veh_folded", !(uiNamespace getVariable ["axr_veh_folded", false])];
    ["panel"] call axr_veh_fnc_later;
    true
}];

// ----- values -----
_group = controlNull;
if (!_folded) then {
    ["axr_ui_plate", [_x0, _top + 6 * _gh, 80 * _gw, _height * _gh]] call _fnc_add;
    _group = ["axr_veh_group", [_x0, _top + 6 * _gh, 80 * _gw, _height * _gh]] call _fnc_add;
    private _y = 0.5;
    {
        _x params ["_name", "_values"];
        private _head = ["axr_ui_title", [0.5 * _gw, _y * _gh, 76 * _gw, 5 * _gh], _group] call _fnc_add;
        _head ctrlSetText _name;
        _y = _y + 5.5;
        {
            _x params ["_text", "_picture", "_chosen", "_click", "_tip"];
            private _cx = (0.6 + (_forEachIndex mod 4) * (_cellW + 0.4)) * _gw;
            private _cy = (_y + (floor (_forEachIndex / 4)) * (_cellH + 0.75)) * _gh;
            private _box = [_cx, _cy, (_cellW - 0.4) * _gw, _cellH * _gh];
            ["axr_ui_tile", _box, _group] call _fnc_add;
            if (_picture != "") then {
                private _image = ["axr_ui_imageFill", _box, _group] call _fnc_add;
                _image ctrlSetText _picture;
                _image ctrlSetTextColor [0.9, 0.9, 0.9, 1];
            };
            private _label = ["axr_veh_cellText", _box, _group] call _fnc_add;
            _label ctrlSetText _text;
            // in the middle of the value, however many lines it takes
            private _tall = ctrlTextHeight _label;
            if (_tall > (_box select 3)) then {
                _label ctrlSetFontHeight (3 * _gh);
                _tall = (ctrlTextHeight _label) min (_box select 3);
            };
            _label ctrlSetPosition [_box select 0, (_box select 1) + ((_box select 3) - _tall) / 2, _box select 2, _tall];
            _label ctrlCommit 0;
            if (_chosen) then {
                {
                    ["axr_ui_border", _x, _group] call _fnc_add;
                } forEach [
                    [_cx, _cy, _box select 2, 2 * pixelH],
                    [_cx, _cy + (_box select 3) - 2 * pixelH, _box select 2, 2 * pixelH],
                    [_cx, _cy, 2 * pixelW, _box select 3],
                    [_cx + (_box select 2) - 2 * pixelW, _cy, 2 * pixelW, _box select 3]
                ];
            };
            private _button = ["axr_ui_button", _box, _group] call _fnc_add;
            _button ctrlSetTooltip _tip;
            _button setVariable ["axr_veh_click", _click];
            _button ctrlAddEventHandler ["ButtonClick", {["pick", (_this select 0) getVariable "axr_veh_click"] call axr_veh_fnc_later; true}];
        } forEach _values;
        _y = _y + (ceil (count _values / 4)) * (_cellH + 0.75);
    } forEach _blocks;
    if ((_s getOrDefault ["panelOf", ""]) == _class) then {_group ctrlSetScrollValues [_scroll, -1]};
};
_s set ["panelOf", _class];
_s set ["panel", _group];
_s set ["panelCtrls", _ctrls];
if (_s get "hidden") then {{_x ctrlShow false} forEach _ctrls};
