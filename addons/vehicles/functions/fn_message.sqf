/*
 * axr_veh_fnc_message - a line above the menu bar, gone after a few seconds (axr_veh_fnc_tick).
 * Arguments: 0: text <STRING>
 */
params ["_text"];
if (isNil "axr_veh_s") exitWith {};
// the window of the loadouts covers the line of the big one
private _window = axr_veh_s getOrDefault ["loadoutsDisplay", displayNull];
private _ctrl = ([_window, axr_veh_s get "display"] select isNull _window) displayCtrl 9;
axr_veh_s set ["messageCtrl", _ctrl];
_ctrl ctrlSetText _text;
_ctrl ctrlSetFade 0;
_ctrl ctrlCommit 0;
axr_veh_s set ["messageUntil", diag_tickTime + 4];
