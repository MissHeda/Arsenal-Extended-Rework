/*
 * axr_fnc_groupList - the groups of the whitelist "always group" (setting axr_whitelistGroup).
 * One entry makes one group per list of the Arsenal (helmets and vests never share a row). An entry is a part of the
 * class name; with * or ? it has to match the whole name, as in the blacklists.
 * Who gets a class: XtdGear data of a mod, then the first entry of the whitelist that matches, then the
 * auto-detection. axr_noGroup and the blacklist "never group" keep a class out. An entry needs two free classes in a
 * list, otherwise it leaves the class to the next entry or to the auto-detection.
 * More than axr_groupMax classes are not grouped: every one is a button with a picture in the option panel.
 * Sets axr_groupNotes: [[entry, classes, fits], ...] entries that made no group (0 or 1) or were too broad (the count);
 * fits: false when no class at all matches, also none that a mod or an earlier entry has.
 * Return: Array of [root, key, label, [[class, token, token label, display name], ...]] like axr_auto
 */
axr_groupNotes = [];
axr_groupMax = 500;
private _entries = [];
private _known = createHashMap;
{
    if !(_known set [toLowerANSI _x, true]) then {_entries pushBack _x};   // the same entry twice counts once
} forEach ((missionNamespace getVariable ["axr_whitelistGroup", ""]) splitString ",; ");
if (_entries isEqualTo [] || {!hasInterface} || {axr_indexLazy}) exitWith {[]};
private _configItems = uiNamespace getVariable "ace_arsenal_configItems";
if (isNil "_configItems") exitWith {[]};

// the classes of every list that no XtdGear data covers, sorted by name: read once per game, only when needed
private _lists = uiNamespace getVariable "axr_groupable";
if (isNil "_lists") then {
    _lists = [];
    {
        _x params ["_virt", "_sub", "_root"];
        private _tab = _configItems getOrDefault [_virt, axr_emptyMap];
        if (_sub != -1) then {_tab = _tab getOrDefault [_sub, axr_emptyMap]};
        private _seqMap = axr_classSeq getOrDefault [_root, axr_emptyMap];
        private _classes = [];
        {
            private _lc = toLowerANSI _x;
            if (_lc in _seqMap) then {continue};
            private _cfg = configFile >> _root >> _x;
            if (!isClass _cfg || {getNumber (_cfg >> "axr_noGroup") == 1}) then {continue};
            _classes pushBack [_lc, _x];
        } forEach (keys _tab);
        _classes sort true;
        _lists pushBack [_root, _classes];
    } forEach (
        (axr_meta apply {[_x select 1, _x select 2, _x select 4]}) + [
            [1, 0, "CfgWeapons"], [1, 1, "CfgWeapons"], [1, 2, "CfgWeapons"], [1, 3, "CfgWeapons"],   // optics, rail, muzzle, bipod
            [2, -1, "CfgMagazines"], [15, -1, "CfgMagazines"], [16, -1, "CfgMagazines"],              // magazines, throwables, explosives
            [17, -1, "CfgWeapons"]                                                                    // miscellaneous
        ]
    );
    uiNamespace setVariable ["axr_groupable", _lists];
};

private _patterns = _entries apply {[_x, format ["*%1*", _x]] select (_x find "*" == -1 && {_x find "?" == -1})};
private _regexes = _patterns apply {[_x] call axr_fnc_wild};
private _any = [_patterns joinString ","] call axr_fnc_wild;
private _most = _entries apply {0};      // per entry: most free classes in one list
private _made = _entries apply {false};
private _families = [];
private _baseLabel = localize "STR_axr_tok_base";
{
    _x params ["_root", "_classes"];
    private _tab = _forEachIndex;
    private _free = _classes select {
        private _lc = _x select 0;
        _lc regexMatch _any && {axr_groupRx == "" || {!(_lc regexMatch axr_groupRx)}}
    };
    {
        if (count _free < 2) exitWith {};
        private _regex = _x;
        private _hits = _free select {(_x select 0) regexMatch _regex};
        private _count = count _hits;
        _most set [_forEachIndex, (_most select _forEachIndex) max _count];
        if (_count < 2 || {_count > axr_groupMax}) then {continue};
        _made set [_forEachIndex, true];
        _free = _free - _hits;

        private _names = _hits apply {getText (configFile >> _root >> (_x select 1) >> "displayName")};
        private _label = [_names] call axr_fnc_familyName;
        // the button says what the name has beyond the common part; the class name when that is not unique
        private _short = _names apply {
            private _text = _x;
            if (_label != "") then {
                forceUnicode 0;
                _text = _text select [count _label];
                forceUnicode -1;
                _text = trim _text;
                private _bracket = _text regexFind ["^\(([^()]+)\)$"];
                if (_bracket isNotEqualTo []) then {_text = ((_bracket select 0) select 1) select 0};
                if (_text == "") then {_text = _baseLabel};
            };
            _text
        };
        private _seen = createHashMap;
        {_seen set [_x, (_seen getOrDefault [_x, 0]) + 1]} forEach _short;
        private _members = [];
        {
            _x params ["_lc", "_cls"];
            private _text = _short select _forEachIndex;
            if (_text == "" || {(_seen get _text) > 1}) then {_text = _cls};
            _members pushBack [_cls, _lc, _text, _names select _forEachIndex];
        } forEach _hits;
        private _entry = _entries select _forEachIndex;
        if (_label == "") then {_label = _entry};
        // the classes are part of the key: texts and lists kept under it (catalogue search) never belong to another group
        _families pushBack [_root, format ["%1/+%2", _root, hashValue [_tab, _entry, _hits]], _label, _members];
    } forEach _regexes;
} forEach _lists;

{
    private _n = _most select _forEachIndex;
    if (_n > axr_groupMax || {!(_made select _forEachIndex)}) then {
        private _regex = _regexes select _forEachIndex;
        private _fits = _n > 0
            || {_lists findIf {(_x select 1) findIf {(_x select 0) regexMatch _regex} != -1} != -1}
            || {(values axr_classSeq) findIf {(keys _x) findIf {_x regexMatch _regex} != -1} != -1};
        axr_groupNotes pushBack [_x, _n, _fits];
        [1, format [["whitelist: ""%1"" makes no group, %2 free classes in a list (2 are needed)",
            "whitelist: ""%1"" is too broad, %2 classes in one list (%3 at most)"] select (_n > axr_groupMax), _x, _n, axr_groupMax]] call axr_fnc_log;
    };
} forEach _entries;
_families
