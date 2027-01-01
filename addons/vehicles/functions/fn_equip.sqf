/*
 * axr_veh_fnc_equip - crew tab: the list has the seats, one person is marked. Below it a panel that looks and folds like the one of the versions on the left:
 * who sits in the vehicle, the equipment of the marked person, and a tile for everybody who can get a copy of it (Mia 2027-01-02). A white border: that
 * is how it is now. The tiles are ours, place and look come from the option panel (axr_fnc_uiCreate, axr_fnc_uiLayout), side "vehC".
 * Arguments: 0: what <STRING>  others:
 *   "fill", shown <BOOL>      the crew tab is open; else the panel goes and the list gets its room back
 *   "mark", seat [role, index, turret]     the person the panel is about
 *   "double", row of the list              into the ACE Arsenal with them
 *   "click", tile <STRING>, seat <ARRAY>   "all" / "need" / "none" seats, "edit", "one" / "every" as the class comes, "copy" onto a seat, "copyAll"
 */
params ["_what", ["_a", false], ["_b", []]];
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
        if (!_a) exitWith {
            if (isNil {_st get "rec"}) exitWith {};
            _st deleteAt "rec";
            (_st get "group") ctrlShow false;
            _list ctrlSetPosition (_st get "orig");
            _list ctrlCommit 0;
        };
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
        if (_marked < 0 && {_rows isNotEqualTo []}) then {
            _marked = 0;
            _s set ["equipOf", _rows select 0 select 0 select [1, 3]];
        };
        // what somebody wears, also when it is only what the class comes with
        private _worn = _rows apply {
            private _loadout = ["get", _gear, _x select 0 select [1, 3]] call axr_veh_fnc_gear;
            if (_loadout isEqualTo []) then {getUnitLoadout (_x select 0 select 0)} else {_loadout}
        };
        private _pictures = _worn apply {getText (configFile >> "CfgWeapons" >> ((_x param [3, []]) param [0, ""]) >> "picture")};
        _s set ["equipPictures", createHashMapFromArray (_rows apply {[str (_x select 0 select [1, 3]), _pictures select _forEachIndex]})];
        private _some = _marked >= 0;
        private _who = if (_some) then {_rows select _marked select 1} else {""};
        private _mine = _worn param [_marked, []];

        // ----- what the panel has: [key, title, [[click, seat, text, tooltip, picture, as it is now], ...]] -----
        private _free = _seats select {!((_x select [0, 3]) in _players)};
        private _needed = _free select {["needed", _v, _x] call axr_veh_fnc_gear};
        private _taken = _crew apply {_x select [1, 3]};
        private _fnc_are = {count _this == count _taken && {_this findIf {!((_x select [0, 3]) in _taken)} < 0}};
        private _manned = [["all", [], localize "STR_axr_veh_crew_all", localize "STR_axr_veh_crew_all_tip", "", _free isNotEqualTo [] && {_free call _fnc_are}]];
        if (_needed isNotEqualTo [] && {count _needed < count _free}) then {
            _manned pushBack ["need", [], localize "STR_axr_veh_crew_need", localize "STR_axr_veh_crew_need_tip", "", _needed call _fnc_are];
        };
        _manned pushBack ["none", [], localize "STR_axr_veh_crew_none", localize "STR_axr_veh_crew_none_tip", "", _taken isEqualTo []];
        private _blocks = [["seats", localize "STR_axr_veh_seats", _manned]];
        if (_some) then {
            _blocks pushBack ["equip", format ["%1: %2", localize "STR_axr_veh_equip", _who], [
                ["edit", [], localize "STR_axr_veh_equip_edit", localize "STR_axr_veh_equip_tip", _pictures select _marked, false],
                ["one", [], localize "STR_axr_veh_equip_one", localize "STR_axr_veh_equip_one_tip", "", false],
                ["every", [], localize "STR_axr_veh_equip_none", localize "STR_axr_veh_equip_none_tip", "", false]
            ]];
        };
        if (count _rows > 1) then {
            private _same = _worn apply {_x isEqualTo _mine};
            private _tiles = [["copyAll", [], localize "STR_axr_veh_equip_everybody", "", "", !(false in _same)]];
            {
                private _tip = [format [localize "STR_axr_veh_equip_copy_tip", _who, _x select 1], _x select 1] select (_forEachIndex == _marked);
                // "Passenger (Left Seat)" is too long for a tile: what the bracket says, the tooltip has all of it
                private _short = _x select 1;
                private _bracket = _short regexFind ["\(([^()]+)\)$"];
                if (_bracket isNotEqualTo []) then {_short = ((_bracket select 0) select 1) select 0};
                if (_forEachIndex != _marked) then {_tiles pushBack ["copy", _x select 0 select [1, 3], _short, _tip, _pictures select _forEachIndex, _same select _forEachIndex]};
            } forEach _rows;
            _blocks pushBack ["copy", format [localize "STR_axr_veh_equip_to", _who], _tiles];
        };

        // ----- the controls: only anew when there are others, so that a scrolled panel stays where it is -----
        private _sig = str (_blocks apply {[_x select 0, (_x select 2) apply {[_x select 0, _x select 2]}]});
        private _new = _sig != (_st get "sig") || {isNil {_st get "rec"}};
        private _group = _st get "group";
        private _gh = pixelH * pixelGridNoUIScale * 0.25;
        private _font = getText (configFile >> "axr_ui_cellText" >> "font");
        if (_font == "") then {_font = getText (configFile >> "RscText" >> "font")};
        private _fit = 15.5 * axr_imageScale * pixelW * pixelGridNoUIScale * 0.25;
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
                _x params ["_key", "", "_tiles"];
                private _title = "axr_ui_title" call _fnc_make;
                _title ctrlSetFontHeight (4.5 * _gh);
                private _fold = "axr_ui_fold" call _fnc_make;
                _fold setVariable ["axr_fold", ["vehC", "o:axr_crew_" + _key]];
                _fold ctrlSetTooltip localize "STR_axr_fold_tip";
                _fold ctrlAddEventHandler ["ButtonClick", {[_this select 0] call axr_fnc_uiFold}];
                private _arrow = "axr_ui_barArrow" call _fnc_make;
                _arrow ctrlSetText "\a3\ui_f\data\gui\rsccommon\rsccombo\arrow_combo_ca.paa";
                _arrow ctrlEnable false;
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
                    _button ctrlAddEventHandler ["ButtonClick", {["equip", ["click"] + ((_this select 0) getVariable "axr_tile")] call axr_veh_fnc_later}];
                    [_picture, _check, _button, _text, _tile]
                };
                [_title, _cells, controlNull, _fold, _arrow, _line]
            }];
        };
        {
            _x params ["", "_heading", "_tiles"];
            ((_st get "blocks") select _forEachIndex) params ["_title", "_cells"];
            _title ctrlSetText _heading;
            {
                _x params ["_click", "_seat", "_label", "_tip", "_image", "_is"];
                (_cells select _forEachIndex) params ["_picture", "", "_button", "_text"];
                _picture ctrlSetText _image;
                _picture ctrlSetTextColor [1, 1, 1, 0.55];
                _text ctrlSetText _label;
                private _width = if (_font == "") then {0} else {_label getTextWidth [_font, 5 * _gh]};
                _text ctrlSetFontHeight (5 * _gh * (((_fit / (_width max 0.001)) min 1) max 0.55));
                _button setVariable ["axr_tile", [_click, _seat]];
                _button ctrlSetTooltip _tip;
                _button setVariable ["axr_chosen", _is];
            } forEach _tiles;
        } forEach _blocks;
        (_group controlsGroupCtrl ((_st get "idcGroup") + 1)) ctrlSetText localize "STR_axr_veh_crew";
        (_group controlsGroupCtrl ((_st get "idcGroup") + 2)) ctrlSetText format ["%1 / %2", count _taken + count _players, count _seats];
        ["vehC"] call axr_fnc_uiLayout;
    };
    case "mark": {
        _s set ["equipOf", _a];
        ["fillRight"] call axr_veh_fnc_later;
    };
    // a double click on the row, but not on its box, which was clicked twice then
    case "double": {
        private _seat = ((_s get "rightRows") param [_a, []]) param [1, []];
        private _i = _rows findIf {(_x select 0 select [1, 3]) isEqualTo _seat};
        private _box = (([14] call axr_fnc_listMetrics) select 2) / pixelH * pixelW * 1.15;
        if (_i >= 0 && {(getMousePosition select 0) > ((ctrlPosition (_st get "list")) select 0) + _box}) then {["dress", _rows select _i select 0] call axr_veh_fnc_pick};
    };
    case "click": {
        if (_a in ["all", "need", "none"]) exitWith {["crewAll", _a] call axr_veh_fnc_pick};
        if (_marked < 0) exitWith {};
        private _one = _rows select _marked select 0;
        private _others = (_rows apply {_x select 0 select [1, 3]}) - [_one select [1, 3]];
        private _fnc_copied = {[format [localize "STR_axr_veh_equip_copied", _rows select _marked select 1, _this]] call axr_veh_fnc_message};
        switch (_a) do {
            case "edit": {["dress", _one] call axr_veh_fnc_pick};
            case "one": {["gearNone", [_one select [1, 3]]] call axr_veh_fnc_pick};
            case "every": {["gearNone", _others + [_one select [1, 3]]] call axr_veh_fnc_pick};
            case "copyAll": {
                ["gearCopy", _one, _others] call axr_veh_fnc_pick;
                (localize "STR_axr_veh_equip_everybody") call _fnc_copied;
            };
            case "copy": {
                private _i = _rows findIf {(_x select 0 select [1, 3]) isEqualTo _b};
                if (_i < 0) exitWith {};
                ["gearCopy", _one, [_b]] call axr_veh_fnc_pick;
                (_rows select _i select 1) call _fnc_copied;
            };
        };
    };
};
