/*
 * axr_fnc_log - one line in the RPT, prefixed so it can be found.
 * Arguments: 0: level <NUMBER> 0 info, 1 warning, 2 error  1: text <STRING>
 */
params [["_level", 0, [0]], ["_text", "", [""]]];
diag_log text format ["[AXR] %1%2", ["", "WARNING: ", "ERROR: "] select ((_level max 0) min 2), _text];
