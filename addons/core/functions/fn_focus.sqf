/*
 * axr_fnc_focus - keeps the keyboard in the item list that was used last (called every frame by axr_fnc_tick and before
 * every step of axr_fnc_key). Two things took it away (Mia 2026-12-23):
 *  - the engine hands the focus to the next control when a controls group is hidden, also when the group did not have
 *    it: our option panel at an item without options, ACE's load bar at "Empty". The keys then moved in the other
 *    list, or ACE swallowed them (in-game test 2026-12-23)
 *  - a click on one of our buttons (option, fold bar, symbol in a row) leaves it there.
 * Whatever the player does with the mouse or another key (Tab, Ctrl+F) counts; text boxes keep the focus.
 */
private _ars = axr_ars;
private _display = _ars getOrDefault ["display", displayNull];
if (isNull _display) exitWith {};
if (_ars getOrDefault ["loadouts", false] || {!isNull (_ars getOrDefault ["settings", displayNull])} || {"cat" in _ars}
    || {(missionNamespace getVariable ["axr_cl_listSide", -1]) != -1}) exitWith {_ars deleteAt "keyList"};
private _mouse = (inputMouse 0) != 0 || {(inputMouse 1) != 0};
if (_mouse) then {_ars set ["userAt", diag_tickTime]};
private _now = focusedCtrl _display;
if (ctrlIDC _now in [13, 14, 15] && {_now isEqualTo (_ars getOrDefault ["keyList", controlNull])}) exitWith {};
// a press on a row has named its list already (axr_fnc_arsenalOpened); a text box always keeps the focus
private _user = diag_tickTime - (_ars getOrDefault ["userAt", -1]) < 0.25
    && {diag_tickTime - (_ars getOrDefault ["listAt", -1]) > 0.3 || {ctrlType _now == 2}};
private _before = _ars getOrDefault ["keyList", controlNull];
private _shown = {!isNull _this && {ctrlShown _this} && {ctrlFade _this < 0.5}};
// moved without the player
if (!_user && {!isNull _before}) exitWith {
    if (_before call _shown) then {ctrlSetFocus _before} else {_ars deleteAt "keyList"};
};
private _side = [_now] call axr_fnc_focusSide;
if (_side == "") exitWith {if (_user) then {_ars deleteAt "keyList"}};
private _list = _now;
if !(ctrlIDC _now in [13, 14, 15]) then {
    if (_mouse) exitWith {_list = controlNull};   // the click is not over yet
    _list = (_ars get _side) get "list";
    if (_list call _shown) then {ctrlSetFocus _list} else {_list = controlNull};
};
if (!isNull _list) then {_ars set ["keyList", _list]};
