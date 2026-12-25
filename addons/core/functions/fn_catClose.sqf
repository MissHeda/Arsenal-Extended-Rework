/*
 * axr_fnc_catClose - closes the catalogue window, if it is open.
 * Arguments: 0: the Arsenal closes as well <BOOL> (default false): no text goes back into its search bar
 */
params [["_last", false, [false]]];
private _display = axr_cat getOrDefault ["display", displayNull];
[_last] call axr_fnc_catClosed;
if (!isNull _display) then {_display closeDisplay 2};
