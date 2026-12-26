/*
 * axr_fnc_listView - what an item list shows. The engine scrolls in whole rows: scroll value * (rows - whole rows that
 * fit) is the first row (measured 2026-12-23: 85 rows, 35.07 fit, value 0.12 -> row 6). 19.999 rows that fit are 19 for the
 * engine: rounding them up moved squares and bright bar by up to a row (measured 2026-12-26). axr_fnc_uiLayout keeps clear of such heights.
 * Arguments: 0: list <CONTROL>
 * Return: [first row <NUMBER>, rows that fit <NUMBER>, row height <NUMBER>, rows <NUMBER>, rows to scroll <NUMBER>]
 */
params [["_list", controlNull, [controlNull]]];
private _rowH = ([ctrlIDC _list] call axr_fnc_listMetrics) select 2;
private _count = if (ctrlIDC _list == 15) then {(lnbSize _list) select 0} else {lbSize _list};
if (_rowH <= 0) exitWith {[0, 0, 0, _count, 0]};
private _fits = ((ctrlPosition _list) select 3) / _rowH;
private _more = (_count - floor (_fits + 0.0002)) max 0;
[(((ctrlScrollValues _list) select 0) max 0) * _more, _fits, _rowH, _count, _more]
