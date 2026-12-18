/*
 * axr_fnc_uiHint - the mouse entered a value of an option panel: when the value is greyed, its tooltip says which
 * option blocks it and what to press. The description of the value stays on top. Computed once per state of the
 * panel (axr_fnc_uiRefresh resets it).
 *   axr_state 0: can be picked as it is   1: blocked   2: can be picked, but changes other options as well
 *   (alwaysSelectable)
 * Arguments: 0: control <CONTROL> (button of a value, cover of a text box)
 */
params [["_button", controlNull, [controlNull]]];
private _state = _button getVariable ["axr_state", 0];
if (_state == 0 || {_button getVariable ["axr_hinted", false]}) exitWith {};
(_button getVariable ["axr_cell", []]) params [["_side", ""], ["_kind", 0], ["_oi", 0], ["_value", ""]];
private _st = axr_ars get _side;
if (isNil "_st" || {isNil {_st get "rec"}}) exitWith {};
private _rec = _st get "rec";
private _options = _st get "options";
private _values = _st get "values";

private _fnc_option = {
    params ["_i"];
    private _option = _options select _i;
    [_option select 1, _option select 0] select ((_option select 1) == "")
};
// what the player can read about a value: label, else its description (picture-only values), else the config name
private _fnc_visible = {
    params ["_v"];
    private _text = _v select 1;
    if (_text == "") then {_text = _v select 4};
    private _end = _text find "\n";   // first line only
    if (_end > 0) then {_text = _text select [0, _end]};
    private _short = "";
    {
        if (count _short + count _x > 48) exitWith {_short = _short + " ..."};
        _short = [_short + " " + _x, _x] select (_short == "");
    } forEach (_text splitString " ");
    [_short, _v select 0] select (_short == "")
};
private _fnc_value = {
    params ["_i", "_name"];
    private _all = (_options select _i) select 4;
    private _at = _all findIf {(_x select 0) == _name};
    if (_at < 0) exitWith {_name};
    private _text = [_all select _at] call _fnc_visible;
    // two values that read the same: add the config name
    if ({([_x] call _fnc_visible) == _text} count _all > 1) then {_text = format ["%1 (%2)", _text, _name]};
    _text
};
private _fnc_pairs = {   // [[option index, value], ...] -> "Belt: On, Camo: Tan"
    private _out = [];
    {
        _x params ["_i", "_name"];
        if (_name != "") then {_out pushBack format ["%1: %2", [_i] call _fnc_option, [_i, _name] call _fnc_value]};
    } forEach _this;
    _out joinString ", "
};
private _fnc_now = {   // the values chosen now for these options
    private _seen = [];
    {_seen pushBackUnique (_x select 0)} forEach _this;
    (_seen apply {[_x, _values param [_x, ""]]}) call _fnc_pairs
};
private _fnc_set = {   // "Set Belt to On or Half"
    params ["_key", "_i", "_names"];
    private _more = count _names > 4;
    private _list = ((_names select [0, 4]) apply {[_i, _x] call _fnc_value}) joinString format [" %1 ", localize "STR_axr_hint_or"];
    if (_more) then {_list = _list + " ..."};
    format [localize _key, [_i] call _fnc_option, _list]
};
private _fnc_way = {   // numbered steps; a step that jumps to a near variant names what else it changes
    params ["_way"];
    // clicks on the same option one after the other are one line ("Gloves one after the other to A, B, C")
    private _runs = [];
    {
        _x params ["_i", "_name", ["_changes", []]];
        if (_runs isNotEqualTo [] && {((_runs select (count _runs - 1)) select 0) == _i}) then {
            private _run = _runs select (count _runs - 1);
            (_run select 1) pushBack _name;
            (_run select 2) append _changes;
        } else {
            _runs pushBack [_i, [_name], +_changes];
        };
    } forEach _way;
    {
        _x params ["_i", "_names", "_changes"];
        private _text = if (count _names == 1) then {
            ["STR_axr_hint_set", _i, _names] call _fnc_set
        } else {
            format [localize "STR_axr_hint_steps", [_i] call _fnc_option, (_names apply {[_i, _x] call _fnc_value}) joinString ", "]
        };
        private _line = format ["%1. %2", _forEachIndex + 1, _text];
        // what the jumps change as well: the last value per option
        private _also = [];
        {
            _x params ["_k", "_v"];
            if (_k != _i) then {
                private _at = _also findIf {(_x select 0) == _k};
                if (_at < 0) then {_also pushBack [_k, _v]} else {_also set [_at, [_k, _v]]};
            };
        } forEach _changes;
        if (_also isNotEqualTo []) then {
            private _text = (_also select [0, 2]) call _fnc_pairs;
            if (count _also > 2) then {_text = _text + ", ..."};
            _line = _line + " " + format [localize "STR_axr_hint_jump", _text];
        };
        _lines pushBack _line;
    } forEach _runs;
};
private _fnc_path = {   // the ways of axr_fnc_blocker: one click lists every choice, more clicks the steps
    params ["_data", "_withNow", "_skip"];
    if (count (_data select 0) == 1) then {
        // one click: all options that free the value, the values of one option in one line
        private _groups = [];
        {
            (_x select 0) params ["_i", "_name"];
            private _at = _groups findIf {(_x select 0) == _i};
            if (_at < 0) then {_groups pushBack [_i, [_name]]} else {((_groups select _at) select 1) pushBack _name};
        } forEach _data;
        _groups = _groups select [0, 3];
        private _now = _groups call _fnc_now;
        if (_withNow && {_now != ""}) then {_lines pushBack format [localize "STR_axr_hint_not", _now]};
        {
            _lines pushBack ([["STR_axr_hint_orfirst", "STR_axr_hint_first"] select (_forEachIndex == 0), _x select 0, _x select 1] call _fnc_set);
        } forEach _groups;
    } else {
        private _way = _data select 0;
        private _now = (_way select {(_x select 0) != _skip}) call _fnc_now;
        if (_withNow && {_now != ""}) then {_lines pushBack format [localize "STR_axr_hint_not", _now]};
        [_way] call _fnc_way;
    };
};

