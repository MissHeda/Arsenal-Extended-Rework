/*
 * axr_fnc_catSorts - ACE's sorts for the open tab of a side, as its own field offers them. "Sort by checklist" only while
 * it is the Arsenal's sorting of that side (Mia 2026-12-27): the catalogue has a tab per mod (Mia 2026-12-25). For the tabs
 * added on the right (ACE's tools, other mods) that field itself is read.
 * Arguments: 0: side <STRING> "left" / "right"
 * Return: [[id, title], ...]
 */
params [["_side", "left", [""]]];
private _left = missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1];
private _isRight = _side == "right";
private _checklist = !isNil "axr_cl_fnc_isActive" && {!isNil "axr_cl_sortName"} && {[parseNumber _isRight] call axr_cl_fnc_isActive};
private _fnc_offered = {_checklist || {(_this find "axr_sortChecklist") != 0}};
private _tab = if (_isRight) then {
    private _panel = missionNamespace getVariable ["ace_arsenal_currentRightPanel", -1];
    [[22], [24], [26], [28], [3002, 3004, 30, 32], [34], [36], [38]] findIf {_panel in _x}
} else {
    [2002, 2004, 2006, 2010, 2012, 2014, 2008, 2016, 2018, 2020, 2022, 2024, 2026, 2029, 2031, 2033, 2035, 2037] find _left
};
if (_tab < 0) exitWith {
    private _display = axr_ars getOrDefault ["display", displayNull];
    private _found = [];
    if (_isRight && {!isNull _display} && {_left in [2010, 2012, 2014]}) then {
        private _combo = _display displayCtrl 17;
        for "_i" from 0 to (lbSize _combo) - 1 do {
            if ((_combo lbData _i) call _fnc_offered) then {_found pushBack [_combo lbData _i, _combo lbText _i]};
        };
    };
    _found
};
private _table = _isRight && {_left in [2010, 2012, 2014]};
private _sorts = (missionNamespace getVariable [["ace_arsenal_sortListLeftPanel", "ace_arsenal_sortListRightPanel"] select _isRight, []]) param [_tab, []];
(_sorts select {_x isNotEqualTo [] && {(_x select 0) call _fnc_offered} && {[_table] call (_x param [3, {true}])}}) apply {[_x select 0, _x select 1]}
