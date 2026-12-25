/*
 * axr_fnc_sortRows - sorts the left list (13) or the list of a weapon (14) right after ACE has made the rows, before it
 * selects one: no row is selected a second time, so nothing is put on again and the right list is not filled twice.
 * ACE's own sorting after a fill does not happen (its flag "skip the first call" stays set, measured 2026-12-25).
 * Takes the sorting ACE remembers for the side, and its cache of values. The contents of a uniform, vest or backpack get
 * their amounts only after this event: axr_fnc_sortFix sorts them in the next frame.
 * Arguments: 0: display <DISPLAY>  1: right side <BOOL>
 */
params [["_display", displayNull, [displayNull]], ["_right", false, [false]]];
if (isNull _display || {!axr_active}) exitWith {};
axr_sortFilling = true;   // what the sort fields report until the next frame comes from ACE's fill, not from the player
private _left = missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1];
private _panel = [_left, missionNamespace getVariable ["ace_arsenal_currentRightPanel", -1]] select _right;
if (_right && {_left in [2010, 2012, 2014]}) exitWith {axr_sortDirty set [1, true]};
private _list = _display displayCtrl ([13, 14] select _right);
private _count = lbSize _list;
if (_count < 2) exitWith {};
private _tab = if (_right) then {
    [[22], [24], [26], [28], [3002, 3004, 30, 32], [34], [36], [38]] findIf {_panel in _x}
} else {
    [2002, 2004, 2006, 2010, 2012, 2014, 2008, 2016, 2018, 2020, 2022, 2024, 2026, 2029, 2031, 2033, 2035, 2037] find _panel
};
if (_tab < 0) exitWith {};
private _sorts = (missionNamespace getVariable [["ace_arsenal_sortListLeftPanel", "ace_arsenal_sortListRightPanel"] select _right, []]) param [_tab, []];
private _last = missionNamespace getVariable [["ace_arsenal_lastSortLeft", "ace_arsenal_lastSortRight"] select _right, ""];
_sorts = _sorts select {_x isNotEqualTo [] && {[false] call (_x param [3, {true}])}};
if (_sorts isEqualTo []) exitWith {};
(_sorts select (0 max (_sorts findIf {(_x select 1) == _last}))) params ["_sortName", "", "_statement"];
private _up = (missionNamespace getVariable [["ace_arsenal_lastSortDirectionLeft", "ace_arsenal_lastSortDirectionRight"] select _right, 1]) == 0;
private _byName = (_sortName select [0, 18]) == "ACE_alphabetically";
private _root = switch (true) do {
    case (_right && {_tab in [4, 5, 6]}): {configFile >> "CfgMagazines"};
    case (_right): {configFile >> "CfgWeapons"};
    case (_panel == 2014): {configFile >> "CfgVehicles"};
    case (_panel == 2016): {configFile >> "CfgGlasses"};
    case (_panel == 2035): {configFile >> "CfgVoice"};
    default {configFile >> "CfgWeapons"};
};
private _cache = uiNamespace getVariable ["ace_arsenal_sortCache", createHashMap];
private _faces = uiNamespace getVariable ["ace_arsenal_faceCache", createHashMap];
private _filler = toString [1];
for "_i" from 0 to _count - 1 do {
    // ACE's "Empty" always stands at the top
    if ((_list lbValue _i) == -1) then {
        _list lbSetTextRight [_i, ["", toString [55291, 55291, 55291, 55291, 55291]] select _up];
        continue;
    };
    private _item = _list lbData _i;
    private _value = "";
    if (!_byName) then {
        _value = _cache getOrDefaultCall [format ["%1_%2_%3", _sortName, _item, 0], {
            private _cfg = _root >> _item;
            if (_panel == 2033) then {_cfg = configFile >> "CfgFaces" >> ((_faces getOrDefault [_item, []]) param [2, "Man_A3"]) >> _item};
            if (_panel == 2037) then {
                _cfg = missionConfigFile >> "CfgUnitInsignia" >> _item;
                if (isNull _cfg) then {_cfg = campaignConfigFile >> "CfgUnitInsignia" >> _item};
                if (isNull _cfg) then {_cfg = configFile >> "CfgUnitInsignia" >> _item};
            };
            if (isNull _cfg) then {_cfg = _item call CBA_fnc_getItemConfig};
            private _result = [_cfg, _item, 0] call _statement;
            if (_result isEqualType 0) then {_result = [_result, 8, 2] call CBA_fnc_formatNumber};
            [_result, "_"] select (_result isEqualTo "")
        }, true];
    };
    _list lbSetTextRight [_i, format ["%1%4%2%4%3", _value, [_list lbText _i] call axr_fnc_sortName, _item, _filler]];
};
_list lbSortBy ["TEXT", _up, false, true, true];
for "_i" from 0 to _count - 1 do {_list lbSetTextRight [_i, ""]};
