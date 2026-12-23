/*
 * axr_fnc_loFill - lets ACE fill the list of "My loadouts" again (the category filter follows in axr_fnc_loFilled).
 * ACE fills ten loadouts per frame; a second fill meanwhile would list them twice, so it waits for the first.
 */
private _lo = axr_lo;
private _display = _lo getOrDefault ["display", displayNull];
if (isNull _display) exitWith {};
if (_lo get "busy") exitWith {_lo set ["again", true]};
_lo set ["busy", true];
[_display, _display displayCtrl 402] call ace_arsenal_fnc_fillLoadoutsList;
