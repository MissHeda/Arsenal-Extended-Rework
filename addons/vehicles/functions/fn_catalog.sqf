/*
 * axr_veh_fnc_catalog - the catalogue of the vehicles (Mia 2027-01-02): the window of the Arsenal's catalogue (axr_fnc_catOpen, side "veh") with what it needs
 * to know about vehicles. A tile is a row of the left list, its versions are on the right. It always knows the vehicles of every kind: picking a mod
 * shows all that mod has, the row at the top narrows them to one kind.
 * Arguments: 0: what <STRING>  1: depends on it
 *   "open", mod key <STRING> ("" = the open category of every mod, "#" = the mod of the vehicle in the picture)
 *   "read"                        -> entries as axr_fnc_catRead has them
 *   "tabs"                        -> [[kind, name, picture, tooltip, there are any <BOOL>], ...], kind -1 = all
 *   "sorts"                       -> [[id, title], ...]
 *   "kind", kind <NUMBER>         a button of the row at the top
 *   "nav"                         which of them is lit, which have something of the mods shown
 *   "filter", indices <ARRAY>     -> those of the kind shown
 *   "take", class <STRING>        -> "" or why it does not work
 */
params ["_what", ["_arg", ""]];
if (isNil "axr_veh_s") exitWith {};
private _s = axr_veh_s;
private _display = _s get "display";
private _cat = axr_cat;
switch (_what) do {
    case "open": {
        if (_s getOrDefault ["away", false] || {_s get "hidden"} || {!isNull (_s getOrDefault ["loadoutsDisplay", displayNull])} || {isNull (_s get "preview")}) exitWith {};
        if (_arg == "#") then {_arg = (([typeOf (_s get "preview")] call axr_veh_fnc_info) get "mod") select 0};
        ["veh", false, _arg] call axr_fnc_catOpen;
    };
    case "read": {
        private _index = call axr_veh_fnc_index;
        private _filter = _s get "filter";
        private _class = typeOf (_s get "preview");
        private _start = (_s get "start") getOrDefault ["class", ""];
        private _logos = uiNamespace getVariable "axr_catLogos";
        if (isNil "_logos") then {
            _logos = createHashMap;
            uiNamespace setVariable ["axr_catLogos", _logos];
        };
        private _line = toString [10];
        private _entries = [];
        private _kinds = [];
        private _texts = [];
        {
            private _kind = _forEachIndex;
            {
                private _classes = [];
                {_classes append (((_index get "rows") get _x) select {_x == _start || {[_x, _filter] call axr_veh_fnc_allowed}})} forEach ((_index get "family") get _x);
                if (_classes isEqualTo []) then {continue};
                ([_classes, _class] call axr_veh_fnc_familyRow) params ["_shown", "_title"];
                private _info = [_shown] call axr_veh_fnc_info;
                (_info get "mod") params ["_key", "_mod", "_logo"];
                if !(_key in _logos) then {_logos set [_key, [_mod, _logo]]};
                _entries pushBack [
                    _shown, _title, [_shown] call axr_veh_fnc_photo, _key, _mod, count _classes > 1 && {([_shown] call axr_veh_fnc_versions) isNotEqualTo createHashMap},
                    [_title] call axr_fnc_sortName, "CfgVehicles", false, 0
                ];
                _kinds pushBack _kind;
                // names and classes of all versions, factions, mod
                private _words = createHashMap;
                {
                    private _one = [_x] call axr_veh_fnc_info;
                    {_words set [_x, true]} forEach [_x, _one get "name", _one get "faction"];
                } forEach _classes;
                _texts pushBack toLower (([_title, _mod] + keys _words) joinString _line);
            } forEach _x;
        } forEach (_index get "families");
        axr_ars set ["catDataveh", createHashMapFromArray [
            ["entries", _entries], ["orders", createHashMap], ["optRoot", ""], ["panel", -1], ["kinds", _kinds], ["texts", _texts], ["variants", _entries apply {""}]
        ]];
        _entries
    };
    case "tabs": {
        private _families = (call axr_veh_fnc_index) get "families";
        private _tabs = [[-1, localize "STR_axr_cat_all", "\axr_core\ui\list_ca.paa", localize "STR_axr_cat_all", true]];
        {
            private _button = _display displayCtrl (2000 + _forEachIndex);
            _tabs pushBack [_forEachIndex, ctrlTooltip _button, ctrlText _button, ctrlTooltip _button, _x isNotEqualTo []];
        } forEach _families;
        _tabs
    };
    case "sorts": {
        ["name", "mod", "faction", "speed", "armor", "seats", "fuel", "cargo", "pylons", "lift"] apply {[_x, format [localize "STR_axr_veh_sortby", localize ("STR_axr_veh_sort_" + _x)]]}
    };
    case "kind": {
        if (count _cat == 0) exitWith {};
        _cat set ["focus", diag_frameNo + 1];
        if (_arg == (_cat get "kind")) exitWith {};
        _cat set ["kind", _arg];
        ["note"] call axr_fnc_catOver;
        ["top"] call axr_fnc_catList;
    };
    case "nav": {
        private _kinds = (axr_ars get "catDataveh") get "kinds";
        private _mod = _cat get "mod";
        if (_mod isEqualType "") then {_mod = [[_mod], []] select (_mod == "")};
        private _there = createHashMap;
        {if (_mod isEqualTo [] || {(_x select 3) in _mod}) then {_there set [_kinds select _forEachIndex, true]}} forEach (_cat get "entries");
        private _now = _cat get "kind";
        {
            _x params ["_kind", "_hit", "_icon", "_name", "_line", "_plate"];
            private _on = _kind == _now;
            private _any = _kind < 0 || {_kind in _there};
            _hit ctrlEnable _any;
            {_x ctrlSetTextColor [1, 1, 1, [0.3, 1] select (_any || _on)]} forEach [_icon, _name];
            _line ctrlShow _on;
            _plate ctrlSetBackgroundColor ([[0.15, 0.15, 0.15, 1], [0.3, 0.3, 0.3, 1]] select _on);
        } forEach (_cat get "nav");
    };
    case "filter": {
        private _now = _cat get "kind";
        if (_now < 0) exitWith {_arg};
        private _kinds = (axr_ars get "catDataveh") get "kinds";
        _arg select {(_kinds select _x) == _now}
    };
    case "take": {
        if (_arg == typeOf (_s get "preview")) exitWith {""};
        private _why = if ((_s get "mode") == "mission" || {_arg == typeOf (_s get "target")}) then {""} else {[_s get "target", _arg] call axr_veh_fnc_loaded};
        if (_why != "") exitWith {_why};
        // the left list goes to its kind, and a search there must not hide it
        (_display displayCtrl 18) ctrlSetText "";
        ["pick", ["class", _arg]] call axr_veh_fnc_later;
        ["fillLeft", [(((call axr_veh_fnc_index) get "row") get toLowerANSI _arg) select 1]] call axr_veh_fnc_later;
        ""
    };
};
