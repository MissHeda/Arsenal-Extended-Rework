/*
 * axr_fnc_catFilter - which entries the catalogue shows, in which order. Order and search texts are worked out once per
 * list of axr_fnc_catRead; a change of tab or search text only walks through them.
 * The search is plain text: every word has to be in the name, class or mod name, or in the names and classes of the
 * variants grouped into the entry.
 * "Ascending" is what ACE's field calls so: Z to A. The order stays while amounts change, until the next catRead.
 * Arguments: 0: entries <ARRAY>  1: mod key <STRING> ("" = all)  2: search text <STRING>  3: only with options <BOOL>
 *            4: sort id <STRING> (axr_fnc_catSorts; unknown or "": order of the list)  5: ascending <BOOL>
 * Return: indices into the entries <ARRAY>
 */
params [["_entries", [], [[]]], ["_mod", "", [""]], ["_text", "", [""]], ["_onlyOptions", false, [false]], ["_sortName", "", [""]], ["_ascending", false, [false]]];
if (_entries isEqualTo []) exitWith {[]};
private _ars = axr_ars;
private _side = ["left", "right"] findIf {
    private _d = _ars get ("catData" + _x);
    !isNil "_d" && {(_d get "entries") isEqualRef _entries}
};
private _data = if (_side < 0) then {createHashMapFromArray [["orders", createHashMap]]} else {_ars get ("catData" + (["left", "right"] select _side))};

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
if (_mod != "") then {_hits = _hits select {((_entries select _x) select 3) isEqualTo _mod}};
if (_onlyOptions) then {_hits = _hits select {(_entries select _x) select 5}};
private _words = (toLower _text) splitString toString [9, 10, 13, 32];
if (_words isEqualTo []) exitWith {+_hits};

private _line = toString [10];
private _texts = _data get "texts";
if (isNil "_texts") then {
    _texts = _entries apply {toLower ((_x select 1) + _line + (_x select 0) + _line + (_x select 4))};
    _data set ["texts", _texts];
    // names of the variants: only looked up for an entry whose own text does not match (0 = not yet)
    _data set ["variants", _entries apply {["", 0] select (_side >= 0 && {_x select 5})}];
};
private _variants = _data get "variants";
private _fnc_variants = {
    private _root = _data get "optRoot";
    private _m = [_root, (_entries select _this) select 0, false] call axr_fnc_modelOf;
    if (isNil "_m") exitWith {""};
    private _rec = _m select 0;
    private _fnc_text = {
        private _names = uiNamespace getVariable "axr_nameCache";   // shared with axr_fnc_searchVariants
        if (isNil "_names") then {
            _names = createHashMap;
            uiNamespace setVariable ["axr_nameCache", _names];
        };
        private _parts = createHashMap;   // many variants share a name
        {
            private _cls = _x;
            _parts set [_cls, true];
            _parts set [_names getOrDefaultCall [_root + _cls, {getText (configFile >> _root >> _cls >> "displayName")}, true], true];
        } forEach _this;
        toLower ((keys _parts) joinString _line)
    };
    if (_side == 1) exitWith {
        ((((_ars get "right") getOrDefault ["attAllowed", axr_emptyMap]) getOrDefault [_rec get "key", [0, []]]) select 1) call _fnc_text
    };
    private _tab = _ars get ("tab" + str (_data get "panel"));
    if (isNil "_tab") exitWith {""};
    private _source = _tab select 2;
    private _classes = {(values (_rec get "byTuple")) select {_x in _source}};
    if !(_tab select 7) exitWith {(call _classes) call _fnc_text};
    // a full Arsenal always holds the same variants: kept for the game
    private _kept = uiNamespace getVariable "axr_catVariants";
    if (isNil "_kept") then {
        _kept = createHashMap;
        uiNamespace setVariable ["axr_catVariants", _kept];
    };
    _kept getOrDefaultCall [format ["%1|%2", _rec get "key", axr_cacheStamp], {(call _classes) call _fnc_text}, true]
};
{
    private _word = _x;
    _hits = _hits select {
        _word in (_texts select _x) || {
            private _more = _variants select _x;
            if (_more isEqualTo 0) then {
                _more = _x call _fnc_variants;
                _variants set [_x, _more];
            };
            _word in _more
        }
    };
} forEach _words;
_hits
