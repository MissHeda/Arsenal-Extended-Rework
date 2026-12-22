/*
 * axr_fnc_filterVirtual - one list row per model: replaces ace_arsenal_virtualItems by a copy in which the
 * ten gear tabs hold one class per model (ACE creates a row for every class it finds there).
 * Every other key of ACE's map is passed through untouched.
 *
 * A full Arsenal (a tab holds everything ACE's config scan found) is collapsed once per game session and
 * the result reused; a restricted one costs one lookup per whitelisted class.
 * Representative of a model: the worn class, else the last variant picked (profile), else the first class
 * in index order.
 *
 * Arguments: 0: warm-up <BOOL> true: only fill the cache for a full Arsenal (mission start, no Arsenal open)
 */
params [["_warm", false, [false]]];
if (!axr_hasAce) exitWith {};
private _cfgItems = uiNamespace getVariable "ace_arsenal_configItems";
if (isNil "_cfgItems") exitWith {};
private _initial = if (_warm) then {_cfgItems} else {missionNamespace getVariable "ace_arsenal_virtualItems"};
if (isNil "_initial" || {!(_initial isEqualType createHashMap)}) exitWith {};

private _cache = uiNamespace getVariable "axr_collapseCache";
if (isNil "_cache") then {
    _cache = createHashMap;
    uiNamespace setVariable ["axr_collapseCache", _cache];
};
private _t0 = diag_tickTime;
private _filtered = createHashMap;
private _weapons = createHashMap;
if (!_warm) then {
    {_filtered set [_x, _y]} forEach _initial;
    {_weapons set [_x, _y]} forEach (_initial getOrDefault [0, createHashMap]);
    _filtered set [0, _weapons];
};
private _last = profileNamespace getVariable ["axr_lastVariant", createHashMap];
if !(_last isEqualType createHashMap) then {_last = createHashMap};
private _empty = createHashMap;

{
    _x params ["_idc", "_virt", "_sub", "_cur", "_root"];
    private _source = _initial getOrDefault [_virt, _empty];
    private _cfgTab = _cfgItems getOrDefault [_virt, _empty];
    if (_sub != -1) then {
        _source = _source getOrDefault [_sub, _empty];
        _cfgTab = _cfgTab getOrDefault [_sub, _empty];
    };
    // ACE adds the worn class to the tab as "unique" (value true) when the Arsenal does not hold it
    private _wornUnique = "";
    if (!_warm) then {
        private _w = (missionNamespace getVariable ["ace_arsenal_currentItems", []]) param [_cur, ""];
        if (_w isEqualType "" && {_w != ""}) then {
            if (_cur in [0, 1, 2, 9]) then {_w = _w call ace_arsenal_fnc_baseWeapon};
            if (!isNil {_source get _w}) then {_wornUnique = _w};
        };
    };
    private _full = count _source > 0 && {(count _source) - ([0, 1] select (_wornUnique != "")) == count _cfgTab};
    private _cacheKey = format ["%1/%2|%3", _virt, _sub, axr_cacheStamp];
    private _collapsed = createHashMap;
    private _rep = createHashMap;       // model key -> class shown
    private _allowed = createHashMap;   // model key -> classes of the model in this Arsenal (restricted only)
    private _cached = _cache get (["", _cacheKey] select _full);
    if (isNil "_cached") then {
        private _best = createHashMap;
        private _seqMap = axr_classSeq getOrDefault [_root, _empty];
        private _plain = axr_groupRx == "";
        {
            private _m = if (_plain) then {
                private _seq = _seqMap get (toLowerANSI _x);
                if (isNil "_seq") then {axr_autoActive get (_root + "/" + toLowerANSI _x)} else {[axr_seqRec select _seq, _seq]}
            } else {
                [_root, _x, false] call axr_fnc_modelOf
            };
            // a model that offers no choice (undefined, or no options) would hide its other classes behind an empty
            // panel: each of its classes keeps its own row (auto families have the option "variant")
            if (!isNil "_m" && {((_m select 0) get "options") isEqualTo []}) then {_m = nil};
            if (isNil "_m") then {
                if (isNil "_y") then {_collapsed set [_x, nil]} else {_collapsed set [_x, _y]};
            } else {
                private _key = (_m select 0) get "key";
                if (!_full) then {(_allowed getOrDefault [_key, [], true]) pushBack _x};
                if ((_m select 1) < (_best getOrDefault [_key, 1e12])) then {
                    _best set [_key, _m select 1];
                    _rep set [_key, _x];
                };
            };
        } forEach _source;
        {
            private _value = _source get _y;
            if (isNil "_value") then {_collapsed set [_y, nil]} else {_collapsed set [_y, _value]};
        } forEach _rep;
        if (_full && {_wornUnique == ""}) then {_cache set [_cacheKey, [+_collapsed, +_rep]]};
    } else {
        _collapsed = +(_cached select 0);
        _rep = +(_cached select 1);
    };
    if (_warm) then {continue};

    private _fnc_show = {
        params ["_key", "_class"];
        private _old = _rep getOrDefault [_key, ""];
        if (_old != "" && {_old isNotEqualTo _class} && {_class in _source}) then {
            _collapsed deleteAt _old;
            private _value = _source get _class;
            if (isNil "_value") then {_collapsed set [_class, nil]} else {_collapsed set [_class, _value]};
            _rep set [_key, _class];
        };
    };
    if (axr_rememberVariant) then {
        {
            if (_y isEqualType "" && {_x in _rep}) then {[_x, _y] call _fnc_show};
        } forEach _last;
    };
    private _worn = (missionNamespace getVariable ["ace_arsenal_currentItems", []]) param [_cur, ""];
    if (_worn isEqualType "" && {_worn != ""}) then {
        if (_cur in [0, 1, 2, 9]) then {_worn = _worn call ace_arsenal_fnc_baseWeapon};
        private _m = [_root, _worn] call axr_fnc_modelOf;
        if (!isNil "_m") then {[(_m select 0) get "key", _worn] call _fnc_show};
    };

    // the worn class must keep a row, or ACE takes the item off
    if (_wornUnique != "" && {!(_wornUnique in _collapsed)}) then {_collapsed set [_wornUnique, true]};

    if (_sub == -1) then {_filtered set [_virt, _collapsed]} else {_weapons set [_sub, _collapsed]};
    axr_ars set ["tab" + str _idc, [_root, _cur, _source, _cfgTab, _collapsed, _rep, _allowed, _full]];
} forEach axr_meta;

if (_warm) exitWith {
    if (axr_debug) then {[0, format ["full Arsenal lists prepared in %1 ms", round ((diag_tickTime - _t0) * 1000)]] call axr_fnc_log};
};
axr_ars set ["fgen", (axr_ars getOrDefault ["fgen", 0]) + 1];   // panels built for the old content are rebuilt
axr_ars deleteAt "firstA1";
axr_ars deleteAt "firstA2";
axr_ars set ["initial", _initial];
axr_ars set ["filtered", _filtered];
ace_arsenal_virtualItems = _filtered;
aceax_arsenal_initialVirtualItems = _initial;
aceax_arsenal_filteredVirtualItems = _filtered;
if (axr_debug) then {[0, format ["Arsenal lists collapsed in %1 ms", round ((diag_tickTime - _t0) * 1000)]] call axr_fnc_log};
