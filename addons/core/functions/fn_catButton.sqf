/*
 * axr_fnc_catButton - the catalogue button (list icon) in the line of the left search bar, between magnifier and gear. The
 * right side has none, its search bar stays as ACE made it (Mia 2026-12-26): the switch in the catalogue leads there.
 * With the display (once, axr_fnc_arsenalOpened, which works out the place "catalogLeft"): creates it.
 * Without (every frame, axr_fnc_tick): shows it while ACE shows the sort field of the left side.
 * Arguments: 0: Arsenal display <DISPLAY> (left out: only show / hide)
 */
params [["_display", displayNull, [displayNull]]];
private _ars = axr_ars;
if (!isNull _display) exitWith {
    private _button = _display ctrlCreate ["axr_ui_catButton", 9990110];
    _button ctrlSetPosition ((_ars get "base") getOrDefault ["catalogLeft", [0, 0, 0, 0]]);
    _button ctrlCommit 0;
    // the icon has no label: the tooltip starts with the name
    _button ctrlSetTooltip format ["%1\n%2", localize "STR_axr_cat_button", localize "STR_axr_cat_button_tip"];
    _button ctrlShow false;   // the first frame shows it when ACE's fields are there
    _button ctrlAddEventHandler ["ButtonClick", {["left"] call axr_fnc_catOpen}];
    _ars set ["catButton", _button];
};
private _button = _ars getOrDefault ["catButton", controlNull];
if (isNull _button) exitWith {};
_display = _ars getOrDefault ["display", displayNull];
private _field = _display displayCtrl 16;
private _show = ctrlShown (_display displayCtrl 10) && {ctrlShown _field} && {ctrlFade _field < 0.5};
if (ctrlShown _button isNotEqualTo _show) then {_button ctrlShow _show};
