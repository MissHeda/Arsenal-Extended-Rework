/*
 * axr_fnc_garageOpen - from ACE's Arsenal, or from the pause menu while the player sits in a vehicle, to the vehicles. The
 * vehicle stands there anew (axr_fnc_garageFresh). Only in ACE's test mission (axr_fnc_garageInit).
 */
if (!(missionNamespace getVariable ["axr_garage", false]) || {missionNamespace getVariable ["axr_garageBusy", false]}) exitWith {};
axr_garageBusy = true;
private _display = axr_ars getOrDefault ["display", displayNull];
if (!isNull _display) then {
    // ACE saves the loadout when its Arsenal leaves the mission; from the garage it could not
    profileNamespace setVariable ["ace_arsenal_missionLastLoadout", [player] call CBA_fnc_getLoadout];
    _display closeDisplay 2;
};
[
    {isNil "ace_arsenal_camera" && {isNull (uiNamespace getVariable ["ace_arsenal_display", displayNull])}},
    {[{axr_garageBusy = false; ["Open", true] spawn (uiNamespace getVariable "BIS_fnc_garage")}] call axr_fnc_garageFresh},
    [], 5, {axr_garageBusy = false}
] call CBA_fnc_waitUntilAndExecute;
