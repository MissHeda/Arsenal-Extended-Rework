/*
 * axr_fnc_key - up and down in the item lists (KeyDown of the Arsenal display). ACE lets these keys through to the
 * engine while its flag for a focused list is set and swallows them otherwise. The step is made here instead, in the
 * list that was used last, whatever the engine did to the focus meanwhile (axr_fnc_focus).
 * Arguments: 0: display <DISPLAY>  1: DIK code <NUMBER>
 * Return: true when the key was used <BOOL>
 */
params [["_display", displayNull, [displayNull]], ["_key", -1, [0]]];
private _ars = axr_ars;
if !(_key in [200, 208]) exitWith {
    _ars set ["userAt", diag_tickTime];   // Tab, Ctrl+F: the focus may move
    false
};
call axr_fnc_focus;
private _list = _ars getOrDefault ["keyList", controlNull];
if (isNull _display || {isNull _list}) exitWith {false};
private _step = [1, -1] select (_key == 200);
private _table = ctrlIDC _list == 15;
private _count = if (_table) then {(lnbSize _list) select 0} else {lbSize _list};
private _row = if (_table) then {lnbCurSelRow _list} else {lbCurSel _list};
private _next = ((_row + _step) max 0) min (_count - 1);
if (_count > 0 && {_next != _row}) then {
    if (_table) then {_list lnbSetCurSelRow _next} else {_list lbSetCurSel _next};
    // stays in view, whatever the option panel does to the list's height (axr_fnc_reveal)
    (_ars get (["right", "left"] select (ctrlIDC _list == 13))) set ["reveal", [_next, 4]];
};
true
