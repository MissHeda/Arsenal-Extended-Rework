/*
 * axr_fnc_blocker - why a value cannot be picked right now, and the shortest way to it.
 *
 * Breadth-first search over clicks: from the current item, which other buttons of the panel have to be pressed, and
 * in which order, until the wanted value is free? Only buttons that are there and can be pressed at that moment
 * count, so every step it names works. One step costs one index lookup per button, whatever the size of the model;
 * the search stops after 6000 lookups (a jump to a near variant counts as many as it tries). Runs when the mouse
 * enters a greyed value (axr_fnc_uiHint), never in advance.
 *
 * Arguments: 0: side <STRING>  1: option index <NUMBER>, or for a texture option the values it requires:
 *            [[option index, value], ...] (the way then leads to an item that has all of them)  2: value <STRING>
 * Return: [kind <STRING>, data <ARRAY>, missing <BOOL>]
 *   "path"  data: ways of the same length, each [[option index, value, changes], ...] in click order (one click:
 *           all of them; more clicks: the clearest of up to 16 found). changes: [[option index, value], ...] the
 *           other options a jump to a near variant changes as well
 *   "apart" items with the value exist, but no way over single clicks was found.
 *           data: [proven <BOOL> false = search limit or depth reached, [[option index, value], ...] the options of the
 *           closest such item that differ]
 *   "none"  no item of this model has the value   "absent"  this (restricted) Arsenal has none
 *   texture option: "path", or "none" (no item reachable by clicks has all the values), or "limit" (search limit)
 *   missing: the item wanted exists, but not in this Arsenal
 */
params ["_side", "_opt", ["_value", ""]];
private _st = axr_ars get _side;
private _rec = _st get "rec";
if (isNil "_rec") exitWith {["none", [], false]};
private _allowed = _st get "allowed";
private _mode = _allowed param [0, 0];
private _options = _st get "options";
private _intern = _rec get "intern";
private _by = _rec get "byTuple";
private _hidden = _rec get "hidden";
private _start = +(_st get "ids");
private _goals = [];   // texture option: [[option index, id], ...] the item must have all of
if (_opt isEqualType []) then {
    {
        _x params ["_ri", "_rv"];
        // requires[] compares without case, as Arsenal Extended does
        private _id = if (_ri < 0 || {_ri >= count _intern}) then {-1} else {((_rec get "strings") select _ri) findIf {_x == _rv}};
        _goals pushBack [_ri, _id];
    } forEach _opt;
    _opt = -1;
};
if (_goals findIf {(_x select 1) < 0} >= 0) exitWith {["none", [], false]};
private _want = if (_opt < 0) then {-1} else {(_intern select _opt) getOrDefault [_value, -1]};
if (_opt >= 0 && {_want < 0}) exitWith {["none", [], false]};

private _fnc_ok = {   // as in axr_fnc_find
    if (_mode == 0) exitWith {true};
    if (_mode == 1) exitWith {!(_this in (_allowed select 1)) || {_this in (_allowed select 2)}};
    _this in (_allowed select 1)
};
private _fnc_exists = {   // _this: ids. Is there an item with exactly these values that the Arsenal hands out?
    private _key = _this joinString ",";
    private _c = _hidden getOrDefault [_key, ""];
    if (_c != "" && {_c call _fnc_ok}) exitWith {true};
    _c = _by getOrDefault [_key, ""];
    _c != "" && {_c call _fnc_ok}
};

private _missing = false;   // greyed all the same: refused by the Arsenal's content
if (_opt >= 0) then {
    private _probe = +_start;
    _probe set [_opt, _want];
    private _key = _probe joinString ",";
    _missing = _key in _by || {_key in _hidden};
};
// is a state (it exists, every state of the search does) the one wanted?
private _fnc_goal = if (_goals isEqualTo []) then {
    {
        private _goal = +_this;
        _goal set [_opt, _want];
        _goal call _fnc_exists
    }
} else {
    {
        private _state = _this;
        (_goals findIf {(_state select (_x select 0)) != (_x select 1)}) < 0
    }
};

// the buttons of the panel, options in panel order. Another value of the wanted option can be a step on the way
// (size S -> camo Y -> size M -> camo X); the wanted value itself is the goal
private _clicks = [];
{
    _x params ["", "_kind", "_oi", "", "_v"];
    if (_kind == 0) then {
        private _id = (_intern select _oi) getOrDefault [_v, -1];
        if (_id >= 0 && {_oi != _opt || {_id != _want}}) then {_clicks pushBack [_oi, _id, _v, (_options select _oi) select 6]};
    };
} forEach (_st get "cells");
// a jump (weak match of axr_fnc_find) tries every value of every other option
private _strings = _rec get "strings";
private _jumpCost = 0;
{_jumpCost = _jumpCost + count _x} forEach _strings;
_jumpCost = _jumpCost max 30;

