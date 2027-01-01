/*
 * axr_veh_fnc_equip - crew tab: the list has the seats, one person is marked. Below it a panel that looks and folds like the one of the versions on the left:
 * the equipment of the marked person (Mia 2027-01-02).
 * The tiles are ours, place and look come from the option panel (axr_fnc_uiCreate, axr_fnc_uiLayout), side "vehC".
 * Arguments: 0: what <STRING>  others:
 *   "fill", shown <BOOL>      the crew tab is open; else the panel goes and the list gets its room back
 *   "mark", seat [role, index, turret]     the person whose block is open; [] = none
 *   "fold", seat                          the title of a block was clicked: opens it, closes it when it is open
 *   "double", row of the list              into the ACE Arsenal with them
 *   "click", tile <STRING>    "edit" / "one" (as the class comes) for the marked one, "editAll" / "every" for everybody
 */
params ["_what", ["_a", false]];
if (isNil "axr_veh_s") exitWith {};
private _s = axr_veh_s;
private _display = _s get "display";
private _v = _s get "preview";
private _record = _s get "record";
private _gear = _record getOrDefault ["gear", []];
private _st = _s get "crewPanel";
private _rows = _s getOrDefault ["equipRows", []];   // [[class, role, index, turret], name]
private _marked = _rows findIf {(_x select 0 select [1, 3]) isEqualTo (_s getOrDefault ["equipOf", []])};
switch (_what) do {
    case "fill": {
        private _list = _st get "list";
        private _fnc_away = {
            if (isNil {_st get "rec"}) exitWith {};
            _st deleteAt "rec";
            (_st get "group") ctrlShow false;
            _list ctrlSetPosition (_st get "orig");
            _list ctrlCommit 0;
        };
        if (!_a) exitWith {call _fnc_away};
        private _seats = [_v] call axr_veh_fnc_seats;
        private _uav = ([typeOf _v] call axr_veh_fnc_info) get "uav";   // nobody to dress in a drone
        private _crew = _record get "crew";
        private _players = (["players", _s get "target", typeOf _v] call axr_veh_fnc_gear) apply {_x select 0};
        _rows = [];
        {
            _x params ["_role", "_index", "_path", "_name"];
            private _i = _crew findIf {(_x select [1, 3]) isEqualTo [_role, _index, _path]};
            if (_i >= 0 && {!_uav}) then {_rows pushBack [_crew select _i, _name]};
        } forEach _seats;
        _s set ["equipRows", _rows];
        _marked = _rows findIf {(_x select 0 select [1, 3]) isEqualTo (_s getOrDefault ["equipOf", []])};

        // ----- what the panel has (Mia 2027-01-02): "All units", always open, then everybody who sits there; only the marked one is open -----
        // [key, title, open, [[click, text, tooltip, picture], ...]]
        private _blocks = [];
        if (_rows isNotEqualTo []) then {
            _blocks pushBack ["", localize "STR_axr_veh_equip_all", true, [
                ["editAll", localize "STR_axr_veh_equip_edit_all", localize "STR_axr_veh_equip_edit_all_tip", ""],
                ["every", localize "STR_axr_veh_equip_none", localize "STR_axr_veh_equip_none_tip", ""]
            ]];
        };
        {
            _x params ["_one", "_name"];
            private _seat = _one select [1, 3];
            private _uniform = "";
            if (_forEachIndex == _marked) then {
                // what they wear, also when it is only what the class comes with
                private _loadout = ["get", _gear, _seat] call axr_veh_fnc_gear;
                if (_loadout isEqualTo []) then {_loadout = getUnitLoadout (_one select 0)};
                _uniform = getText (configFile >> "CfgWeapons" >> ((_loadout param [3, []]) param [0, ""]) >> "picture");
            };
            _blocks pushBack [str _seat, _name, _forEachIndex == _marked, [
                ["edit", localize "STR_axr_veh_equip_edit", localize "STR_axr_veh_equip_tip", _uniform],
                ["one", localize "STR_axr_veh_equip_one", localize "STR_axr_veh_equip_one_tip", ""]
            ]];
        } forEach _rows;
        // nobody there, or a drone: the whole column for the seats
        if (_blocks isEqualTo []) exitWith {call _fnc_away};

        // ----- the controls: only anew when there are others, so that a scrolled panel stays where it is -----
        private _sig = str (_blocks apply {[_x select 0, (_x select 3) apply {_x select [0, 2]}]});
        private _new = _sig != (_st get "sig") || {isNil {_st get "rec"}};
        private _group = _st get "group";
        private _gh = pixelH * pixelGridNoUIScale * 0.25;
        private _font = getText (configFile >> "axr_ui_cellText" >> "font");
        if (_font == "") then {_font = getText (configFile >> "RscText" >> "font")};
        private _fit = 32 * pixelW * pixelGridNoUIScale * 0.25;   // two in a row
        _st set ["cols", 2];
        _st set ["folded", (_blocks select {!(_x select 2)}) apply {_x select 0}];
        _st set ["sig", _sig];
        _st set ["rec", createHashMap];
        if (_new) then {
            {ctrlDelete _x} forEach (_st get "ctrls");
            private _ctrls = [];
            _st set ["ctrls", _ctrls];
            private _fnc_make = {
                private _ctrl = _display ctrlCreate [_this, -1, _group];
                _ctrls pushBack _ctrl;
                _ctrl
            };
            _st set ["blocks", _blocks apply {
                _x params ["_key", "", "", "_tiles"];
                private _title = "axr_ui_title" call _fnc_make;
                _title ctrlSetFontHeight (4.5 * _gh);
                private _fold = controlNull;
                private _arrow = controlNull;
                if (_key != "") then {
                    _fold = "axr_ui_fold" call _fnc_make;
                    _fold setVariable ["axr_fold", ["vehC", _key]];
                    _fold ctrlSetTooltip localize "STR_axr_fold_tip";
                    _fold ctrlAddEventHandler ["ButtonClick", {["equip", ["fold", parseSimpleArray (((_this select 0) getVariable "axr_fold") select 1)]] call axr_veh_fnc_later}];
                    _arrow = "axr_ui_barArrow" call _fnc_make;
                    _arrow ctrlSetText "\a3\ui_f\data\gui\rsccommon\rsccombo\arrow_combo_ca.paa";
                    _arrow ctrlEnable false;
                };
                private _line = "axr_ui_line" call _fnc_make;
                private _cells = _tiles apply {
                    private _tile = "axr_ui_tile" call _fnc_make;
                    private _picture = "axr_ui_imageSquare" call _fnc_make;
                    private _text = "axr_ui_cellText" call _fnc_make;
                    private _check = "axr_ui_check" call _fnc_make;
                    _check ctrlSetFade 1;
                    _check ctrlEnable false;
                    _check ctrlCommit 0;
                    private _button = "axr_ui_button" call _fnc_make;
                    _button setVariable ["axr_ctrls", _ctrls];
                    _button ctrlAddEventHandler ["ButtonClick", {["equip", ["click", (_this select 0) getVariable "axr_tile"]] call axr_veh_fnc_later}];
                    [_picture, _check, _button, _text, _tile]
                };
                [_title, _cells, controlNull, _fold, _arrow, _line]
            }];
        };
        {
            _x params ["", "_heading", "", "_tiles"];
            ((_st get "blocks") select _forEachIndex) params ["_title", "_cells"];
            _title ctrlSetText _heading;
            {
                _x params ["_click", "_label", "_tip", "_image"];
                (_cells select _forEachIndex) params ["_picture", "", "_button", "_text"];
                _picture ctrlSetText _image;
                _picture ctrlSetTextColor [1, 1, 1, 0.55];
                _text ctrlSetText _label;
                private _width = if (_font == "") then {0} else {_label getTextWidth [_font, 5 * _gh]};
                _text ctrlSetFontHeight (5 * _gh * (((_fit / (_width max 0.001)) min 1) max 0.55));
                _button setVariable ["axr_tile", _click];
                _button ctrlSetTooltip _tip;
            } forEach _tiles;
        } forEach _blocks;
        (_group controlsGroupCtrl ((_st get "idcGroup") + 1)) ctrlSetText localize "STR_axr_veh_crew";
        (_group controlsGroupCtrl ((_st get "idcGroup") + 2)) ctrlSetText format ["%1 / %2", count _crew + count _players, count _seats];
        ["vehC"] call axr_fnc_uiLayout;
        // the block that was opened comes into view
        private _open = _s getOrDefault ["equipOf", []];
        if (_marked >= 0 && {_new || {_open isNotEqualTo (_st getOrDefault ["openWas", []])}}) then {
            private _bottom = 0;
            {if (ctrlShown _x) then {_bottom = _bottom max (((ctrlPosition _x) select 1) + ((ctrlPosition _x) select 3))}} forEach (_st get "ctrls");
            private _high = (ctrlPosition _group) select 3;
            private _more = _bottom + 2 * _gh - _high;
            if (_more <= 2 * _gh) exitWith {};
            ((_st get "blocks") select (_marked + 1)) params ["_title", "_cells"];
            private _top = ((ctrlPosition _title) select 1) - 2 * _gh;
            (ctrlPosition ((_cells select 0) select 2)) params ["", "_cy", "", "_ch"];
            private _at = ((ctrlScrollValues _group) select 0) * _more;
            _at = (_at max (_cy + _ch + 2 * _gh - _high)) min _top;
            _st set ["scrollTo", [((_at / _more) max 0) min 1, 4]];   // over the next frames (axr_veh_fnc_tick): the engine still has the range of before
        };
        _st set ["openWas", [[], _open] select (_marked >= 0)];
    };
    case "mark": {
        _s set ["equipOf", _a];
        ["fillRight"] call axr_veh_fnc_later;
    };
    case "fold": {
        ["mark", [_a, []] select (_a isEqualTo (_s getOrDefault ["equipOf", []]))] call axr_veh_fnc_equip;
    };
    // a double click on the row, but not on its box, which was clicked twice then
    case "double": {
        private _seat = ((_s get "rightRows") param [_a, []]) param [1, []];
        private _i = _rows findIf {(_x select 0 select [1, 3]) isEqualTo _seat};
        private _box = (([14] call axr_fnc_listMetrics) select 2) / pixelH * pixelW * 1.15;
        if (_i >= 0 && {(getMousePosition select 0) > ((ctrlPosition (_st get "list")) select 0) + _box}) then {["dress", _rows select _i select 0] call axr_veh_fnc_pick};
    };
    case "click": {
        if (_rows isEqualTo []) exitWith {};
        private _one = _rows select (_marked max 0) select 0;
        switch (_a) do {
            // begins with what the marked one wears, else the first
            case "editAll": {["dress", _one + [true]] call axr_veh_fnc_pick};
            case "every": {["gearNone", _rows apply {_x select 0 select [1, 3]}] call axr_veh_fnc_pick};
            case "edit": {if (_marked >= 0) then {["dress", _one] call axr_veh_fnc_pick}};
            case "one": {if (_marked >= 0) then {["gearNone", [_one select [1, 3]]] call axr_veh_fnc_pick}};
        };
    };
};
