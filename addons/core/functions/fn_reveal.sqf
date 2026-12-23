/*
 * axr_fnc_reveal - brings the selected row back into view after the list changed its height (axr_fnc_uiLayout asks for
 * it, axr_fnc_tick repeats it for a few frames). Ends when the player selects another row.
 * Every frame: a list never stands scrolled beyond its end.
 * Arguments: 0: side state <HASHMAP>
 */
params ["_st"];
// a list scrolled to its end that gets higher (panel folded or gone) stays where it was: empty rows below its last one
private _own = _st getOrDefault ["list", controlNull];
if (!isNull _own && {((ctrlScrollValues _own) select 0) > 1.0001}) then {_own ctrlSetScrollValues [1, -1]};
private _job = _st get "reveal";
if (isNil "_job") exitWith {};
_job params ["_row", "_frames"];
private _list = _st get "list";
private _sel = if (ctrlIDC _list == 15) then {lnbCurSelRow _list} else {lbCurSel _list};
if (_frames <= 0 || {_sel != _row}) exitWith {_st deleteAt "reveal"};
_job set [1, _frames - 1];
([_list] call axr_fnc_listView) params ["_first", "_fits", "", "", "_more"];
if (_more <= 0) exitWith {};
private _want = -1;
if (_row < _first - 0.05) then {_want = _row};
if (_row + 1 > _first + _fits + 0.05) then {_want = _row + 1 - floor (_fits + 0.01)};
if (_want >= 0) then {_list ctrlSetScrollValues [(_want / _more) min 1, -1]};
