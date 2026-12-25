/*
 * axr_fnc_catButton - the buttons "Catalog" right below the two sort fields, one per side, as wide as the list and as high
 * as the fields (Mia 2026-12-25).
 * With the display (once, axr_fnc_arsenalOpened): creates them and moves the start of all three lists down by their height.
 * "orig", "orig14" and "orig15" are where every other function starts from.
 * Without (every frame, axr_fnc_tick): shows a button while ACE shows the sort field of its side. The open mod checklist
 * hangs down from the sort fields, over the button: the button is away as long.
 * Arguments: 0: Arsenal display <DISPLAY> (left out: only show / hide)
 */
params [["_display", displayNull, [displayNull]]];
private _ars = axr_ars;
if (!isNull _display) exitWith {
    private _left = _ars get "left";
    private _right = _ars get "right";
    private _h = (ctrlPosition (_display displayCtrl 16)) select 3;
    private _buttons = [];
    {
        _x params ["_side", "_pos"];
        private _button = _display ctrlCreate ["axr_ui_catButton", 9990110 + _forEachIndex];
        _button ctrlSetPosition [_pos select 0, _pos select 1, _pos select 2, _h];
        _button ctrlCommit 0;
        _button ctrlSetText localize "STR_axr_cat_button";
        _button ctrlSetTooltip localize "STR_axr_cat_button_tip";
        _button ctrlShow false;   // the first frame shows it when ACE's fields are there
        _button setVariable ["axr_side", _side];
        _button ctrlAddEventHandler ["ButtonClick", {[(_this select 0) getVariable "axr_side"] call axr_fnc_catOpen}];
        _buttons pushBack _button;
    } forEach [["left", _left get "orig"], ["right", _right get "orig14"]];
    _ars set ["catButtons", _buttons];
    {
        _x set [1, (_x select 1) + _h];
        _x set [3, (_x select 3) - _h];
    } forEach [_left get "orig", _right get "orig", _right get "orig14", _right get "orig15"];
};
_display = _ars getOrDefault ["display", displayNull];
private _bar = ctrlShown (_display displayCtrl 10);
{
    private _field = _display displayCtrl ([16, 17] select _forEachIndex);
    private _show = _bar && {ctrlShown _field} && {ctrlFade _field < 0.5}
        && {(missionNamespace getVariable ["axr_cl_listSide", -1]) != _forEachIndex};
    if (ctrlShown _x isNotEqualTo _show) then {_x ctrlShow _show};
} forEach (_ars getOrDefault ["catButtons", []]);
