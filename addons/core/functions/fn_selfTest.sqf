/*
 * axr_fnc_selfTest - checks the running mod and writes PASS / FAIL lines to the RPT.
 * Run it in a mission (debug console, local exec): [] call axr_fnc_selfTest
 * With the ACE Arsenal open it also checks the controls of the option panel.
 * The game freezes for a few seconds: test 3 reads all XtdGear classes again on purpose.
 *
 * 1 start-up      index present, no conflict with the original mod, ACE found
 * 2 public names  every function and variable Arsenal Extended offered exists
 * 3 index         for sampled models the index gives the same class as a brute-force search written like
 *                 Arsenal Extended's (hashmap keyed by the array of option values, last one wins), for
 *                 every option value of every sampled class
 * 4 speed         time per lookup
 * 5 panel         (Arsenal open) the controls of the left panel exist at Arsenal Extended's IDCs
 *
 * Arguments: 0: classes compared per model at most <NUMBER> (default 150)
 * Return: [passed, failed] <ARRAY>
 */
params [["_perModel", 150, [0]]];
private _passed = 0;
private _failed = 0;
private _fnc_result = {
    params ["_ok", "_name", ["_detail", ""]];
    if (_ok) then {_passed = _passed + 1} else {_failed = _failed + 1};
    [[2, 0] select _ok, format ["SELFTEST %1 %2 %3", ["FAIL", "PASS"] select _ok, _name, _detail]] call axr_fnc_log;
};

// 1
private _index = uiNamespace getVariable "axr_index";
[!isNil "_index", "1 index built", if (isNil "_index") then {""} else {str (_index get "stats")}] call _fnc_result;
[axr_conflict isEqualTo [], "1 original Arsenal Extended not loaded", str axr_conflict] call _fnc_result;
[axr_hasAce, "1 ACE Arsenal found"] call _fnc_result;
if (isNil "_index" || {!axr_active}) exitWith {[_passed, _failed]};

// 2
private _missing = [
    "aceax_gearinfo_fnc_getConfigModel", "aceax_gearinfo_fnc_getConfigOptions", "aceax_gearinfo_fnc_getModelOptions",
    "aceax_gearinfo_fnc_findConfig", "aceax_gearinfo_fnc_findConfigName", "aceax_gearinfo_fnc_findConfigByValue",
    "aceax_gearinfo_fnc_getVariations", "aceax_gearinfo_fnc_getModelConfigs", "aceax_gearinfo_fnc_isValidCfgWeapon",
    "aceax_gearinfo_fnc_filterConfigEntries", "aceax_gearinfo_fnc_getTextureOption", "aceax_gearinfo_fnc_setTextureOption",
    "aceax_gearinfo_fnc_getTextureOptions", "aceax_gearinfo_fnc_setTextureOptions", "aceax_gearinfo_fnc_applyTextureOption",
    "aceax_gearinfo_fnc_applyTextureOptions", "aceax_gearinfo_fnc_applyTextureOptionOnItem",
    "aceax_gearinfo_fnc_applyTextureOptionOnItemArray", "aceax_gearinfo_fnc_getUnitLoadout", "aceax_gearinfo_fnc_setUnitLoadout",
    "aceax_gearinfo_fnc_diag_detectErrors", "aceax_gearinfo_fnc_diag_fullReportExport",
    "aceax_arsenal_fnc_refreshCheckboxes", "aceax_arsenal_fnc_generateOptionsUI", "aceax_arsenal_fnc_toggleUI",
    "aceax_arsenal_fnc_leftPanelConfig", "aceax_arsenal_fnc_changeCurrentConfig", "aceax_arsenal_fnc_onValueButton",
    "aceax_arsenal_fnc_onTextChange", "aceax_arsenal_fnc_onSelChangedLeft", "aceax_arsenal_fnc_sortPanel",
    "aceax_arsenal_fnc_onLeftPanelFilled", "aceax_arsenal_fnc_filterVirtualItems", "aceax_arsenal_fnc_onArsenalClose",
    "aceax_ingame_fnc_aceSelfActions", "aceax_ingame_fnc_generateActions", "aceax_ingame_fnc_changeGear",
    "aceax_gearinfo", "aceax_arsenal", "aceax_ingame", "aceax_arsenal_currentModel", "aceax_arsenal_currentConfig",
    "aceax_arsenal_meta", "aceax_ingame_layout", "aceax_arsenal_idcToConfig", "aceax_arsenal_valuesIdc"
] select {isNil _x};
[_missing isEqualTo [], "2 public names of Arsenal Extended", str _missing] call _fnc_result;

