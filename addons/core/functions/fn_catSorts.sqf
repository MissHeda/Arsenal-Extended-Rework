/*
 * axr_fnc_catSorts - ACE's sorts for the open tab of a side, as its own field offers them. The tabs other mods add on
 * the right have none.
 * Arguments: 0: side <STRING> "left" / "right"
 * Return: [[id, title], ...]
 */
params [["_side", "left", [""]]];
private _left = missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1];
private _isRight = _side == "right";
private _tab = if (_isRight) then {
    private _panel = missionNamespace getVariable ["ace_arsenal_currentRightPanel", -1];
    [[22], [24], [26], [28], [3002, 3004, 30, 32], [34], [36], [38]] findIf {_panel in _x}
} else {
    [2002, 2004, 2006, 2010, 2012, 2014, 2008, 2016, 2018, 2020, 2022, 2024, 2026, 2029, 2031, 2033, 2035, 2037] find _left
};
if (_tab < 0) exitWith {[]};
private _table = _isRight && {_left in [2010, 2012, 2014]};
private _sorts = (missionNamespace getVariable [["ace_arsenal_sortListLeftPanel", "ace_arsenal_sortListRightPanel"] select _isRight, []]) param [_tab, []];
(_sorts select {_x isNotEqualTo [] && {[_table] call (_x param [3, {true}])}}) apply {[_x select 0, _x select 1]}
