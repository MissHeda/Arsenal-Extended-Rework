/*
 * axr_veh_fnc_equip - crew tab: two boxes instead of one. Above the seats (list 14), below what the people wear: on the left whose equipment, on the right
 * who gets a copy of it, one click each (Mia 2027-01-01). A tick on the right: wears the same already. Players are in neither list.
 * Arguments: 0: what <STRING>  others:
 *   "layout", crew tab open <BOOL>, with the lower box <BOOL>     "fill"
 *   "from", row          left list: whose equipment               "to", row      right list: gets a copy
 *   "edit" into the ACE Arsenal with who is marked                "one" / "all"  as the class comes: who is marked / everybody
 */
params ["_what", ["_a", false], ["_b", false]];
if (isNil "axr_veh_s") exitWith {};
private _s = axr_veh_s;
private _display = _s get "display";
private _record = _s get "record";
private _gear = _record getOrDefault ["gear", []];
private _from = _display displayCtrl 64;
private _to = _display displayCtrl 65;
private _rows = _s getOrDefault ["equipRows", []];   // [[class, role, index, turret], name]
private _marked = _rows findIf {(_x select 0 select [1, 3]) isEqualTo (_s getOrDefault ["equipOf", []])};
switch (_what) do {
    case "layout": {
        private _gw = pixelW * pixelGridNoUIScale * 0.25;
        private _gh = pixelH * pixelGridNoUIScale * 0.25;
        private _x0 = safeZoneX + safeZoneW - 113 * _gw;
        private _y0 = safeZoneY + 14 * _gh;
        private _all = safeZoneH - 28.5 * _gh;
        private _list = _display displayCtrl 14;
        private _rowH = ([14] call axr_fnc_listMetrics) select 2;
        private _shown = !(_s get "hidden");
        private _top = [_all, 0.46 * _all] select (_a && _b);
        private _fnc_place = {
            params ["_idc", "_x", "_y", "_w", "_h"];
            private _ctrl = _display displayCtrl _idc;
            _ctrl ctrlSetPosition [_x, _y, _w, _h];
            _ctrl ctrlCommit 0;
        };
        // whole rows, else the last one is cut
        private _fnc_whole = {if (_rowH > 0.002 && {_this > _rowH}) then {(floor ((_this - pixelH) / _rowH + 0.01)) * _rowH + pixelH} else {_this}};
        {[_x, _x0, _y0, 80 * _gw, _top] call _fnc_place} forEach [5, 6];
        private _head = [0, 7 * _gh] select _a;
        [14, _x0, _y0 + _head, 80 * _gw, if (_a) then {(_top - _head) call _fnc_whole} else {_all}] call _fnc_place;
        (_display displayCtrl 68) ctrlShow (_shown && _a);
        {(_display displayCtrl _x) ctrlShow (_shown && _a && _b)} forEach [60, 61, 62, 63, 64, 65, 66, 67, 69, 70, 71];
        if !(_a && _b) exitWith {};
        private _y1 = _y0 + _top + 2 * _gh;
        private _h1 = _all - _top - 2 * _gh;
        {[_x, _x0, _y1, 80 * _gw, _h1] call _fnc_place} forEach [60, 70];
        [61, _x0, _y1, 80 * _gw, 7 * _gh] call _fnc_place;
        [62, _x0, _y1 + 7 * _gh, 39.5 * _gw, 6 * _gh] call _fnc_place;
        [63, _x0 + 40.5 * _gw, _y1 + 7 * _gh, 39.5 * _gw, 6 * _gh] call _fnc_place;
        private _h = (_h1 - 22 * _gh) call _fnc_whole;
        [64, _x0, _y1 + 13 * _gh, 39.5 * _gw, _h] call _fnc_place;
        [65, _x0 + 40.5 * _gw, _y1 + 13 * _gh, 39.5 * _gw, _h] call _fnc_place;
        {[_x, _x0 + (1 + _forEachIndex * 26.33) * _gw, _y1 + _h1 - 8 * _gh, 25.33 * _gw, 7 * _gh] call _fnc_place} forEach [66, 67, 69];
        [71, _x0 + 39.75 * _gw, _y1 + 7 * _gh, pixelW, _h1 - 16 * _gh] call _fnc_place;
    };
    case "fill": {
        private _crew = _record get "crew";
        _rows = [];
        {
            _x params ["_role", "_index", "_path", "_name"];
            private _i = _crew findIf {(_x select [1, 3]) isEqualTo [_role, _index, _path]};
            if (_i >= 0) then {_rows pushBack [_crew select _i, _name]};
        } forEach ([_s get "preview"] call axr_veh_fnc_seats);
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
        private _mine = _worn param [_marked, []];
        private _left = [];
        private _right = [];
        private _other = [];   // what a click on the right does: numbers of the rows that get a copy
        private _ticks = ["\a3\Ui_f\data\GUI\RscCommon\RscCheckBox\CheckBox_unchecked_ca.paa", "\a3\Ui_f\data\GUI\RscCommon\RscCheckBox\CheckBox_checked_ca.paa"];
        {
            private _uniform = ((_worn select _forEachIndex) param [3, []]) param [0, ""];
            private _picture = getText (configFile >> "CfgWeapons" >> _uniform >> "picture");
            _left pushBack [_x select 1, ["\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\Uniform_ca.paa", _picture] select (_picture != "")];
            if (_forEachIndex != _marked) then {
                _right pushBack [_x select 1, _ticks select ((_worn select _forEachIndex) isEqualTo _mine)];
                _other pushBack [_forEachIndex];
            };
        } forEach _rows;
        if (count _other > 1) then {
            _right = [[localize "STR_axr_veh_equip_everybody", _ticks select (_right findIf {(_x select 1) == (_ticks select 0)} < 0)]] + _right;
            _other = [flatten _other] + _other;
        };
        _s set ["equipTo", _other];
        private _was = _s get "filling";
        _s set ["filling", true];
        {
            _x params ["_list", "_new", "_tip"];
            // the same people: only the pictures, the list stays where it is scrolled to
            private _same = lbSize _list == count _new;
            {if (_same && {(_list lbText _forEachIndex) != (_x select 0)}) then {_same = false}} forEach _new;
            if (!_same) then {lbClear _list};
            {
                private _i = if (_same) then {_forEachIndex} else {_list lbAdd (_x select 0)};
                if ((_list lbPicture _i) != (_x select 1)) then {_list lbSetPicture [_i, _x select 1]};
                _list lbSetTooltip [_i, (_x select 0) + _tip];   // the name too: a long one is cut
            } forEach _new;
        } forEach [[_from, _left, endl + localize "STR_axr_veh_equip_tip"], [_to, _right, ""]];
        if (lbCurSel _from != _marked) then {_from lbSetCurSel _marked};
        if (lbCurSel _to != -1) then {_to lbSetCurSel -1};
        _s set ["filling", _was];
        private _some = _marked >= 0;
        private _head = _display displayCtrl 63;
        _head ctrlSetText (if (_some && {count _rows > 1}) then {format [localize "STR_axr_veh_equip_to", _rows select _marked select 1]} else {""});
        // long names get smaller
        private _size = pixelH * pixelGridNoUIScale * 1.25;
        _head ctrlSetFontHeight _size;
        private _wide = ctrlTextWidth _head;
        private _room = (ctrlPosition _head) select 2;
        if (_wide > _room) then {_head ctrlSetFontHeight (_size * ((_room / _wide) max 0.6))};
        {(_display displayCtrl _x) ctrlEnable _some} forEach [66, 67, 69];
    };
    case "from": {
        if (_s get "filling" || {_a < 0} || {_a >= count _rows}) exitWith {};
        _s set ["equipOf", _rows select _a select 0 select [1, 3]];
        // other people stand on the right now: from the top
        ["equip", ["fill"]] call axr_veh_fnc_later;
    };
    case "to": {
        if (_s get "filling" || {_a < 0} || {_marked < 0}) exitWith {};
        private _targets = (_s getOrDefault ["equipTo", []]) param [_a, []];
        // the engine goes to the top of a list without a selection (axr_veh_fnc_tick)
        _s set ["keepTo", [((ctrlScrollValues _to) select 0) max 0, 4]];
        private _names = [localize "STR_axr_veh_equip_everybody", _rows select (_targets param [0, 0]) select 1] select (count _targets == 1);
        ["pick", ["gearCopy", _rows select _marked select 0, _targets apply {_rows select _x select 0 select [1, 3]}]] call axr_veh_fnc_later;
        [format [localize "STR_axr_veh_equip_copied", _rows select _marked select 1, _names]] call axr_veh_fnc_message;
    };
    case "edit": {
        if (_marked >= 0) then {["pick", ["dress", _rows select _marked select 0]] call axr_veh_fnc_later};
    };
    case "one": {
        if (_marked >= 0) then {["pick", ["gearNone", [_rows select _marked select 0 select [1, 3]]]] call axr_veh_fnc_later};
    };
    case "all": {
        ["pick", ["gearNone", _rows apply {_x select 0 select [1, 3]}]] call axr_veh_fnc_later;
    };
};
