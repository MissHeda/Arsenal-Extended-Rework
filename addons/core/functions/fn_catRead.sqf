/*
 * axr_fnc_catRead - the items of the open category for the catalogue, read from ACE's own list of that side (after our
 * grouping, sorting and the mod checklist). A text in ACE's search bar is taken out first (axr_fnc_catSearch).
 * What does not change during a game (picture, mod, sort key) is kept in uiNamespace, so only the first look at an item
 * reads the config.
 * axr_fnc_catTake keeps "greyed" and "amount" of the last array returned here up to date in place.
 * Arguments: 0: side <STRING> "left" / "right"
 * Return: [[class, name, picture, mod key, mod name, has options <BOOL>, natural sort key, config root, greyed <BOOL>,
 *   amount <NUMBER>], ...], "Empty" first with class "". The config root is a name ("CfgWeapons"); faces stand below
 *   CfgFaces >> <type> and insignia can stand in the mission, "" = config not found.
 */
params [["_side", "left", [""]]];
private _ars = axr_ars;
private _display = _ars getOrDefault ["display", displayNull];
if (isNull _display || {!axr_active}) exitWith {[]};
private _isRight = _side == "right";
private _left = missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1];
private _panel = if (_isRight) then {missionNamespace getVariable ["ace_arsenal_currentRightPanel", -1]} else {_left};
if (_panel < 0) exitWith {[]};
// the right list belongs to a weapon, binoculars or a container that is worn, else it shows old rows
if (_isRight && {!(_left in [2002, 2004, 2006, 2010, 2012, 2014, 2020]) || {(["left", true] call axr_fnc_catCurrent) == ""}}) exitWith {[]};
private _table = _isRight && {_left in [2010, 2012, 2014]};
[_side] call axr_fnc_catSearch;
if (_table && {axr_sortDirty select 1}) then {
    // the contents are sorted a frame after the fill (axr_fnc_sortFix): now
    axr_sortDirty set [1, false];
    [1] call axr_fnc_sortNow;
};
private _list = _display displayCtrl (if (_table) then {15} else {[13, 14] select _isRight});

private _kind = if (_isRight) then {
    switch (true) do {
        case (_panel in [3002, 3004, 30, 32, 34, 36]): {"CfgMagazines"};
        case (_panel in [22, 24, 26, 28]): {"CfgWeapons"};
        default {"misc"};   // miscellaneous and tabs of other mods: items, goggles, backpacks, magazines
    }
} else {
    switch (_panel) do {
        case 2014: {"CfgVehicles"};
        case 2016: {"CfgGlasses"};
        case 2033: {"CfgFaces"};
        case 2035: {"CfgVoice"};
        case 2037: {"CfgUnitInsignia"};
        default {"CfgWeapons"};
    }
};
private _all = uiNamespace getVariable "axr_catRows";
if (isNil "_all") then {
    _all = createHashMap;
    uiNamespace setVariable ["axr_catRows", _all];
    uiNamespace setVariable ["axr_catLogos", createHashMap];
};
private _logos = uiNamespace getVariable "axr_catLogos";
// insignia of a mission can carry the name of another one: not kept
private _rows = if (_kind == "CfgUnitInsignia") then {createHashMap} else {_all getOrDefault [_kind, createHashMap, true]};

