/*
 * axr_fnc_catFilter - which entries the catalogue shows, in which order. Order and search texts are worked out once per
 * list of axr_fnc_catRead; a change of tab or search text only walks through them.
 * The search is plain text: every word has to be in the name, class or mod name, or in the names and classes of the
 * variants grouped into the entry.
 * "Ascending" is what ACE's field calls so: Z to A. The order stays while amounts change, until the next catRead.
 * Arguments: 0: entries <ARRAY>  1: mod key <STRING> ("" = all) or several keys <ARRAY>  2: search text <STRING>  3: only with options <BOOL>
 *            4: sort id <STRING> (axr_fnc_catSorts; unknown or "": order of the list)  5: ascending <BOOL>
 *            6: read the names of all variants now <BOOL> (default true). false: search what is read so far
 *            7: classes shown with several keys although their mod is not among them <HASHMAP> lower-case class names; when it is
 *               not empty also what belongs to no mod, as the Arsenal's list with the checklist's filter
 * Return: indices into the entries <ARRAY>
 */
params [["_entries", [], [[]]], ["_mod", "", ["", []]], ["_text", "", [""]], ["_onlyOptions", false, [false]], ["_sortName", "", [""]], ["_ascending", false, [false]],
    ["_wait", true, [false]], ["_kept", axr_emptyMap, [axr_emptyMap]]];
if (_entries isEqualTo []) exitWith {[]};
private _ars = axr_ars;
private _side = ["left", "right", "veh"] findIf {
    private _d = _ars get ("catData" + _x);
    !isNil "_d" && {(_d get "entries") isEqualRef _entries}
};
private _data = if (_side < 0) then {createHashMapFromArray [["orders", createHashMap]]} else {_ars get ("catData" + (["left", "right", "veh"] select _side))};

// ----- order -----
private _orders = _data get "orders";
private _orderKey = format ["%1|%2", _sortName, _ascending];
private _order = _orders get _orderKey;
if (isNil "_order") then {
    private _sort = [];
    if (_sortName != "") then {
        {
            {
                private _i = _x findIf {(_x param [0, ""]) isEqualTo _sortName};
                if (_i >= 0) exitWith {_sort = _x select _i};
            } forEach (missionNamespace getVariable [_x, []]);
        } forEach ["ace_arsenal_sortListLeftPanel", "ace_arsenal_sortListRightPanel"];
    };
    _order = [];
    if (_side == 2) exitWith {
        private _place = ["speed", "armor", "seats", "fuel", "cargo", "pylons", "lift"] find _sortName;
        private _rows = [];
        {
            _x params ["_item", "", "", "_key", "_modName", "", "_natural"];
            private _value = switch (true) do {
                case (_place >= 0): {([1, -1] select _ascending) * ((([_item] call axr_veh_fnc_info) get "values") select _place)};
                case (_sortName == "mod"): {["", toLower _modName] select (_key != "#vanilla")};
                case (_sortName == "faction"): {toLower (([_item] call axr_veh_fnc_info) get "faction")};
                default {""};
            };
            _rows pushBack [_value, _natural, _forEachIndex];
        } forEach _entries;
        _rows sort (_place >= 0 || {!_ascending});   // equal values always by name from A on
        _order append (_rows apply {_x select 2});
        _orders set [_orderKey, _order];
    };
    if (_sort isEqualTo []) then {
        {_order pushBack _forEachIndex} forEach _entries;
    } else {
        private _statement = _sort select 2;
        private _byName = (_sortName select [0, 18]) == "ACE_alphabetically";
        // ACE's own store of sort values, same keys. _sortName, _item, _quantity: names its sorts may look at
        private _cache = uiNamespace getVariable ["ace_arsenal_sortCache", createHashMap];
        private _faces = missionNamespace getVariable ["ace_arsenal_faceCache", axr_emptyMap];
        private _filler = toString [1];
        private _rows = [];
        {
            _x params ["_item", "", "", "", "", "", "_natural", "_root", "", "_quantity"];
            if (_item == "") then {
                _order pushBack _forEachIndex;   // "Empty" stays at the top
                continue;
            };
            private _value = "";
            if (!_byName) then {
                _value = _cache getOrDefaultCall [format ["%1_%2_%3", _sortName, _item, _quantity], {
                    private _cfg = configNull;
                    switch (_root) do {
                        case "": {};
                        case "CfgFaces": {_cfg = configFile >> _root >> ((_faces getOrDefault [_item, []]) param [2, "Man_A3"]) >> _item};
                        case "CfgUnitInsignia": {
                            _cfg = missionConfigFile >> _root >> _item;
                            if (isNull _cfg) then {_cfg = campaignConfigFile >> _root >> _item};
                            if (isNull _cfg) then {_cfg = configFile >> _root >> _item};
                        };
                        default {_cfg = configFile >> _root >> _item};
                    };
                    if (isNull _cfg) then {_cfg = _item call CBA_fnc_getItemConfig};
                    private _result = [_cfg, _item, _quantity] call _statement;
                    if (_result isEqualType 0) then {_result = [_result, 8, 2] call CBA_fnc_formatNumber};
                    [_result, "_"] select (_result isEqualTo "")
                }, true];
                if !(_value isEqualType "") then {_value = str _value};
            };
            _rows pushBack [toLowerANSI _value + _filler + _natural + _filler + toLowerANSI _item, _forEachIndex];
        } forEach _entries;
        _rows sort !_ascending;
        _order append (_rows apply {_x select 1});
    };
    _orders set [_orderKey, _order];
};

// ----- filters -----
private _hits = _order;
if (_mod isEqualType []) then {
    private _listed = count _kept > 0;
    _hits = _hits select {
        (_entries select _x) params ["_cls", "", "", "_key"];
        _key in _mod || {_listed && {_key == "" || {(toLowerANSI _cls) in _kept}}}
    };
} else {
    if (_mod != "") then {_hits = _hits select {((_entries select _x) select 3) isEqualTo _mod}};
};
if (_onlyOptions) then {_hits = _hits select {(_entries select _x) select 5}};
private _words = (toLower _text) splitString toString [9, 10, 13, 32];
if (_words isEqualTo []) exitWith {+_hits};

private _line = toString [10];
private _texts = _data get "texts";
if (isNil "_texts") then {
    _texts = _entries apply {toLower ((_x select 1) + _line + (_x select 0) + _line + (_x select 4))};
    _data set ["texts", _texts];
    // names of the variants: axr_fnc_catNames fills them in, "next" is the first entry it has not looked at
    _data set ["variants", _entries apply {""}];
    if (_side >= 0) then {_data set ["next", 0]};
};
if (_wait && {_side >= 0}) then {[["left", "right", "veh"] select _side] call axr_fnc_catNames};
private _variants = _data get "variants";
{
    private _word = _x;
    _hits = _hits select {_word in (_texts select _x) || {_word in (_variants select _x)}};
} forEach _words;
_hits
