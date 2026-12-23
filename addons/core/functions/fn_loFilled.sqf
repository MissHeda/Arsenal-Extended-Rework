/*
 * axr_fnc_loFilled - ace_arsenal_loadoutsListFilled: only the loadouts of the open category stay in the list; also
 * those that match the text in the search bar (ACE filters before it has filled more than ten). Columns for our width:
 * a weapon is two rows (20 grid of 150) wide, clothing one.
 */
private _lo = axr_lo;
private _display = _lo getOrDefault ["display", displayNull];
if (isNull _display) exitWith {};
_lo set ["busy", false];
if (_lo get "again") exitWith {
    _lo set ["again", false];
    [] call axr_fnc_loFill;
};
private _list = _lo get "list";
private _mine = (missionNamespace getVariable ["ace_arsenal_currentLoadoutsTab", -1]) == 402;
private _view = _lo get "view";
private _of = _lo get "of";
private _text = toLower ctrlText (_display displayCtrl 309);
for "_i" from ((lnbSize _list) select 0) - 1 to 0 step -1 do {
    private _name = toLower (_list lnbText [_i, 1]);
    private _keep = (_text == "" || {_text in _name})
        && {!_mine || {_view == "*"} || {((_of getOrDefault [_name, ["", ""]]) select 1) isEqualTo _view}};
    if (!_keep) then {_list lnbDeleteRow _i};
};
// share icon or player name, name, weapons, clothing (ACE's order)
private _player = (missionNamespace getVariable ["ace_arsenal_currentLoadoutsTab", -1]) == 406;
private _share = (missionNamespace getVariable ["ace_arsenal_allowSharedLoadouts", false]) && {isMultiplayer};
_list lnbSetColumnsPos [0.005, [[0.005, 0.05] select (_share && _mine), 0.14] select _player, 0.25, 0.385, 0.52, 0.655, 0.722, 0.789, 0.856, 0.923];
