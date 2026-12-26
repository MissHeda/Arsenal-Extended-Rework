/*
 * axr_fnc_garageOpen - from ACE's Arsenal, or from the pause menu while the player sits in a vehicle, to the vehicles.
 * Only in ACE's test mission (axr_fnc_garageInit).
 */
if !(missionNamespace getVariable ["axr_garage", false]) exitWith {};
private _display = axr_ars getOrDefault ["display", displayNull];
if (!isNull _display) then {
    // ACE saves the loadout when its Arsenal leaves the mission; from the garage it could not
    profileNamespace setVariable ["ace_arsenal_missionLastLoadout", [player] call CBA_fnc_getLoadout];
    _display closeDisplay 2;
};
private _vehicle = objectParent player;
if (!isNull _vehicle) then {BIS_fnc_garage_center = _vehicle};
if (isNull (missionNamespace getVariable ["BIS_fnc_garage_center", objNull])) then {   // the vehicle is gone
    BIS_fnc_garage_center = createVehicle ["Land_HelipadEmpty_F", axr_garagePos, [], 0, "CAN_COLLIDE"];
    BIS_fnc_garage_center setPos axr_garagePos;
    BIS_fnc_garage_center enableSimulation false;
};
[
    {isNil "ace_arsenal_camera" && {isNull (uiNamespace getVariable ["ace_arsenal_display", displayNull])}},
    {["Open", true] spawn (uiNamespace getVariable "BIS_fnc_garage")},
    [], 5
] call CBA_fnc_waitUntilAndExecute;
