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
axr_droneOut = false;   // TRY with a drone, not back yet
axr_targets = [];
// one place for every vehicle, where Mia marked it (2026-12-27): 47 m south-east of the player's start. Its square on the ground is a simple
// object, only such a one takes a scale (axr_fnc_garagePlace)
axr_garagePos = (getPosATL player) vectorAdd [32.5, -34.5, 0];
axr_garagePos set [2, 0];
axr_garagePad = createSimpleObject ["VR_Area_01_square_4x4_grey_F", AGLToASL axr_garagePos, true];
axr_garagePad setPosATL axr_garagePos;
(boundingBoxReal axr_garagePad) params ["_low", "_high"];
axr_garagePadSize = (_high select 0) - (_low select 0);
axr_garagePad setObjectScale (8 / axr_garagePadSize);
// the garage puts its vehicle where its last one stood; the first time that is this empty object
BIS_fnc_garage_center = createVehicle ["Land_HelipadEmpty_F", axr_garagePos, [], 0, "CAN_COLLIDE"];
BIS_fnc_garage_center setPos axr_garagePos;
BIS_fnc_garage_center enableSimulation false;
call axr_fnc_targetWatch;
["ace_arsenal_displayOpened", {[axr_fnc_garageCrews, [true]] call CBA_fnc_execNextFrame}] call CBA_fnc_addEventHandler;   // after the mission's own
["ace_arsenal_displayClosed", {[false] call axr_fnc_garageCrews}] call CBA_fnc_addEventHandler;

[missionNamespace, "garageOpened", {
    params ["_display"];
    axr_garageGroups = allGroups;
    // only the vehicle and its crew are in the picture
    private _center = missionNamespace getVariable ["BIS_fnc_arsenal_center", objNull];
    {
        _x enableSimulation false;
        _x hideObject true;
    } forEach (allMissionObjects "" - [_center, curatorCamera, getAssignedCuratorLogic player, missionNamespace getVariable ["axr_zeusLogic", objNull]] - crew _center);
    [true, _center] call axr_fnc_garageCrews;
    // the switch leads back to ACE's Arsenal, not to the game's, and so does "Close" (Mia 2026-12-27)
    {
        private _button = _display displayCtrl _x;
        _button ctrlRemoveAllEventHandlers "ButtonClick";
        _button ctrlAddEventHandler ["ButtonClick", {[ctrlParent (_this select 0)] call axr_fnc_garageBack; true}];
    } forEach [26803, 44346];
    // the garage locks TRY for drones, nobody could sit in one: axr_fnc_drone
    [{
        params ["_args", "_handle"];
        _args params ["_display", "_try"];
        if (isNull _display) exitWith {
            [_handle] call CBA_fnc_removePerFrameHandler;
            // Zeus opened over the garage: as in axr_fnc_tick
            if (!isNull (uiNamespace getVariable ["BIS_fnc_arsenal_cam", objNull])) then {
                axr_garageBusy = true;   // no TRY
                with uiNamespace do {["Exit", [displayNull, 2]] call BIS_fnc_garage};
                axr_garageBusy = false;
            };
        };
        if (!isNull findDisplay 312 && {!axr_garageBusy}) exitWith {
            axr_garageBusy = true;
            _display closeDisplay 2;
            [{axr_garageBusy = false}] call CBA_fnc_execNextFrame;
        };
        if (!ctrlEnabled _try && {getNumber (configOf (missionNamespace getVariable ["BIS_fnc_arsenal_center", objNull]) >> "isUAV") > 0}) then {_try ctrlEnable true};
    }, 0, [_display, _display displayCtrl 44347]] call CBA_fnc_addPerFrameHandler;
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
    [false] call axr_fnc_garageCrews;
    // the garage puts every vehicle where the last one stood: to its place, its wheels in the middle
    private _car = missionNamespace getVariable ["BIS_fnc_garage_center", objNull];
    if (_car isKindOf "AllVehicles") then {
        [_car] call axr_fnc_garagePlace;
        // TRY (the way back to the Arsenal sets axr_garageBusy): nobody can sit in a drone
        if (!axr_garageBusy && {getNumber (configOf _car >> "isUAV") > 0}) then {[_car] call axr_fnc_drone};
    };
}] call BIS_fnc_addScriptedEventHandler;
