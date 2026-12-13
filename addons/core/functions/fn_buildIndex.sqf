/*
 * axr_fnc_buildIndex - reads every XtdGearInfos / XtdGearInfo entry exactly once and stores the lookup
 * index in uiNamespace (variable axr_index). Called at XEH preStart, and at preInit only if it is missing.
 *
 * Index (HashMap):
 *   "models"   HashMap "<root>/<lower-case model>" -> record
 *   "classSeq" HashMap root -> HashMap lower-case class -> sequence number (order of indexing)
 *   "seqRec"   Array   sequence number -> record
 *   "seqKey"   Array   sequence number -> tuple key of the class ("?" when it must be read from the config)
 *   "defects"  Array of [kind, root, model, detail] (capped), "stats" [models, classes, ms, defect count]
 * Record (HashMap):
 *   "key", "root", "name", "defined", "options" (names), "auto" false
 *   "intern"   per option: HashMap value string -> id (ids 0..n-1 = values[] in order, then values only classes carry)
 *   "strings"  per option: Array id -> value string
 *   "byTuple"  HashMap "<id>,<id>,..." -> class (last one wins, like Arsenal Extended's getVariations)
 *   "hidden"   same, classes with scopeHiddenArsenal >= 1 (they win over byTuple)
 *   "first"    per option: Array id -> first class in index order that has the value (weak match)
 *   "present"  per option: Array id -> true when a visible or hidden class has the value (buttons listed)
 *   "n"        number of classes indexed under the model, "u" those of them that make no button appear
 *
 * Return: the index <HASHMAP>
 */
private _t0 = diag_tickTime;
private _log = uiNamespace getVariable "axr_fnc_log";
private _validWeapon = uiNamespace getVariable "axr_fnc_validWeapon";

private _models = createHashMap;
private _classSeq = createHashMap;
private _seqRec = [];
private _seqKey = [];
private _defects = [];
private _defectCount = 0;
private _fnc_defect = {
    _defectCount = _defectCount + 1;
    if (count _defects < 2000) then {_defects pushBack _this};
};

private _fnc_record = {
    params ["_root", "_model"];
    private _key = _root + "/" + toLowerANSI _model;
    private _rec = _models get _key;
    if (isNil "_rec") then {
        private _cfg = configFile >> "XtdGearModels" >> _root >> _model;
        private _defined = isClass _cfg;
        private _options = (getArray (_cfg >> "options")) select {_x isEqualType ""};
        private _intern = [];
        private _strings = [];
        private _first = [];
        private _present = [];
        {
            private _values = (getArray (_cfg >> _x >> "values")) select {_x isEqualType ""};
            private _map = createHashMap;
            {_map set [_x, _forEachIndex, true]} forEach _values;
            _intern pushBack _map;
            _strings pushBack _values;
            _first pushBack [];
            _present pushBack [];
        } forEach _options;
        _rec = createHashMapFromArray [
            ["key", _key], ["root", _root], ["name", [_model, configName _cfg] select _defined], ["defined", _defined],
            ["auto", false], ["n", 0], ["u", 0], ["options", _options], ["intern", _intern], ["strings", _strings],
            ["byTuple", createHashMap], ["hidden", createHashMap], ["first", _first], ["present", _present]
        ];
        _models set [_key, _rec];
        if (!_defined) then {["model-undefined", _root, _model, ""] call _fnc_defect};
    };
    _rec
};

// _info: the class that holds the option values. _listed: reachable by exact / weak match.
// _counted: its values make buttons appear (visible in the Arsenal, or a hidden option).
private _fnc_add = {
    params ["_rec", "_cls", "_info", "_listed", "_hidden", "_counted", "_seqMap", ["_keyIsExact", true]];
    private _ids = [];
    private _intern = _rec get "intern";
    private _strings = _rec get "strings";
    private _first = _rec get "first";
    private _present = _rec get "present";
    {
        private _value = getText (_info >> _x);
        private _id = (_intern select _forEachIndex) get _value;
        if (isNil "_id") then {
            private _list = _strings select _forEachIndex;
            _id = count _list;
            _list pushBack _value;
            (_intern select _forEachIndex) set [_value, _id];
        };
        _ids pushBack _id;
        if (_listed) then {
            private _f = _first select _forEachIndex;
            if (_id >= count _f || {isNil {_f select _id}}) then {_f set [_id, _cls]};
        };
        if (_counted) then {
            private _p = _present select _forEachIndex;
            if (_id >= count _p || {isNil {_p select _id}}) then {_p set [_id, true]};
        };
    } forEach (_rec get "options");
    private _key = _ids joinString ",";
    if (_hidden) then {(_rec get "hidden") set [_key, _cls]};
    if (_listed) then {
        private _by = _rec get "byTuple";
        private _old = _by get _key;
        _by set [_key, _cls];
        if (!isNil "_old") then {
            // same values as an earlier class: only the last one is reachable (as in Arsenal Extended),
            // so the weak match must not lead to the earlier one either
            ["duplicate-values", _rec get "root", _rec get "name", format ["%1 (unreachable: %2)", _cls, _old]] call _fnc_defect;
            {
                private _f = _first select _forEachIndex;
                if ((_f select _x) isEqualTo _old) then {_f set [_x, _cls]};
            } forEach _ids;
        };
    };
    _rec set ["n", (_rec get "n") + 1];
    if (!_counted) then {_rec set ["u", (_rec get "u") + 1]};
    _seqMap set [toLowerANSI _cls, count _seqRec];
    _seqRec pushBack _rec;
    _seqKey pushBack (["?", _key] select _keyIsExact);
};

