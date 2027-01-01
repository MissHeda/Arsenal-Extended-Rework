/*
 * axr_veh_fnc_hide - hides the interface and shows it again.
 */
if (isNil "axr_veh_s") exitWith {};
private _s = axr_veh_s;
private _display = _s get "display";
private _show = _s get "hidden";
_s set ["hidden", !_show];
private _right = [];
for "_i" from 0 to 28 + count (_s get "custom") do {_right pushBack _i};
{(_display displayCtrl _x) ctrlShow _show} forEach ([3, 4, 5, 6, 7, 10, 11, 13, 14, 15, 16, 161, 17, 171, 18, 181, 19, 191, 51, 101, 102, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71]
    + ([0, 1, 2, 3, 4, 5] apply {2000 + _x}) + ([0, 1, 2, 3, 4, 5] apply {2100 + _x})
    + (_right apply {2200 + _x}) + (_right apply {2300 + _x}));
{_x ctrlShow _show} forEach (_s getOrDefault ["space", []]);
if (_show) then {
    // ctrlShow true on a group shows everything in it: empty values and the place of a missing logo go again
    [0] call axr_veh_fnc_stats;
    ["fillRight"] call axr_veh_fnc_later;
};