private _left = 6000;
private _seen = createHashMapFromArray [[_start joinString ",", true]];
private _level = [[_start, []]];
private _ways = [];
private _exhausted = false;   // every state reachable by clicks was looked at: "no way" is proven
for "_depth" from 1 to 5 do {
    private _next = [];
    {
        // first the clicks that change one option only, then those of an alwaysSelectable option that jump to
        // another variant (Arsenal Extended's weak match) because the exact one does not exist
        private _jump = _x;
        {
            _x params ["_ids", "_path"];
            {
                // one click: every way; more: up to 16 ways of the same length, the clearest one is shown
                if (_left <= 0 || {_depth > 1 && {count _ways >= 16}}) exitWith {};
                _x params ["_oi", "_id", "_v", "_always"];
                if ((_ids select _oi) == _id || {_jump && {!_always}}) then {continue};
                private _to = +_ids;
                _to set [_oi, _id];
                _left = _left - 1;
                private _exact = _to call _fnc_exists;
                if (_jump) then {
                    if (_exact) exitWith {_to = []};
                    _left = _left - _jumpCost;
                    private _cls = ([_rec, _ids, _oi, _v, 2, _allowed] call axr_fnc_find) select 0;
                    _to = if (_cls == "") then {[]} else {([_rec, _cls] call axr_fnc_tupleOf) select 1};
                } else {
                    if (!_exact) then {_to = []};
                };
                if (_to isEqualTo []) then {continue};
                private _toKey = _to joinString ",";
                if (_toKey in _seen) then {continue};
                _seen set [_toKey, true];
                // a jump changes other options as well: the hint names them
                private _changes = [];
                if (_jump) then {
                    private _clicked = _oi;
                    {
                        if (_forEachIndex != _clicked && {_x >= 0} && {_x != (_ids select _forEachIndex)}) then {
                            _changes pushBack [_forEachIndex, (_strings select _forEachIndex) select _x];
                        };
                    } forEach _to;
                };
                private _way = _path + [[_oi, _v, _changes]];
                _left = _left - 1;
                if (_to call _fnc_goal) then {_ways pushBack _way} else {_next pushBack [_to, _way]};
            } forEach _clicks;
        } forEach _level;
        if (_ways isNotEqualTo []) exitWith {};
    } forEach [false, true];
    if (_ways isEqualTo [] && {_next isEqualTo []} && {_left > 0}) then {_exhausted = true};
    if (_ways isNotEqualTo [] || {_next isEqualTo []} || {_left <= 0}) exitWith {};
    _level = _next;
};
if (_ways isNotEqualTo []) exitWith {
    if (count (_ways select 0) > 1) then {
        // clearest of the ways found: no option set twice (in a row is one line of the hint, axr_fnc_uiHint), as few
        // jumps as possible
        private _best = [];
        private _bestScore = 1e9;
        {
            private _set = [];
            private _score = 0;
            {
                _x params ["_oi", "", "_changes"];
                if (_oi in _set) then {_score = _score + ([100, 30] select ((_set select (count _set - 1)) == _oi))};
                _set pushBack _oi;
                if (_changes isNotEqualTo []) then {_score = _score + 10 + count _changes};
            } forEach _x;
            if (_score < _bestScore) then {_bestScore = _score; _best = _x};
        } forEach _ways;
        _ways = [_best];
    };
    ["path", _ways, _missing]
};
if (_goals isNotEqualTo []) exitWith {[["limit", "none"] select _exhausted, [], false]};

// no way over single clicks: an item with the value, brought as close to the current one as possible
private _cls = ([_rec, _start, _opt, _value, 2, _allowed] call axr_fnc_find) select 0;
if (_cls == "") exitWith {
    private _known = ((_rec get "first") select _opt) param [_want, ""];
    [["none", "absent"] select (_mode != 0 && {_known != ""}), [], _missing]
};
private _near = ([_rec, _cls] call axr_fnc_tupleOf) select 1;
private _again = true;
while {_again} do {
    _again = false;
    {
        private _oi = _forEachIndex;
        if (_oi != _opt && {_x >= 0} && {(_near select _oi) != _x}) then {
            private _old = _near select _oi;
            _near set [_oi, _x];
            if (_near call _fnc_exists) then {_again = true} else {_near set [_oi, _old]};
        };
    } forEach _start;
};
private _differ = [];
{
    if (_forEachIndex != _opt && {_x != (_start select _forEachIndex)} && {_x >= 0}) then {
        _differ pushBack [_forEachIndex, (_strings select _forEachIndex) select _x];
    };
} forEach _near;
["apart", [_exhausted, _differ], _missing]
