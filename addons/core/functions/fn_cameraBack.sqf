/*
 * axr_fnc_cameraBack - gives the Arsenal its camera back when another script took it.
 * A script that starts or ends a picture-in-picture camera (cameraEffect with a render target: magnifiers, scopes with
 * their own picture) also ends the main camera of the game: the Arsenal then shows the player's own view with the HUD
 * (Mia 2026-12-23, after TRY and back; the same with plain ACE). The camera is lost when the view stands somewhere else
 * than ACE's camera for a tenth of a second. Called every frame by axr_fnc_tick.
 */
private _cam = missionNamespace getVariable ["ace_arsenal_camera", objNull];
if (isNull _cam || {(AGLToASL positionCameraToWorld [0, 0, 0]) distance (getPosASL _cam) < 0.2}) exitWith {axr_ars deleteAt "camLost"};
private _since = axr_ars getOrDefault ["camLost", diag_tickTime, true];
if (diag_tickTime - _since < 0.1) exitWith {};
_cam cameraEffect ["internal", "back"];
axr_ars set ["camLost", diag_tickTime];
