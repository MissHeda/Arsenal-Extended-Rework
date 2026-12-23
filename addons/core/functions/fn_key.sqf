/*
 * axr_fnc_key - up and down in the item lists (KeyDown of the Arsenal display). ACE lets these keys through to the
 * engine while its flag for a focused list is set and swallows them otherwise; with our buttons on the display the
 * flag was wrong now and then, and the engine moved to the nearest control instead of the next row. So the step is
 * made here, in the list the focus is in or belongs to (axr_fnc_focusSide).
 * Arguments: 0: display <DISPLAY>  1: DIK code <NUMBER>
 * Return: true when the key was used <BOOL>
 */
params [["_display", displayNull, [displayNull]], ["_key", -1, [0]]];
if !(_key in [200, 208]) exitWith {false};
private _ars = axr_ars;
if (isNull _display || {_ars getOrDefault ["loadouts", false]} || {(missionNamespace getVariable ["axr_cl_listSide", -1]) != -1}) exitWith {false};
private _side = [focusedCtrl _display] call axr_fnc_focusSide;
if (_side == "" && {isNull focusedCtrl _display}) then {_side = _ars getOrDefault ["keySide", ""]};
if (_side == "") exitWith {false};
// the right side has two lists, only one is shown
private _list = _display displayCtrl 13;
if (_side == "right") then {
    _list = _display displayCtrl 14;
    if (!ctrlShown _list || {ctrlFade _list > 0.5}) then {_list = _display displayCtrl 15};
};
if (!ctrlShown _list || {ctrlFade _list > 0.5}) exitWith {true};
if (focusedCtrl _display isNotEqualTo _list) then {ctrlSetFocus _list};
private _step = [1, -1] select (_key == 200);
private _table = ctrlIDC _list == 15;
private _count = if (_table) then {(lnbSize _list) select 0} else {lbSize _list};
private _row = if (_table) then {lnbCurSelRow _list} else {lbCurSel _list};
private _next = ((_row + _step) max 0) min (_count - 1);
if (_count > 0 && {_next != _row}) then {
    if (_table) then {_list lnbSetCurSelRow _next} else {_list lbSetCurSel _next};
};
true
