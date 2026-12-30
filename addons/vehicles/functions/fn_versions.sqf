/*
 * axr_veh_fnc_versions - the versions of a vehicle for the panel below the left list, as a record the option panel knows (axr_fnc_uiShow). What is only another
 * paint is left out, that is in the list of paints.
 * Arguments: 0: class <STRING>
 * Return: <HASHMAP> record, "members" are the classes; empty when there are fewer than two
 */
params ["_class"];
private _s = axr_veh_s;
private _index = call axr_veh_fnc_index;
private _row = ((_index get "row") getOrDefault [toLowerANSI _class, [""]]) select 0;
private _family = (_index get "familyOf") getOrDefault [_row, ""];
if (_family == "") exitWith {createHashMap};
private _filter = _s get "filter";
private _start = (_s get "start") getOrDefault ["class", ""];
(_s getOrDefault ["versions", createHashMap, true]) getOrDefaultCall [_family + "|" + _class, {call {
    private _members = [];
    {
        private _allowed = ((_index get "rows") get _x) select {_x == _start || {_x == _class} || {[_x, _filter] call axr_veh_fnc_allowed}};
        private _kept = [[], [_class]] select (_class in _allowed);
        {
            private _one = _x;
            if (_one != _class && {_kept findIf {[_one, _x] call axr_veh_fnc_onlyPaint} < 0}) then {_kept pushBack _one};
        } forEach _allowed;
        _members append _kept;
    } forEach ((_index get "family") get _family);
    if (count _members < 2 || {count _members > 500}) exitWith {createHashMap};
    private _names = _members apply {([_x] call axr_veh_fnc_info) get "name"};
    private _label = [_names] call axr_fnc_familyName;
    private _base = localize "STR_axr_tok_base";
    // the button says what the name has beyond the common part, the faction when several are called the same, else the class
    private _short = [];
    {
        private _name = _x;
        private _text = _name;
        if (_label != "") then {
            forceUnicode 0;
            _text = _text select [count _label];
            forceUnicode -1;
            _text = trim _text;
            private _bracket = _text regexFind ["^\(([^()]+)\)$"];
            if (_bracket isNotEqualTo []) then {_text = ((_bracket select 0) select 1) select 0};
            if (_text == "") then {_text = _base};
        };
        if ({_x == _name} count _names > 1) then {
            private _faction = ([_members select _forEachIndex] call axr_veh_fnc_info) get "faction";
            _text = if (_text == _base) then {_faction} else {format ["%1, %2", _text, _faction]};
        };
        _short pushBack _text;
    } forEach _names;
    private _sorted = [];
    {
        private _text = _x;
        if ({_x == _text} count _short > 1 || {_text == ""}) then {_text = _members select _forEachIndex};
        // the plain one first
        _sorted pushBack [[1, 0] select (_text == _base), [_names select _forEachIndex] call axr_fnc_sortName, _members select _forEachIndex, _text];
    } forEach _short;
    _sorted sort true;
    private _intern = createHashMap;
    private _byTuple = createHashMap;
    private _valueOf = createHashMap;
    private _classOf = createHashMap;
    private _values = [];
    {
        _x params ["", "", "_one", "_text"];
        private _token = toLowerANSI _one;
        _intern set [_token, _forEachIndex];
        _byTuple set [str _forEachIndex, _one];
        _valueOf set [_token, _token];
        _classOf set [_token, _one];
        _values pushBack [_token, _text, "", "", "", [], "", 0, "", 2];
    } forEach _sorted;
    private _classes = _sorted apply {_x select 2};
    private _key = format ["axr_veh|%1|%2", _family, hashValue _classes];
    // as axr_fnc_autoApply makes them
    createHashMapFromArray [
        ["key", _key], ["root", "CfgVehicles"], ["name", _key], ["defined", false], ["auto", true], ["forced", false], ["n", count _classes],
        ["label", [_label, _names select 0] select (_label == "")],
        ["options", ["version"]], ["intern", [_intern]], ["strings", [_classes apply {toLowerANSI _x}]], ["byTuple", _byTuple],
        ["hidden", createHashMap], ["first", [_classes]], ["present", [_classes apply {true}]],
        ["valueOf", _valueOf], ["classOf", _classOf], ["members", _classes],
        ["def:options", [["version", localize "STR_axr_veh_variant", "", 0, _values, 1, false, [], false]]], ["def:textureoptions", []]
    ]
}}, true]
