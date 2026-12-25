/*
 * axr_fnc_catButton - the buttons "Catalog" in the line of the search bars, one per side: the search bar ends with the sort
 * field below it, the button stands above the direction field, on the left side the gear button ends the line (Mia 2026-12-25).
 * With the display (once, axr_fnc_arsenalOpened, which works out the places "catalogLeft" and "catalogRight"): creates them.
 * Without (every frame, axr_fnc_tick): shows a button while ACE shows the sort field of its side.
 * Arguments: 0: Arsenal display <DISPLAY> (left out: only show / hide)
 */
params [["_display", displayNull, [displayNull]]];
private _ars = axr_ars;
if (!isNull _display) exitWith {
    private _base = _ars get "base";
    _ars set ["catButtons", ["left", "right"] apply {
        private _button = _display ctrlCreate ["axr_ui_catButton", [9990110, 9990111] select (_x == "right")];
        _button ctrlSetPosition (_base getOrDefault [["catalogLeft", "catalogRight"] select (_x == "right"), [0, 0, 0, 0]]);
        _button ctrlCommit 0;
        _button ctrlSetText localize "STR_axr_cat_button";
        _button ctrlSetTooltip localize "STR_axr_cat_button_tip";
        _button ctrlShow false;   // the first frame shows it when ACE's fields are there
        _button setVariable ["axr_side", _x];
        _button ctrlAddEventHandler ["ButtonClick", {[(_this select 0) getVariable "axr_side"] call axr_fnc_catOpen}];
        _button
    }];
};
_display = _ars getOrDefault ["display", displayNull];
private _bar = ctrlShown (_display displayCtrl 10);
{
    private _field = _display displayCtrl ([16, 17] select _forEachIndex);
    private _show = _bar && {ctrlShown _field} && {ctrlFade _field < 0.5};
    if (ctrlShown _x isNotEqualTo _show) then {_x ctrlShow _show};
} forEach (_ars getOrDefault ["catButtons", []]);
