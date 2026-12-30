/*
 * axr_veh_fnc_sorts - sorting and direction of both lists. Follows the settings of the Arsenal: "remember the last sorting", "after a restart as
 * well", "own sorting per category" (axr_keepSort, axr_rememberSort, axr_sortPerTab), but has its own memory.
 * axr_veh_sorts (uiNamespace, profile): [[key, sorting, direction 1 / -1], ...]; key "L", "R" (paint, parts, crew), "C" (cargo), + tab
 * Arguments: 0: what <STRING>
 *   "load"                       when the window opens
 *   "save", state <HASHMAP>      when it closes
 *   "get", "left" / "right"      -> [sorting, direction]
 *   "fill", "left" / "right"     the fields above the list
 *   "left" / "right", [control, row]   the user picked
 */
params ["_what", "_arg"];
private _s = if (isNil "axr_veh_s") then {createHashMap} else {axr_veh_s};
private _fnc_key = {
    params ["_side"];
    private _tab = _s get (["tabR", "tabL"] select (_side == "left"));
    private _key = if (_side == "left") then {"L"} else {["R", "C"] select (_tab >= 4)};
    if (missionNamespace getVariable ["axr_sortPerTab", false]) then {_key = _key + str _tab};
    _key
};
private _fnc_list = {
    if (_this == "left") exitWith {["name", "mod", "faction", "speed", "armor", "seats", "fuel", "cargo", "pylons", "lift"]};
    if ((_s get "tabR") >= 4) exitWith {["name", "mod", "mass", "amount"]};
    ["order", "name"]
};
switch (_what) do {
    case "load": {
        private _stored = [];
        if (missionNamespace getVariable ["axr_keepSort", true]) then {
            _stored = uiNamespace getVariable "axr_veh_sorts";
            if (isNil "_stored") then {_stored = if (missionNamespace getVariable ["axr_rememberSort", false]) then {profileNamespace getVariable ["axr_veh_sorts", []]} else {[]}};
        };
        if !(_stored isEqualType []) then {_stored = []};
        private _map = createHashMap;
        {if (_x isEqualType [] && {_x isEqualTypeArray ["", "", 0]}) then {_map set [_x select 0, [_x select 1, [1, -1] select ((_x select 2) < 0)]]}} forEach _stored;
        _s set ["sorts", _map];
        ["fill", "left"] call axr_veh_fnc_sorts;
    };
    case "save": {
        private _map = _arg getOrDefault ["sorts", createHashMap];
        private _list = [];
        {_list pushBack [_x, _y select 0, _y select 1]} forEach _map;
        uiNamespace setVariable ["axr_veh_sorts", _list];
        if (missionNamespace getVariable ["axr_rememberSort", false]) then {profileNamespace setVariable ["axr_veh_sorts", _list]};
    };
    case "get": {
        private _names = _arg call _fnc_list;
        ((_s get "sorts") getOrDefault [[_arg] call _fnc_key, [_names select 0, 1]]) params ["_name", "_dir"];
        [[_names select 0, _name] select (_name in _names), _dir]
    };
    case "fill": {
        private _display = _s get "display";
        private _left = _arg == "left";
        private _combo = _display displayCtrl ([17, 16] select _left);
        private _direction = _display displayCtrl ([171, 161] select _left);
        private _was = _s get "filling";
        _s set ["filling", true];
        (["get", _arg] call axr_veh_fnc_sorts) params ["_name", "_dir"];
        lbClear _combo;
        {
            private _i = _combo lbAdd format [localize "STR_axr_veh_sortby", localize ("STR_axr_veh_sort_" + _x)];
            _combo lbSetData [_i, _x];
            if (_x == _name) then {_combo lbSetCurSel _i};
        } forEach (_arg call _fnc_list);
        lbClear _direction;
        {_direction lbAdd localize _x} forEach ["STR_axr_veh_ascending", "STR_axr_veh_descending"];
        _direction lbSetCurSel ([0, 1] select (_dir < 0));
        private _pylons = !_left && {(_s get "tabR") == 2};
        {_x ctrlEnable !_pylons} forEach [_combo, _direction];
        _s set ["filling", _was];
    };
    default {
        _arg params ["_ctrl", "_row"];
        if (isNil "axr_veh_s" || {_s get "filling"} || {_row < 0}) exitWith {};
        private _display = _s get "display";
        private _left = _what == "left";
        private _combo = _display displayCtrl ([17, 16] select _left);
        private _direction = _display displayCtrl ([171, 161] select _left);
        private _name = _combo lbData (lbCurSel _combo);
        private _dir = [1, -1] select (lbCurSel _direction == 1);
        // a new sorting by a number: the highest first, as ACE does it
        if (_ctrl == _combo) then {
            _dir = [1, -1] select !(_name in ["name", "mod", "faction", "order"]);
            private _was = _s get "filling";
            _s set ["filling", true];
            _direction lbSetCurSel ([0, 1] select (_dir < 0));
            _s set ["filling", _was];
        };
        (_s get "sorts") set [[_what] call _fnc_key, [_name, _dir]];
        [["fillRight", "fillLeft"] select _left] call axr_veh_fnc_later;
    };
};
