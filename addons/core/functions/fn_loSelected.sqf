/*
 * axr_fnc_loSelected - name of the loadout selected in the list, "" when there is none.
 * Return: <STRING>
 */
private _list = axr_lo getOrDefault ["list", controlNull];
private _row = lnbCurSelRow _list;
if (isNull _list || {_row < 0} || {_row >= (lnbSize _list) select 0}) exitWith {""};
_list lnbText [_row, 1]
