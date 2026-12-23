/*
 * axr_fnc_focus - keeps the keyboard in the item lists (called every frame by axr_fnc_tick). A click on one of our
 * buttons (option, fold bar, symbol in a row) leaves the focus on it, and a panel that is built anew deletes the
 * button that had it. The arrow keys then went to the nearest control, often in the other list, or nowhere (Mia
 * 2026-12-23). So the focus goes back to the list the button belongs to once the mouse button is up. Text boxes keep it.
 */
private _ars = axr_ars;
private _display = _ars getOrDefault ["display", displayNull];
if (isNull _display || {_ars getOrDefault ["loadouts", false]} || {!isNull (_ars getOrDefault ["settings", displayNull])}) exitWith {};
if ((missionNamespace getVariable ["axr_cl_listSide", -1]) != -1) exitWith {};   // the open checklist has it
private _now = focusedCtrl _display;
private _side = [_now] call axr_fnc_focusSide;
if (isNull _now) then {_side = _ars getOrDefault ["keySide", ""]};   // the control that had it is gone
if (_side == "") exitWith {_ars deleteAt "keySide"};
_ars set ["keySide", _side];
if (ctrlIDC _now in [13, 14, 15] || {(inputMouse 0) != 0}) exitWith {};
private _list = (_ars get _side) get "list";
if (ctrlShown _list && {ctrlFade _list < 0.5}) then {ctrlSetFocus _list};
