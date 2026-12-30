/*
 * axr_fnc_garageOpen - from ACE's Arsenal, or from the pause menu while the player sits in a vehicle, to the vehicles. The
 * vehicle outside goes meanwhile (axr_fnc_garageFresh): it stood in the copy of the window and shook it. An open Zeus closes: it would lie over the vehicle after TRY. Only in ACE's test mission (axr_fnc_garageInit).
 */
if (!(missionNamespace getVariable ["axr_garage", false]) || {missionNamespace getVariable ["axr_garageBusy", false]}) exitWith {};
axr_garageBusy = true;
"axr_veh" cutText ["", "BLACK FADED", 10];   // between the two windows the player's own view was seen (axr_veh_fnc_tick ends it)
[] call axr_fnc_drone;   // the terminal goes before the loadout is saved
private _display = axr_ars getOrDefault ["display", displayNull];
if (!isNull _display) then {
    // ACE saves the loadout when its Arsenal leaves the mission; from the garage it could not
    profileNamespace setVariable ["ace_arsenal_missionLastLoadout", [player] call CBA_fnc_getLoadout];
    _display closeDisplay 2;
};
[
    {
        if (!isNil "ace_arsenal_camera" || {!isNull (uiNamespace getVariable ["ace_arsenal_display", displayNull])}) exitWith {false};
        private _zeus = findDisplay 312;
        if (!isNull _zeus) then {_zeus closeDisplay 2};
        isNull _zeus && {isNull curatorCamera}
    },
    {[{axr_garageBusy = false; [objNull, createHashMapFromArray [["mode", "mission"], ["pos", AGLToASL axr_garagePos], ["record", axr_garageCar getOrDefault ["record", createHashMap]]]] call axr_veh_fnc_open}, false, true] call axr_fnc_garageFresh},
    [], 5, {axr_garageBusy = false; "axr_veh" cutText ["", "PLAIN"]}
] call CBA_fnc_waitUntilAndExecute;