// 3: brute force, one pass over the class tree
private _t0 = diag_tickTime;
private _oracle = createHashMap;   // model key -> [variations (values array -> class), hidden, sample [[class, values]]]
private _roots = ["CfgWeapons", "CfgVehicles", "CfgGlasses"];
{
    private _root = _x;
    private _rootCfg = configFile >> _root;
    private _rootInfos = configFile >> "XtdGearInfos" >> _root;
    private _fnc_take = {
        params ["_cls", "_info", "_model", "_listed", "_hidden"];
        private _key = _root + "/" + toLowerANSI _model;
        private _entry = _oracle getOrDefault [_key, [createHashMap, createHashMap, [], 0], true];
        private _values = (getArray (configFile >> "XtdGearModels" >> _root >> _model >> "options")) apply {getText (_info >> _x)};
        if (_hidden) then {(_entry select 1) set [_values, _cls]};
        if (_listed) then {(_entry select 0) set [_values, _cls]};
        _entry set [3, (_entry select 3) + 1];
        // every n-th class is compared, so the sample is spread over the model
        if (count (_entry select 2) < _perModel && {((_entry select 3) mod 37) == 1 || {(_entry select 3) <= 20}}) then {
            (_entry select 2) pushBack [_cls, _values];
        };
    };
    {
        private _cls = configName _x;
        if (isText (_rootInfos >> _cls >> "model") || {getNumber (_x >> "axr_noGroup") == 1}) then {continue};
        private _model = getText (_x >> "XtdGearInfo" >> "model");
        if (_model == "") then {continue};
        private _visible = getNumber (_x >> "scope") == 2
            && {!isNumber (_x >> "scopeArsenal") || {getNumber (_x >> "scopeArsenal") == 2}}
            && {_root != "CfgWeapons" || {[_x] call aceax_gearinfo_fnc_isValidCfgWeapon}};
        private _hidden = getNumber (_x >> "scopeHiddenArsenal") >= 1;
        if (_visible || _hidden) then {[_cls, _x >> "XtdGearInfo", _model, _visible, _hidden] call _fnc_take};
    } forEach ("isText (_x >> 'XtdGearInfo' >> 'model')" configClasses _rootCfg);
    {
        private _model = getText (_x >> "model");
        private _class = _rootCfg >> configName _x;
        if (_model == "" || {!isClass _class} || {getNumber (_class >> "axr_noGroup") == 1}) then {continue};
        [configName _class, _x, _model, true, getNumber (_class >> "scopeHiddenArsenal") >= 1] call _fnc_take;
    } forEach ("true" configClasses _rootInfos);
} forEach _roots;
private _scanMs = round ((diag_tickTime - _t0) * 1000);

private _compared = 0;
private _wrong = [];
private _noRecord = [];
{
    private _key = _x;
    _y params ["_variations", "_hidden", "_sample"];
    private _rec = axr_models get _key;
    if (isNil "_rec") then {_noRecord pushBack _key; continue};
    private _strings = _rec get "strings";
    {
        _x params ["_cls", "_values"];
        private _m = [_rec get "root", _cls] call axr_fnc_modelOf;
        if (axr_groupRx == "" && {isNil "_m" || {((_m select 0) get "key") isNotEqualTo _key}}) then {
            if (count _wrong < 20) then {_wrong pushBack [_key, _cls, "model"]};
            continue
        };
        ([_rec, _cls] call axr_fnc_tupleOf) params ["_mine", "_ids"];
        if (_mine isNotEqualTo _values) then {
            if (count _wrong < 20) then {_wrong pushBack [_key, _cls, "values"]};
            continue
        };
        {
            private _oi = _forEachIndex;
            {
                private _probe = +_values;
                _probe set [_oi, _x];
                private _expected = _hidden getOrDefault [_probe, ""];
                if (_expected == "") then {_expected = _variations getOrDefault [_probe, ""]};
                ([_rec, _ids, _oi, _x, 0, []] call axr_fnc_find) params ["_actual"];
                _compared = _compared + 1;
                if (_expected != _actual && {count _wrong < 20}) then {_wrong pushBack [_key, _cls, _oi, _x, _expected, _actual]};
            } forEach _x;
        } forEach _strings;
    } forEach _sample;
} forEach _oracle;
[_noRecord isEqualTo [], "3 every model with classes is indexed", str (_noRecord select [0, 10])] call _fnc_result;
[_wrong isEqualTo [], format ["3 index equals brute force (%1 lookups over %2 models, scan %3 ms)", _compared, count _oracle, _scanMs],
    str _wrong] call _fnc_result;

