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

// two panels where the Arsenal has its lists, the unit stays free between them: categories 62 wide, loadouts 150 (ACE's
// box). Both from the top to above the button bar: header 8, list, name row and buttons 19.5
private _h = safeZoneH / _gh - 16;
private _wide = 150 min (safeZoneW / _gw - 2 * 13 - 62 - 2);
_box ctrlSetPosition [safeZoneX + safeZoneW - (13 + _wide) * _gw, safeZoneY + 2 * _gh, _wide * _gw, _h * _gh];
_box ctrlCommit 0;
private _side = _display ctrlCreate ["axr_ui_loGroup", -1];
_side ctrlSetPosition [safeZoneX + 13 * _gw, safeZoneY + 2 * _gh, 62 * _gw, _h * _gh];
_side ctrlCommit 0;
private _fnc_put = {
    params ["_ctrl", "_x", "_y", "_w", "_hh"];
    if (isNull _ctrl) exitWith {};
    _ctrl ctrlSetPosition [_x * _gw, _y * _gh, _w * _gw, _hh * _gh];
    _ctrl ctrlCommit 0;
};
private _fnc_new = {
    params ["_class", "_x", "_y", "_w", "_hh", ["_parent", _box]];
    private _ctrl = _display ctrlCreate [_class, -1, _parent];
    [_ctrl, _x, _y, _w, _hh] call _fnc_put;
    _ctrl
};
private _rowH = 10;   // the same as rowHeight in the config of axr_checklist
private _yFoot = _h - 19.5;
private _yRow = _yFoot + 2;      // name, category
private _yBtn = _yFoot + 10;     // buttons
private _listH = (floor ((_yFoot - 9) / _rowH)) * _rowH;
{
    switch (ctrlClassName _x) do {
        case "centerFrame": {_x ctrlShow false};
        case "centerBackground": {
            [_x, 0, 0, _wide, _h] call _fnc_put;
            _x ctrlSetBackgroundColor [0.1, 0.1, 0.1, 0.8];
        };
        case "centerTitle": {_x ctrlShow false};
        case "textTitle": {
            [_x, 1, _yRow, 13, 6] call _fnc_put;
            _x ctrlSetFontHeight (4.5 * _gh);
            _x ctrlSetTextColor [0.8, 0.8, 0.8, 1];
            _x ctrlSetBackgroundColor [0, 0, 0, 0];
        };
        case "loadoutsSearchbarButton": {[_x, _wide - 8, 1, 6, 6] call _fnc_put};
    };
} forEach ((allControls _display) select {ctrlParentControlsGroup _x isEqualTo _box});
[_list, 0, 9, _wide, _listH] call _fnc_put;
[_display displayCtrl 309, _wide - 66, 1, 58, 6] call _fnc_put;
[_display displayCtrl 303, 14, _yRow, _wide - 90, 6] call _fnc_put;
{(_display displayCtrl _x) ctrlSetFontHeight (4.5 * _gh)} forEach [303, 309];
// load first: that is what the screen is opened for most
private _wBtn = (_wide - 12) / 5;
{
    private _ctrl = _display displayCtrl _x;
    [_ctrl, 2 + _forEachIndex * (_wBtn + 2), _yBtn, _wBtn, 7.5] call _fnc_put;
    _ctrl ctrlSetFontHeight (4.3 * _gh);
} forEach [305, 304, 308, 306, 307];
(_display displayCtrl 305) ctrlSetBackgroundColor [1, 1, 1, 0.22];

// header of the list (ACE's own title is centred on the player's interface colour)
private _head = ["axr_ui_loHead", 0, 0, _wide - 67, 8] call _fnc_new;
_lo set ["head", _head];
["axr_ui_line", 0, 8, _wide, 0.25] call _fnc_new;
["axr_ui_line", 0, _yFoot, _wide, 0.25] call _fnc_new;
private _word = ["axr_ui_loWord", _wide - 73, _yRow, 17, 6] call _fnc_new;
_word ctrlSetText localize "STR_axr_lo_category";
private _combo = ["axr_ui_loCombo", _wide - 56, _yRow, 54, 6] call _fnc_new;
_combo ctrlSetTooltip localize "STR_axr_lo_category_tip";
_combo ctrlAddEventHandler ["LBSelChanged", {_this call axr_fnc_loAssign}];
_lo set ["combo", _combo];

// categories
["axr_ui_loBack", 0, 0, 62, _h, _side] call _fnc_new;
private _title = ["axr_ui_loHead", 0, 0, 62, 8, _side] call _fnc_new;
_title ctrlSetText localize "STR_axr_lo_categories";
_lo set ["title", _title];
["axr_ui_line", 0, 8, 62, 0.25, _side] call _fnc_new;
["axr_ui_line", 0, _yFoot, 62, 0.25, _side] call _fnc_new;
private _catList = ["axr_ui_loList", 0, 9, 62, (floor ((_yFoot - 9) / 8)) * 8, _side] call _fnc_new;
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
private _nameWord = ["axr_ui_loWord", 1, _yRow, 13, 6, _side] call _fnc_new;
_nameWord ctrlSetText localize "STR_DISP_GAME_NAME";
private _edit = ["axr_ui_setEdit", 14, _yRow, 46, 6, _side] call _fnc_new;
_edit ctrlSetTooltip localize "STR_axr_lo_name_tip";
_edit ctrlAddEventHandler ["KeyDown", {
    if ((_this select 1) in [28, 156]) then {["new"] call axr_fnc_loEdit; true} else {false}   // Enter
}];
_lo set ["edit", _edit];
private _buttons = [["new", "plus"], ["rename", "pencil"], ["delete", "bin"]] apply {
    _x params ["_what", "_icon"];
    private _i = ["new", "rename", "delete"] find _what;
    private _button = ["axr_ui_loButton", 2 + _i * 20, _yBtn, 18, 7.5, _side] call _fnc_new;
    _button ctrlSetText format ["\axr_core\ui\%1_ca.paa", _icon];
    _button ctrlSetTooltip localize ("STR_axr_lo_" + _what);
    _button setVariable ["axr_what", _what];
    _button ctrlAddEventHandler ["ButtonClick", {[(_this select 0) getVariable "axr_what"] call axr_fnc_loEdit}];
    _button
};
_lo set ["buttons", _buttons];
_lo set ["column", [_side, _word, _combo]];

// a selected loadout shows its category; ACE renames and deletes without an event of its own for both
_list ctrlAddEventHandler ["LBSelChanged", {[] call axr_fnc_loSync}];
{(_display displayCtrl _x) ctrlAddEventHandler ["ButtonClick", {[] call axr_fnc_loSync}]} forEach [304, 307, 308];
[] call axr_fnc_loCats;
