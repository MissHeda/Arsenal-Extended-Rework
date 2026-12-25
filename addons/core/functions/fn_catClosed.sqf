/*
 * axr_fnc_catClosed - the catalogue is gone (closed, or the loadout screen took its place: a second child display replaces the
 * first one without an Unload event, axr_fnc_catTick notices). Clears its state and puts the text back into ACE's
 * search bar in the next frame, or when ACE's interface is there again, because that can fill lists.
 * Arguments: 0: the Arsenal closes as well <BOOL> (default false)
 */
params [["_last", false, [false]]];
if (count axr_cat == 0) exitWith {};
private _side = axr_cat get "side";
axr_cat = createHashMap;
private _ars = axr_ars;
_ars deleteAt "cat";
_ars deleteAt "hover";
if (_last || {isNull (_ars getOrDefault ["display", displayNull])}) exitWith {};
_ars set ["catBack", _side];   // axr_fnc_catTick, from the next frame on
