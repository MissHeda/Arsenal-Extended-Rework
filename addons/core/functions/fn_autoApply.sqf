/*
 * axr_fnc_autoApply - builds the groups that come from no XtdGear data (mission start and whenever a setting
 * changes): first the whitelist "always group" (axr_fnc_groupList), then the auto-detected families with master switch,
 * blacklist "exclude from detection" and blacklist "never group".
 * Builds the records the lookups use; the raw families from preStart are not changed.
 */
// in one go, also when a script calls it: the open Arsenal must never read half of the groups
if (canSuspend) exitWith {isNil {call axr_fnc_autoApply}};
axr_groupRx = [missionNamespace getVariable ["axr_blacklistGroup", ""]] call axr_fnc_wild;
private _autoRx = [missionNamespace getVariable ["axr_blacklistAuto", ""]] call axr_fnc_wild;
private _stamp = format ["%1|%2|%3|%4", axr_enableAuto, axr_blacklistAuto, axr_blacklistGroup, axr_whitelistGroup];
if (axr_cacheStamp isEqualTo _stamp) exitWith {};   // CBA runs this once per setting at the start
if (axr_cacheStamp != "" && {axr_cacheStamp != _stamp}) then {
    // the collapsed lists of the old settings are not needed again (each one can hold a whole tab)
    private _cache = uiNamespace getVariable ["axr_collapseCache", createHashMap];
    {_cache deleteAt _x} forEach (keys _cache select {(_x select [(_x find "|") + 1]) != _stamp});
};
axr_cacheStamp = _stamp;
axr_autoActive = createHashMap;
axr_autoRecords = [];

private _variantLabel = localize "STR_axr_variant";
private _fnc_record = {
    params ["_root", "_key", "_label", "_members", "_forced"];
    private _intern = createHashMap;
    private _strings = [];
    private _byTuple = createHashMap;
    private _first = [];
    private _present = [];
    private _valueOf = createHashMap;
    private _classOf = createHashMap;
    private _values = [];
    {
        _x params ["_cls", "_token", "_tokenLabel", "_name"];
        _intern set [_token, _forEachIndex];
        _strings pushBack _token;
        _byTuple set [str _forEachIndex, _cls];
        _first pushBack _cls;
        _present pushBack true;
        _valueOf set [toLowerANSI _cls, _token];
        _classOf set [_token, _cls];
        _values pushBack [_token, _tokenLabel, "", "", "", [], "", 0, "", 2];
    } forEach _members;
    private _rec = createHashMapFromArray [
        ["key", _key], ["root", _root], ["name", _key], ["defined", false], ["auto", true], ["forced", _forced], ["n", count _members], ["label", _label],
        ["options", ["variant"]], ["intern", [_intern]], ["strings", [_strings]], ["byTuple", _byTuple],
        ["hidden", createHashMap], ["first", [_first]], ["present", [_present]],
        ["valueOf", _valueOf], ["classOf", _classOf], ["members", _members apply {_x select 0}],
        ["def:options", [["variant", _variantLabel, "", 0, _values, 1, false, [], false]]], ["def:textureoptions", []]
    ];
    axr_autoRecords pushBack _rec;
    {axr_autoActive set [_root + "/" + toLowerANSI (_x select 0), [_rec, _forEachIndex]]} forEach _members;
};

// the player's groups first, also with the auto-detection off: what they take is missing in the detected families
{(_x + [true]) call _fnc_record} forEach (call axr_fnc_groupList);
if (!axr_enableAuto) exitWith {};
private _anyForced = count axr_autoActive > 0;
{
    _x params ["_root", "_key", "_label", "_members"];
    if (_autoRx != "") then {_members = _members select {!((toLowerANSI (_x select 0)) regexMatch _autoRx)}};
    if (_anyForced) then {_members = _members select {!((_root + "/" + toLowerANSI (_x select 0)) in axr_autoActive)}};
    if (count _members < 2) then {continue};
    [_root, _key, _label, _members, false] call _fnc_record;
} forEach (uiNamespace getVariable ["axr_auto", []]);
