/*
 * axr_fnc_sortNow - lets ACE sort a list that is on screen (another sorting was picked, a search added rows). ACE selects
 * the chosen row again afterwards, which has two side effects that are undone here:
 *  - the row of a mounted attachment carries its base class; a hidden switch state (CBA accessory switching) would be
 *    replaced by it. The row gets the mounted class while ACE sorts.
 *  - selecting the left row fills the right list again without the text in its search bar.
 * Arguments: 0: side <NUMBER> 0 left, 1 right
 */
params [["_side", 0, [0]]];
private _display = axr_ars getOrDefault ["display", displayNull];
private _panel = missionNamespace getVariable [["ace_arsenal_currentLeftPanel", "ace_arsenal_currentRightPanel"] select _side, -1];
if (isNull _display || {!(_panel isEqualType 0 && {_panel > 0})}) exitWith {};
private _combo = _display displayCtrl ([16, 17] select _side);
if (lbSize _combo == 0) exitWith {};
private _list = _display displayCtrl 14;
private _weapon = [2002, 2004, 2006, 2020] find (missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1]);
private _slot = [26, 24, 22, 28] find _panel;
private _raw = "";
private _base = "";
if (_side == 1 && {_weapon >= 0} && {_slot >= 0} && {lbCurSel _list >= 0}) then {
    private _mounted = ((missionNamespace getVariable ["ace_arsenal_currentItems", []]) param [[18, 20, 19, 21] select _weapon, []]) param [_slot, ""];
    private _shown = _list lbData lbCurSel _list;
    if (_mounted isEqualType "" && {_mounted != ""} && {_mounted != _shown} && {(_mounted call ace_arsenal_fnc_baseWeapon) == _shown}) then {
        _raw = _mounted;
        _base = _shown;
        _list lbSetData [lbCurSel _list, _raw];
    };
};
ace_arsenal_ignoreFirstSortPanelCall = false;
[_combo] call ace_arsenal_fnc_sortPanel;
if (_raw != "") then {
    for "_i" from 0 to (lbSize _list) - 1 do {if ((_list lbData _i) == _raw) exitWith {_list lbSetData [_i, _base]}};
};
if (_side == 0 && {ctrlText (_display displayCtrl 19) != ""}) then {
    private _right = missionNamespace getVariable ["ace_arsenal_currentRightPanel", -1];
    if (_right isEqualType 0 && {_right > 0}) then {[_display, _display displayCtrl 19, false] call ace_arsenal_fnc_handleSearchbar};
};
axr_ars set ["decorate", true];
