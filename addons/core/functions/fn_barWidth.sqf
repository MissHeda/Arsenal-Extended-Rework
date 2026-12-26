/*
 * axr_fnc_barWidth - width of the scroll bar of the container list (measured 2026-12-25 and 2026-12-26).
 * Arguments: 0: what is seen of it <BOOL> (default false: what the engine keeps free of rows, a little more)
 * Return: <NUMBER> screen
 */
params [["_seen", false, [false]]];
[0.0202, 0.0164] select _seen
