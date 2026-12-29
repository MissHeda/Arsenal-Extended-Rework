/*
 * axr_veh_fnc_hide - hides the interface and shows it again.
 */
if (isNil "axr_veh_s") exitWith {};
private _s = axr_veh_s;
private _display = _s get "display";
private _show = _s get "hidden";
_s set ["hidden", !_show];
{(_display displayCtrl _x) ctrlShow _show} forEach ([3, 4, 5, 6, 7, 10, 11, 13, 14, 15, 16, 161, 17, 171, 18, 181, 19, 191, 51, 101, 102]
    + ([0, 1, 2, 3, 4, 5] apply {2000 + _x}) + ([0, 1, 2, 3, 4, 5] apply {2100 + _x})
    + ([0, 1, 2, 3, 4, 5, 6, 7, 8] apply {2200 + _x}) + ([0, 1, 2, 3, 4, 5, 6, 7, 8] apply {2300 + _x}));
{_x ctrlShow _show} forEach ((_s get "panelCtrls") + (_s getOrDefault ["space", []]));
if (_show) then {["fillRight"] call axr_veh_fnc_later};
