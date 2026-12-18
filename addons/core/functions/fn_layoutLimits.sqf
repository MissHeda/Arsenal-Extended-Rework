/*
 * axr_fnc_layoutLimits - the list widths in force (grid units): the stored ones, fitted to this screen.
 * Each list is at least ACE's 80 grid. Together they leave the middle at least 86 grid: ACE's stats box (47) beside
 * the left list, gaps and some of the unit. A stored width is kept as it is when it does not fit; another screen or
 * interface size gets it back.
 * Arguments: 0: side whose limit to return instead <STRING> (optional): returns [lowest, highest] for that side
 * Return: [left, right] <ARRAY of NUMBER>, or [lowest, highest]
 */
params [["_side", ""]];
private _gw = pixelW * pixelGridNoUIScale * 0.25;
private _total = if (finite _gw && {_gw > 0}) then {safeZoneW / _gw} else {0};
private _room = (_total - 86) max 160;
private _stored = if (axr_enableLayout) then {axr_layout select 4} else {[-1, -1]};
_stored params ["_l", "_r"];
if (_l < 0) then {_l = 80};
if (_r < 0) then {_r = 80};
// the side being dragged gets what the other leaves; otherwise the left one is fitted first
if (_side == "left") exitWith {[80, (_room - _r) max 80]};
if (_side == "right") exitWith {[80, (_room - _l) max 80]};
_l = (_l min (_room - 80)) max 80;
_r = (_r min (_room - _l)) max 80;
[_l, _r]
