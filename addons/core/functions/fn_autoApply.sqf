/*
 * axr_fnc_autoApply - applies the settings to the auto-detected families (mission start and whenever a
 * setting changes): master switch, blacklist "exclude from detection", blacklist "never group".
 * Builds the records the lookups use; the raw families from preStart are not changed.
 */
axr_groupRx = [missionNamespace getVariable ["axr_blacklistGroup", ""]] call axr_fnc_wild;
private _autoRx = [missionNamespace getVariable ["axr_blacklistAuto", ""]] call axr_fnc_wild;
private _stamp = format ["%1|%2|%3", axr_enableAuto, axr_blacklistAuto, axr_blacklistGroup];
if (axr_cacheStamp != "" && {axr_cacheStamp != _stamp}) then {
    // the collapsed lists of the old settings are not needed again (each one can hold a whole tab)
    private _cache = uiNamespace getVariable ["axr_collapseCache", createHashMap];
    {_cache deleteAt _x} forEach (keys _cache select {(_x select [(_x find "|") + 1]) != _stamp});
};
axr_cacheStamp = _stamp;
axr_autoActive = createHashMap;
axr_autoRecords = [];
if (!axr_enableAuto) exitWith {};

private _variantLabel = localize "STR_axr_variant";
{
    _x params ["_root", "_key", "_label", "_members"];
    if (_autoRx != "") then {_members = _members select {!((toLowerANSI (_x select 0)) regexMatch _autoRx)}};
    if (count _members < 2) then {continue};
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
        ["key", _key], ["root", _root], ["name", _key], ["defined", false], ["auto", true], ["n", count _members], ["label", _label],
        ["options", ["variant"]], ["intern", [_intern]], ["strings", [_strings]], ["byTuple", _byTuple],
        ["hidden", createHashMap], ["first", [_first]], ["present", [_present]],
        ["valueOf", _valueOf], ["classOf", _classOf], ["members", _members apply {_x select 0}],
        ["def:options", [["variant", _variantLabel, "", 0, _values, 1, false, [], false]]], ["def:textureoptions", []]
    ];
    axr_autoRecords pushBack _rec;
    {axr_autoActive set [_root + "/" + toLowerANSI (_x select 0), [_rec, _forEachIndex]]} forEach _members;
} forEach (uiNamespace getVariable ["axr_auto", []]);