// [name, picture, mod key, mod name, natural sort key, config root] of row _i, class _cls
private _fnc_look = {
    private _name = if (_table) then {_list lnbText [_i, 1]} else {_list lbText _i};
    private _root = _kind;
    private _entry = "picture";
    private _cfg = configNull;
    private _own = false;   // from the mission or campaign: belongs to no mod
    switch (_kind) do {
        case "misc": {
            private _roots = ["CfgWeapons", "CfgMagazines", "CfgGlasses", "CfgVehicles"];
            private _r = _roots findIf {isClass (configFile >> _x >> _cls)};
            _root = if (_r < 0) then {""} else {_roots select _r};
            if (_r >= 0) then {_cfg = configFile >> _root >> _cls};
        };
        case "CfgFaces": {
            private _face = (missionNamespace getVariable ["ace_arsenal_faceCache", axr_emptyMap]) getOrDefault [_cls, []];
            _cfg = configFile >> "CfgFaces" >> (_face param [2, "Man_A3"]) >> _cls;
            _entry = "";
        };
        case "CfgVoice": {
            _cfg = configFile >> "CfgVoice" >> _cls;
            _entry = "icon";
        };
        case "CfgUnitInsignia": {
            private _from = (missionNamespace getVariable ["ace_arsenal_insigniaCache", axr_emptyMap]) get _cls;
            if (isNil "_from" || {!(_from isEqualType 0)}) then {_from = 0};
            _own = _from > 0;
            _cfg = ([configFile, campaignConfigFile, missionConfigFile] select _from) >> "CfgUnitInsignia" >> _cls;
            _entry = "texture";
        };
        default {_cfg = configFile >> _kind >> _cls};
    };
    private _mod = ["", "", ""];
    if (!_own) then {
        _mod = if (!isNil "axr_cl_fnc_configMod") then {[_cfg] call axr_cl_fnc_configMod} else {
            // without the checklist addon: the first mod that defines the class
            private _official = uiNamespace getVariable "axr_catOfficial";
            if (isNil "_official") then {
                _official = ["", "a3"];
                {
                    _x params ["", ["_dir", ""], ["_default", false]];
                    if (_default isEqualTo true && {!((toLowerANSI _dir) in ["gm", "vn", "ws", "csla", "spe", "rf", "ef"])}) then {_official pushBack toLowerANSI _dir};
                } forEach getLoadedModsInfo;
                uiNamespace setVariable ["axr_catOfficial", _official];
            };
            private _dir = (configSourceModList _cfg) param [0, ""];
            if ((toLowerANSI _dir) in _official) then {["#vanilla", "Arma 3", ""]} else {
                (modParams [_dir, ["name", "logoSmall", "logo"]]) params [["_modName", ""], ["_small", ""], ["_big", ""]];
                [toLowerANSI _dir, [_modName, _dir] select (_modName == ""), [_small, _big] select (_small == "")]
            }
        };
        if (isNil "_mod" || {!(_mod isEqualTypeArray ["", "", ""])}) then {_mod = ["#vanilla", "Arma 3", ""]};
        if !((_mod select 0) in _logos) then {_logos set [_mod select 0, [_mod select 1, _mod select 2]]};
    };
    private _row = [_name, if (_entry == "") then {""} else {getText (_cfg >> _entry)}, _mod select 0, _mod select 1, [_name] call axr_fnc_sortName, _root];
    _rows set [_cls, _row];
    _row
};

private _st = _ars getOrDefault ["right", axr_emptyMap];
private _optRoot = "";
if (_isRight) then {
    if ((_st getOrDefault ["mode", ""]) != "") then {_optRoot = _st getOrDefault ["root", ""]};
} else {
    private _tab = _ars get ("tab" + str _left);
    if (axr_enableArsenal && {!isNil "_tab"}) then {_optRoot = _tab select 0};
};
private _entries = [];
private _empty = [];
for "_i" from 0 to (if (_table) then {(lnbSize _list) select 0} else {lbSize _list}) - 1 do {
    if (!_table && {(_list lbValue _i) == -1}) then {
        if (_empty isEqualTo []) then {_empty = [["", trim (_list lbText _i), "", "", "", false, "", "", false, 0]]};
        continue;
    };
    private _cls = if (_table) then {_list lnbData [_i, 0]} else {_list lbData _i};
    if (_cls == "") then {continue};
    private _row = _rows get _cls;
    if (isNil "_row") then {_row = call _fnc_look};
    _row params ["_name", "_picture", "_modKey", "_modName", "_natural", "_root"];
    _entries pushBack [
        _cls, _name, _picture, _modKey, _modName, _optRoot != "" && {[_isRight, _optRoot, _cls] call axr_fnc_hasOptions}, _natural, _root,
        _table && {((_list lnbColor [_i, 1]) param [3, 1]) < 0.5},
        if (_table) then {parseNumber (_list lnbText [_i, 2])} else {0}
    ];
};
if (_empty isNotEqualTo []) then {_entries = _empty + _entries};
// what axr_fnc_catFilter works out once per list
_ars set ["catData" + _side, createHashMapFromArray [["entries", _entries], ["orders", createHashMap], ["optRoot", _optRoot], ["panel", _panel]]];
_entries
