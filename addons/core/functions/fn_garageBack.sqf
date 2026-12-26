/*
 * axr_fnc_garageBack - from the garage to ACE's Arsenal. ACE opens it only for a player on foot; the vehicle stands anew at its
 * place (axr_fnc_garageFresh).
 * Arguments: 0: display of the garage <DISPLAY>
 */
params [["_display", displayNull, [displayNull]]];
if (isNull _display || {missionNamespace getVariable ["axr_garageBusy", false]}) exitWith {};
axr_garageBusy = true;
_display closeDisplay 2;
[
    {isNull (uiNamespace getVariable ["BIS_fnc_arsenal_cam", objNull])},
    {[{axr_garageBusy = false; [player, player, true] call ace_arsenal_fnc_openBox}] call axr_fnc_garageFresh},
    [], 5, {axr_garageBusy = false}
] call CBA_fnc_waitUntilAndExecute;
