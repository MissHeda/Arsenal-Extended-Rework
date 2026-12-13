/*
 * axr_fnc_find - the class reached from a tuple when one option is set to a value.
 *
 * Arguments:
 *   0: record <HASHMAP>
 *   1: ids of the current class <ARRAY> (axr_fnc_tupleOf select 1)
 *   2: option index <NUMBER>
 *   3: value <STRING>
 *   4: weak <NUMBER> 0: exact match only. 1: also say whether a weak match exists (cheap, for drawing).
 *      2: also find the weak match (closest variant, for a click).
 *   5: allowed <ARRAY> [] no restriction | [1, configItems <HASHMAP>, virtualItems <HASHMAP>, list <ARRAY>]
 *      a class the Arsenal could list but does not contain is refused | [2, set <HASHMAP>, list <ARRAY>]
 *      only classes in the set.
 * Return: [class <STRING> ("" none), exact <BOOL>]
 */
params ["_rec", "_ids", "_opt", "_value", ["_weak", 0], ["_allowed", []]];
private _mode = _allowed param [0, 0];
private _fnc_ok = {
    if (_mode == 0) exitWith {true};
    if (_mode == 1) exitWith {!(_this in (_allowed select 1)) || {_this in (_allowed select 2)}};
    _this in (_allowed select 1)
};
private _strings = _rec get "strings";
private _id = ((_rec get "intern") select _opt) getOrDefault [_value, -1];
private _probe = +_ids;
_probe set [_opt, _id];
private _key = _probe joinString ",";
private _by = _rec get "byTuple";
private _hit = (_rec get "hidden") getOrDefault [_key, ""];
if (_hit != "" && {_hit call _fnc_ok}) exitWith {[_hit, true]};
_hit = _by getOrDefault [_key, ""];
if (_hit != "" && {_hit call _fnc_ok}) exitWith {[_hit, true]};
if (_weak == 0) exitWith {["", false]};

private _found = "";
// closest variant: the wanted value and exactly one other option different
if (_weak == 2 && {_id >= 0}) then {
    {
        if (_forEachIndex != _opt) then {
            private _j = _forEachIndex;
            private _orig = _probe select _j;
            for "_k" from 0 to (count _x) - 1 do {
                _probe set [_j, _k];
                private _c = _by getOrDefault [_probe joinString ",", ""];
                if (_c != "" && {_c call _fnc_ok}) exitWith {_found = _c};
            };
            _probe set [_j, _orig];
        };
        if (_found != "") exitWith {};
    } forEach _strings;
};
if (_found != "") exitWith {[_found, false]};

// any class with that value; Arsenal Extended compares the value without case here
private _first = (_rec get "first") select _opt;
if (_id >= 0) then {
    private _c = _first param [_id, ""];
    if (_c != "" && {_c call _fnc_ok}) then {_found = _c};
};
if (_found == "") then {
    {
        if (_x == _value) then {
            private _c = _first param [_forEachIndex, ""];
            if (_c != "" && {_c call _fnc_ok}) then {_found = _c};
        };
        if (_found != "") exitWith {};
    } forEach (_strings select _opt);
};
// a restricted Arsenal: the first class may be missing while another one with the value is there.
// One pass over the allowed classes of the model finds the first reachable class per value; the result is
// kept for as long as the Arsenal is open with this content.
if (_found == "" && {_mode != 0}) then {
    private _list = _allowed param [[3, 2] select (_mode == 2), []];
    // one cache per kind of list: the right panel empties its own whenever its list is filled again
    private _cache = axr_ars getOrDefault ["firstA" + str _mode, createHashMap, true];
    private _cacheKey = format ["%1|%2|%3|%4", _rec get "key", _mode, count _list, _list param [0, ""]];
    private _firstA = _cache get _cacheKey;
    if (isNil "_firstA") then {
        _firstA = (_rec get "options") apply {[]};
        private _need = 0;
        {{if (!isNil "_x") then {_need = _need + 1}} forEach _x} forEach (_rec get "first");
        private _got = 0;
        private _auto = _rec get "auto";
        private _seqMap = axr_classSeq getOrDefault [_rec get "root", axr_emptyMap];
        {
            if (_got >= _need) exitWith {};
            private _c = _x;
            private _ids = [];
            if (_auto) then {
                _ids = ([_rec, _c] call axr_fnc_tupleOf) select 1;
            } else {
                // only a class a click can reach counts (not one that lost its values to a later class)
                private _seq = _seqMap get (toLowerANSI _c);
                if (!isNil "_seq") then {
                    private _k = axr_seqKey param [_seq, "?"];
                    if ((_by getOrDefault [_k, ""]) isEqualTo _c) then {_ids = (_k splitString ",") apply {parseNumber _x}};
                };
            };
            {
                private _f = _firstA select _forEachIndex;
                if (_x >= 0 && {(_f param [_x, ""]) == ""} && {((_rec get "first") select _forEachIndex) param [_x, ""] != ""}) then {
                    _f set [_x, _c];
                    _got = _got + 1;
                };
            } forEach _ids;
        } forEach _list;
        _cache set [_cacheKey, _firstA];
    };
    {
        if (_x == _value) then {
            private _c = (_firstA select _opt) param [_forEachIndex, ""];
            if (_c != "" && {_c call _fnc_ok}) then {_found = _c};
        };
        if (_found != "") exitWith {};
    } forEach (_strings select _opt);
};
[_found, false]
