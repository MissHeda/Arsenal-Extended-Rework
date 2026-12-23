/*
 * axr_fnc_loOpen - the loadout screen of the ACE Arsenal in our look, with categories (setting axr_enableLoadouts).
 * Runs on ace_arsenal_loadoutsDisplayOpened, before ACE fills the list. ACE keeps doing the work: its list, buttons and
 * functions stay, they are only moved and recoloured. New is the left column with the player's categories and the
 * "category" field of a loadout. The categories are ours alone (profile variable axr_loadouts, axr_fnc_loClean);
 * ACE's saved loadouts are never changed.
 * Arguments: 0: loadout display <DISPLAY>
 */
params [["_display", displayNull, [displayNull]]];
if (!axr_enableLoadouts || {isNull _display}) exitWith {};
private _box = _display displayCtrl 3;
private _list = _display displayCtrl 302;
if (isNull _box || {isNull _list}) exitWith {};
private _gw = pixelW * pixelGridNoUIScale * 0.25;
private _gh = pixelH * pixelGridNoUIScale * 0.25;
if (!finite _gw || {_gw <= 0}) exitWith {};

private _lo = createHashMapFromArray [
    ["display", _display], ["list", _list], ["view", "*"], ["busy", false], ["again", false], ["quiet", false], ["dirty", false], ["sure", -1]
];
([profileNamespace getVariable ["axr_loadouts", []]] call axr_fnc_loClean) params ["", "_cats", "_pairs"];
_lo set ["cats", _cats];
_lo set ["of", createHashMapFromArray (_pairs apply {[toLower (_x select 0), _x]})];
axr_lo = _lo;
_lo set ["names", call axr_fnc_loNames];

// grid of the box: categories 0-42, list 44-178; ACE's box is 160 wide and ends 20 before the edge of the screen
private _h = safeZoneH / _gh - 34;
_box ctrlSetPosition [safeZoneX + safeZoneW - 180 * _gw, safeZoneY + 5 * _gh, 178 * _gw, _h * _gh];
_box ctrlCommit 0;
private _fnc_put = {
    params ["_ctrl", "_x", "_y", "_w", "_hh"];
    if (isNull _ctrl) exitWith {};
    _ctrl ctrlSetPosition [_x * _gw, _y * _gh, _w * _gw, _hh * _gh];
    _ctrl ctrlCommit 0;
};
private _fnc_new = {
    params ["_class", "_x", "_y", "_w", "_hh"];
    private _ctrl = _display ctrlCreate [_class, -1, _box];
    [_ctrl, _x, _y, _w, _hh] call _fnc_put;
    _ctrl
};
private _rowH = 8;   // the same as rowHeight in the config of axr_checklist
private _listH = (floor ((_h - 29) / _rowH)) * _rowH;
private _yRow = 9 + _listH + 2.5;       // name, category, search text
private _yBtn = _yRow + 8.5;            // buttons
{
    switch (ctrlClassName _x) do {
        case "centerFrame": {_x ctrlShow false};
        case "centerBackground": {
            [_x, 44, 0, 134, 9 + _listH + 10] call _fnc_put;
            _x ctrlSetBackgroundColor [0.1, 0.1, 0.1, 0.88];
        };
        case "centerTitle": {_x ctrlShow false};
        case "textTitle": {
            [_x, 45, _yRow, 14, 6] call _fnc_put;
            _x ctrlSetBackgroundColor [0, 0, 0, 0];
        };
        case "loadoutsSearchbarButton": {[_x, 171, 1, 6, 6] call _fnc_put};
    };
} forEach ((allControls _display) select {ctrlParentControlsGroup _x isEqualTo _box});
[_list, 44, 9, 134, _listH] call _fnc_put;
[_display displayCtrl 309, 113, 1, 58, 6] call _fnc_put;
[_display displayCtrl 303, 59, _yRow, 52, 6] call _fnc_put;
{
    private _ctrl = _display displayCtrl _x;
    [_ctrl, 44 + _forEachIndex * 27.2, _yBtn, 25.2, 8] call _fnc_put;
    _ctrl ctrlSetFontHeight (4.3 * _gh);
} forEach [304, 308, 305, 306, 307];

// header of the list (ACE's own title is centred on the player's interface colour)
private _head = ["axr_ui_loHead", 44, 0, 68, 8] call _fnc_new;
_lo set ["head", _head];
["axr_ui_line", 44, 8, 134, 0.25] call _fnc_new;
private _word = ["axr_ui_loWord", 113, _yRow, 17, 6] call _fnc_new;
_word ctrlSetText localize "STR_axr_lo_category";
private _combo = ["axr_ui_loCombo", 130, _yRow, 47, 6] call _fnc_new;
_combo ctrlSetTooltip localize "STR_axr_lo_category_tip";
_combo ctrlAddEventHandler ["LBSelChanged", {_this call axr_fnc_loAssign}];
_lo set ["combo", _combo];

// left column
private _back = ["axr_ui_loBack", 0, 0, 42, 9 + _listH + 10] call _fnc_new;
private _title = ["axr_ui_loHead", 0, 0, 42, 8] call _fnc_new;
_title ctrlSetText localize "STR_axr_lo_categories";
_lo set ["title", _title];
private _line = ["axr_ui_line", 0, 8, 42, 0.25] call _fnc_new;
private _catList = ["axr_ui_loList", 0, 9, 42, _listH] call _fnc_new;
_catList ctrlAddEventHandler ["LBSelChanged", {
    params ["_ctrl", "_row"];
    if (axr_lo getOrDefault ["quiet", false] || {_row < 0}) exitWith {};
    private _view = _ctrl lbData _row;
    if (_view isEqualTo (axr_lo get "view")) exitWith {};
    axr_lo set ["view", _view];
    [] call axr_fnc_loCats;
    [] call axr_fnc_loFill;
}];
_lo set ["catList", _catList];
private _edit = ["axr_ui_setEdit", 1, _yRow, 40, 6] call _fnc_new;
_edit ctrlSetTooltip localize "STR_axr_lo_name_tip";
_edit ctrlAddEventHandler ["KeyDown", {
    if ((_this select 1) in [28, 156]) then {["new"] call axr_fnc_loEdit; true} else {false}   // Enter
}];
_lo set ["edit", _edit];
private _buttons = [["new", "plus"], ["rename", "pencil"], ["delete", "bin"]] apply {
    _x params ["_what", "_icon"];
    private _i = ["new", "rename", "delete"] find _what;
    private _button = ["axr_ui_loButton", _i * 14.4, _yBtn, 13.2, 8] call _fnc_new;
    _button ctrlSetText format ["\axr_core\ui\%1_ca.paa", _icon];
    _button ctrlSetTooltip localize ("STR_axr_lo_" + _what);
    _button setVariable ["axr_what", _what];
    _button ctrlAddEventHandler ["ButtonClick", {[(_this select 0) getVariable "axr_what"] call axr_fnc_loEdit}];
    _button
};
_lo set ["buttons", _buttons];
_lo set ["column", [_back, _title, _line, _catList, _edit, _word, _combo] + _buttons];

// a selected loadout shows its category; ACE renames and deletes without an event of its own for both
_list ctrlAddEventHandler ["LBSelChanged", {[] call axr_fnc_loSync}];
{(_display displayCtrl _x) ctrlAddEventHandler ["ButtonClick", {[] call axr_fnc_loSync}]} forEach [304, 307, 308];
[] call axr_fnc_loCats;
