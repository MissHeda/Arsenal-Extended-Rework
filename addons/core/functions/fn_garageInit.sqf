/*
 * axr_fnc_garageInit - vehicles in ACE's test mission (main menu, "ACE Arsenal"), as in the game's own Virtual Arsenal: a
 * switch at the top leads to the Virtual Garage and back, TRY there puts the player into the vehicle (Mia 2026-12-26).
 * The garage is the game's (BIS_fnc_garage). It takes a mission called "Arsenal" for its own, and ACE's has that name: its
 * switch, TRY and leaving the mission work there. Here: the place for the vehicle, hiding what stands around, the way back.
 * Called once by axr_fnc_postInit. Any other mission: does nothing, axr_garage stays false.
 */
axr_garage = false;
if (isMultiplayer || {is3DEN} || {missionName != "Arsenal"} || {isNil "ace_arsenal_fnc_createTarget"} || {isNull player}) exitWith {};
if !(isClass (configFile >> "RscDisplayGarage")) exitWith {};
axr_garage = true;
axr_garageBusy = false;
axr_garageCar = createHashMap;
axr_garageOwn = [];   // groups of our crews (drones); empty ones go
axr_garageStart = [getPosASL player, getDir player];
// 500 m from the player's start (it looks south, the soldiers stand there): room for a runway to the north, the way the garage
// turns its vehicles, with targets beside it (axr_fnc_rangeInit)
private _pos = (getPosATL player) vectorAdd [-400, 300, 0];
_pos set [2, 0];
axr_garagePos = _pos;
private _square = createVehicle ["VR_Area_01_square_4x4_grey_F", _pos, [], 0, "CAN_COLLIDE"];
_square setPos _pos;
// the garage puts its vehicle where its last one stood; the first time that is this empty object
BIS_fnc_garage_center = createVehicle ["Land_HelipadEmpty_F", _pos, [], 0, "CAN_COLLIDE"];
BIS_fnc_garage_center setPos _pos;
BIS_fnc_garage_center enableSimulation false;
call axr_fnc_rangeInit;
call axr_fnc_targetWatch;

[missionNamespace, "garageOpened", {
    params ["_display"];
    axr_garageGroups = allGroups;
    // only the vehicle and its crew are in the picture
    private _center = missionNamespace getVariable ["BIS_fnc_arsenal_center", objNull];
    {
        _x enableSimulation false;
        _x hideObject true;
    } forEach (allMissionObjects "" - [_center] - crew _center);
    true call axr_rangeHide;
    // the switch leads back to ACE's Arsenal, not to the game's, and so does "Close" (Mia 2026-12-27)
    {
        private _button = _display displayCtrl _x;
        _button ctrlRemoveAllEventHandlers "ButtonClick";
        _button ctrlAddEventHandler ["ButtonClick", {[ctrlParent (_this select 0)] call axr_fnc_garageBack; true}];
    } forEach [26803, 44346];
}] call BIS_fnc_addScriptedEventHandler;
[missionNamespace, "garageClosed", {
    call axr_fnc_garageNote;
    // the garage makes a group each time it opens and one per crew it moves to another vehicle, and leaves them behind
    {if (units _x isEqualTo [] && {!(_x in axr_garageGroups) || {_x in axr_garageOwn}}) then {deleteGroup _x}} forEach allGroups;
    private _own = missionNamespace getVariable ["BIS_fnc_arsenal_group", grpNull];
    if (!isNull _own && {units _own isEqualTo []}) then {deleteGroup _own};
    // TRY has the player in the vehicle by now, and allMissionObjects leaves out who sits in one
    {
        _x enableSimulation true;
        _x hideObject false;
    } forEach (allMissionObjects "" + [player] + crew (missionNamespace getVariable ["BIS_fnc_garage_center", objNull]));
    false call axr_rangeHide;
}] call BIS_fnc_addScriptedEventHandler;
