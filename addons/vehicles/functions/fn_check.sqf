/*
 * axr_veh_fnc_check - a record from outside (import, saved vehicles): takes only what fits, never trusts it.
 * Arguments: 0: record <HASHMAP> or <ARRAY> of [key, value]
 * Return: <HASHMAP> complete record, or an empty one: no vehicle that is loaded
 */
params [["_in", [], [[], createHashMap]]];
if (_in isEqualType []) then {
    _in = if (_in findIf {isNil "_x" || {!(_x isEqualType [])} || {count _x != 2} || {!((_x param [0, 0]) isEqualType "")}} < 0) then {createHashMapFromArray _in} else {createHashMap};
};
private _fnc_list = {private _v = _in getOrDefault [_this, []]; if (isNil "_v" || {!(_v isEqualType [])}) then {[]} else {_v select {!isNil "_x"}}};
private _fnc_path = {_this isEqualType [] && {_this findIf {isNil "_x" || {!(_x isEqualType 0)}} < 0}};
private _class = _in getOrDefault ["class", ""];
if (isNil "_class" || {!(_class isEqualType "")}) exitWith {createHashMap};
if !((toLowerANSI _class) in ((call axr_veh_fnc_index) get "row")) exitWith {createHashMap};
_class = configName (configFile >> "CfgVehicles" >> _class);
private _info = [_class] call axr_veh_fnc_info;
private _paint = _in getOrDefault ["paint", ""];
if (isNil "_paint" || {!(_paint isEqualType "")} || {(_info get "paints") findIf {(_x select 0) == _paint} < 0}) then {_paint = ""};
private _cargo = "cargo" call _fnc_list;
private _crew = ("crew" call _fnc_list) select {_x isEqualType [] && {_x isEqualTypeArray ["", "", 0, []]} && {(_x select 3) call _fnc_path} && {(_x select 0) isKindOf "CAManBase"}};
private _seats = _crew apply {_x select [1, 3]};
createHashMapFromArray [
    ["class", _class],
    ["paint", _paint],
    ["textures", ("textures" call _fnc_list) select {_x isEqualType ""}],
    ["parts", ("parts" call _fnc_list) select {_x isEqualType [] && {_x isEqualTypeArray ["", 0]}}],
    ["pylons", ("pylons" call _fnc_list) select {_x isEqualType [] && {_x isEqualTypeArray ["", [], 0]} && {(_x select 1) call _fnc_path}}],
    ["crew", _crew],
    ["gear", ("gear" call _fnc_list) select {
        _x isEqualType [] && {_x isEqualTypeArray [[], []]} && {(_x select 0) isEqualTypeArray ["", 0, []]} && {(_x select 0) in _seats} && {["valid", _x select 1] call axr_veh_fnc_gear}
    }],
    ["cargo", [0, 1, 2, 3] apply {
        private _kind = _cargo param [_x, []];
        private _classes = [];
        private _amounts = [];
        if (_kind isEqualType [] && {_kind isEqualTypeArray [[], []]}) then {
            {
                private _amount = (_kind select 1) param [_forEachIndex, 0];
                if (!isNil "_x" && {!isNil "_amount"} && {_x isEqualType ""} && {_amount isEqualType 0} && {finite _amount} && {_amount >= 1} && {!isNull ([_x] call axr_veh_fnc_cargo)}) then {
                    _classes pushBack _x;
                    _amounts pushBack (floor _amount min 9999);
                };
            } forEach (_kind select 0);
        };
        [_classes, _amounts]
    }]
]