// 4
private _records = (values axr_models) select {count (_x get "byTuple") > 0};
if (_records isNotEqualTo []) then {
    private _big = _records select 0;
    {if (count (_x get "byTuple") > count (_big get "byTuple")) then {_big = _x}} forEach _records;
    private _cls = (values (_big get "byTuple")) select 0;
    ([_big, _cls] call axr_fnc_tupleOf) params ["_values", "_ids"];
    private _t1 = diag_tickTime;
    private _n = 0;
    for "_i" from 1 to 20 do {
        {
            private _oi = _forEachIndex;
            {[_big, _ids, _oi, _x, 1, []] call axr_fnc_find; _n = _n + 1} forEach _x;
        } forEach (_big get "strings");
    };
    private _ms = (diag_tickTime - _t1) * 1000;
    [true, format ["4 lookups: %1 ms for %2 lookups (%3 ms each) in the largest model %4 (%5 classes)",
        round _ms, _n, (round (_ms / (_n max 1) * 10000)) / 10000, _big get "key", count (_big get "byTuple")]] call _fnc_result;
};

// 5
private _display = axr_ars getOrDefault ["display", displayNull];
if (!isNull _display) then {
    private _left = axr_ars get "left";
    [!isNull (_display displayCtrl 9990000), "5 panel group 9990000 exists"] call _fnc_result;
    if (!isNil {_left get "rec"}) then {
        private _bad = (_left get "cells") select {
            _x params ["_base", "", "", "_vi"];
            if (_vi < 0) then {isNull (_display displayCtrl _base)} else {
                isNull (_display displayCtrl _base) || {isNull (_display displayCtrl (_base + 1))} || {isNull (_display displayCtrl (_base + 2))}
            }
        };
        [_bad isEqualTo [], format ["5 controls of %1 values exist (model %2)", count (_left get "cells"), aceax_arsenal_currentModel], str (_bad apply {_x select 0})] call _fnc_result;
        private _checked = (_left get "cells") select {(_x select 1) == 0 && {cbChecked (_x select 5)}};
        [count _checked > 0 || {(_left get "options") isEqualTo []}, format ["5 %1 values are checked for %2 options", count _checked, count (_left get "options")]] call _fnc_result;
    } else {
        [true, "5 no model selected in the left panel: select an item with options and run again"] call _fnc_result;
    };
} else {
    [true, "5 skipped: open the ACE Arsenal and run again for the panel checks"] call _fnc_result;
};

// 6: a stored layout that is missing or broken gives the default (or keeps what is valid), never an error
private _def = [1, [], [false, false], [-1, -1], [-1, -1]];
{
    _x params ["_in", "_want", "_name"];
    // the "nothing stored" case holds nil: [_in] with _in undefined would raise an error, so call without it
    private _got = if (isNil "_in") then {[] call axr_fnc_layoutClean} else {[_in] call axr_fnc_layoutClean};
    [_got isEqualTo _want, "6 layout " + _name, str _got] call _fnc_result;
} forEach [
    [nil, _def, "nothing stored"],
    ["text", _def, "not an array"],
    [[2, [], [true, true], [50, 50], [100, 100]], _def, "other version"],
    [[1, "x", 7, [1e40, "a"], [-5, 99999]], _def, "every part broken"],
    [[1, ["O:Rank", "o:rank", 5, "", "o:"], [true, 1], [50, 5], [120, 79]], [1, ["o:rank"], [true, false], [-1, -1], [-1, -1]], "valid parts kept"],
    [[1, [], [false, false], [-1, -1], [80, -1]], [1, [], [false, false], [-1, -1], [-1, -1]], "old width dropped"],
    [[1, [nil, "t:camo"], [nil, true], [nil, 40], [{}, 200]], [1, ["t:camo"], [false, true], [-1, -1], [-1, -1]], "empty entries"]
];
private _fin = [1, [], [false, false], [log 0, -1], [-1, -1]];
[([_fin] call axr_fnc_layoutClean) isEqualTo _def, "6 layout: infinite height"] call _fnc_result;

[[2, 0] select (_failed == 0), format ["SELFTEST done: %1 passed, %2 failed", _passed, _failed]] call axr_fnc_log;
systemChat format ["[AXR] self-test: %1 passed, %2 failed (details in the RPT)", _passed, _failed];
[_passed, _failed]
