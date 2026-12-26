/*
 * axr_fnc_garageBack - from the garage to ACE's Arsenal. ACE opens it only for a player on foot: out of the vehicle, back to
 * the start, the vehicle back to its place.
 * Arguments: 0: display of the garage <DISPLAY>
 */
params [["_display", displayNull, [displayNull]]];
if (isNull _display) exitWith {};
_display closeDisplay 2;
private _vehicle = objectParent player;
if (!isNull _vehicle) then {
    moveOut player;
    _vehicle setVelocity [0, 0, 0];
    _vehicle setVectorUp [0, 0, 1];
    _vehicle setPos axr_garagePos;
    player setVelocity [0, 0, 0];
    player setDir (axr_garageStart select 1);
    player setPosASL (axr_garageStart select 0);
};
[
    {isNull (uiNamespace getVariable ["BIS_fnc_arsenal_cam", objNull]) && {isNull objectParent player}},
    {[player, player, true] call ace_arsenal_fnc_openBox},
    [], 5
] call CBA_fnc_waitUntilAndExecute;
