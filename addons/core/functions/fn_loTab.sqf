/*
 * axr_fnc_loTab - ace_arsenal_loadoutsTabChanged: the title follows ACE's; categories belong to "My loadouts" only.
 */
private _lo = axr_lo;
private _display = _lo getOrDefault ["display", displayNull];
if (isNull _display) exitWith {};
_lo set ["busy", true];   // ACE fills the list right after this event
(_lo get "head") ctrlSetText ctrlText (_display displayCtrl 301);
private _mine = (missionNamespace getVariable ["ace_arsenal_currentLoadoutsTab", -1]) == 402;
{_x ctrlShow _mine} forEach (_lo get "column");
if (_mine) then {[] call axr_fnc_loCats};
