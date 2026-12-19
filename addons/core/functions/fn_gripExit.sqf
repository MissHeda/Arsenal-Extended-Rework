/*
 * axr_fnc_gripExit - MouseExit of a layout grip: it is no longer the grip under the mouse (axr_fnc_dragIcon).
 * Arguments: 0: grip <CONTROL>
 */
params [["_grip", controlNull, [controlNull]]];
if ((axr_ars getOrDefault ["hover", controlNull]) isEqualTo _grip) then {axr_ars set ["hover", controlNull]};
