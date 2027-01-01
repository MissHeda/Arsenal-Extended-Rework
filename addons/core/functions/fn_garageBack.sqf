/*
 * axr_fnc_garageBack - from the vehicles to ACE's Arsenal (exit code 2, axr_fnc_garageInit). ACE opens it only for a player on foot. The
 * vehicle does not stand outside then, only after TRY; the window remembers it (axr_fnc_garageFresh).
 * Arguments: 0: window of the vehicles <DISPLAY>
 */
params [["_display", displayNull, [displayNull]]];
if (isNull _display || {missionNamespace getVariable ["axr_garageBusy", false]}) exitWith {};
_display closeDisplay 2;