private _lines = [];
if (_state == 2) then {
    // the click is possible: name what else it changes
    private _cls = ([_rec, _st get "ids", _oi, _value, 2, _st get "allowed"] call axr_fnc_find) select 0;
    if (_cls != "") then {
        private _new = ([_rec, _cls] call axr_fnc_tupleOf) select 0;
        private _differ = [];
        {
            if (_forEachIndex != _oi && {_x != (_values param [_forEachIndex, ""])}) then {_differ pushBack [_forEachIndex, _x]};
        } forEach _new;
        private _text = _differ call _fnc_pairs;
        if (_text != "") then {_lines pushBack format [localize "STR_axr_hint_changes", _text]};
    };
} else {
    if (_kind == 1) then {
        // a texture option that needs certain values of the item (requires[])
        private _requires = ((_st get "textures") select _oi) select 7;
        private _need = _requires select {(_x select 0) < 0 || {(_values param [_x select 0, ""]) != (_x select 1)}};
        private _now = (_need select {(_x select 0) >= 0}) call _fnc_now;
        if (_now != "") then {_lines pushBack format [localize "STR_axr_hint_not", _now]};
        if (_requires findIf {(_x select 0) < 0} >= 0) exitWith {
            _lines pushBack localize "STR_axr_hint_never";   // the data names an option the item does not have
        };
        // a way to an item that has every value the texture needs (several requires[] at once)
        ([_side, _requires] call axr_fnc_blocker) params ["_found", "_data"];
        switch (_found) do {
            case "path": {[_data, false, -1] call _fnc_path};
            case "limit": {_lines pushBack format [localize "STR_axr_hint_req", _need call _fnc_pairs]};
            default {_lines pushBack format [localize "STR_axr_hint_together", _requires call _fnc_pairs]};
        };
    } else {
        ([_side, _oi, _value] call axr_fnc_blocker) params ["_found", "_data", "_missing"];
        if (_missing) then {_lines pushBack localize "STR_axr_hint_missing"};
        switch (_found) do {
            case "path": {[_data, !_missing, _oi] call _fnc_path};
            case "apart": {
                _data params ["_finished", "_differ"];
                private _text = (_differ select [0, 4]) call _fnc_pairs;
                if (count _differ > 4) then {_text = _text + ", ..."};
                if (_text != "") then {_lines pushBack format [localize "STR_axr_hint_only", _text]};
                if (_finished) then {_lines pushBack localize "STR_axr_hint_noway"};
            };
            case "absent": {_lines = [localize "STR_axr_hint_absent"]};
            default {_lines = [localize "STR_axr_hint_none"]};
        };
    };
};
_button setVariable ["axr_hinted", true];
if (_lines isEqualTo []) exitWith {};
private _desc = _button getVariable ["axr_desc", ""];
if (_desc != "") then {_lines = [_desc, " "] + _lines};
_button ctrlSetTooltip (_lines joinString "\n");