{
    private _root = _x;
    private _rootCfg = configFile >> _root;
    private _rootInfos = configFile >> "XtdGearInfos" >> _root;
    private _isWeapons = _root == "CfgWeapons";
    private _seqMap = createHashMap;
    _classSeq set [_root, _seqMap];
    private _lastModel = "";
    private _lastRec = createHashMap;

    // 1. classes that carry (or inherit) an XtdGearInfo
    {
        private _cls = configName _x;
        if (isText (_rootInfos >> _cls >> "model")) then {continue};   // the root entry decides (pass 2)
        if (getNumber (_x >> "axr_noGroup") == 1) then {continue};
        private _info = _x >> "XtdGearInfo";
        private _model = getText (_info >> "model");
        if (_model == "") then {continue};
        private _visible = getNumber (_x >> "scope") == 2
            && {!isNumber (_x >> "scopeArsenal") || {getNumber (_x >> "scopeArsenal") == 2}}
            && {!_isWeapons || {[_x] call _validWeapon}};
        private _hidden = getNumber (_x >> "scopeHiddenArsenal") >= 1;
        if (_model isNotEqualTo _lastModel) then {
            _lastModel = _model;
            _lastRec = [_root, _model] call _fnc_record;
        };
        // a class no Arsenal lists (base classes, scope below 2) still belongs to its model, as in Arsenal
        // Extended: known by name, but no click leads to it and it makes no button appear
        // a root entry without a model: Arsenal Extended reads the values of such a class from the root entry
        [_lastRec, _cls, _info, _visible, _hidden, _visible || _hidden, _seqMap, !isClass (_rootInfos >> _cls)] call _fnc_add;
    } forEach ("isText (_x >> 'XtdGearInfo' >> 'model')" configClasses _rootCfg);

    // 2. root XtdGearInfos entries (not filtered by scope, like Arsenal Extended)
    {
        private _model = getText (_x >> "model");
        if (_model == "") then {continue};
        private _class = _rootCfg >> configName _x;
        if (!isClass _class) then {
            ["missing-class", _root, _model, configName _x] call _fnc_defect;
            continue
        };
        if (getNumber (_class >> "axr_noGroup") == 1) then {continue};
        private _visible = getNumber (_class >> "scope") == 2
            && {!isNumber (_class >> "scopeArsenal") || {getNumber (_class >> "scopeArsenal") == 2}}
            && {!_isWeapons || {[_class] call _validWeapon}};
        private _hidden = getNumber (_class >> "scopeHiddenArsenal") >= 1;
        if (_model isNotEqualTo _lastModel) then {
            _lastModel = _model;
            _lastRec = [_root, _model] call _fnc_record;
        };
        [_lastRec, configName _class, _x, true, _hidden, _visible || _hidden, _seqMap] call _fnc_add;
    } forEach ("true" configClasses _rootInfos);
} forEach ["CfgWeapons", "CfgVehicles", "CfgGlasses"];

private _ms = round ((diag_tickTime - _t0) * 1000);
private _index = createHashMapFromArray [
    ["models", _models], ["classSeq", _classSeq], ["seqRec", _seqRec], ["seqKey", _seqKey], ["defects", _defects],
    ["stats", [count _models, count _seqRec, _ms, _defectCount]]
];
uiNamespace setVariable ["axr_index", _index];
[0, format ["index built: %1 models, %2 classes, %3 ms, %4 data defects (list: [] call axr_fnc_validate)",
    count _models, count _seqRec, _ms, _defectCount]] call _log;
_index
