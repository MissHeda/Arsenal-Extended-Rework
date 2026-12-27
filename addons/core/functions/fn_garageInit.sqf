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
// the places of the vehicles (axr_fnc_garageSpot) in a row to the east: ground vehicles 54 m from the player's start, helicopters 150 m
// further, planes another 200 m (Mia 2026-12-27). All look north, to their targets (axr_fnc_rangeInit). In the order helicopter, plane, others
axr_garageSpots = [[200, 20, 0], [400, 20, 0], [50, 20, 0]] apply {
    private _at = (getPosATL player) vectorAdd _x;
    _at set [2, 0];
    _at
};
axr_garagePads = [];
{
    private _pad = createSimpleObject ["VR_Area_01_square_4x4_grey_F", AGLToASL _x, true];   // only such an object takes a scale
    _pad setPosATL _x;
    axr_garagePads pushBack _pad;
    (boundingBoxReal _pad) params ["_low", "_high"];
    axr_garagePadSize = (_high select 0) - (_low select 0);
    _pad setObjectScale (10 / axr_garagePadSize);
    private _marker = createMarkerLocal [format ["axr_spot_%1", _forEachIndex], _x];
    _marker setMarkerTypeLocal "mil_start";
    private _kind = ["EdSubcat_Helicopters", "EdSubcat_Planes", "EdSubcat_Cars"] select _forEachIndex;
    _marker setMarkerTextLocal getText (configFile >> "CfgEditorSubcategories" >> _kind >> "displayName");
} forEach axr_garageSpots;
axr_garagePos = axr_garageSpots select 2;   // the garage begins with a ground vehicle
// the garage puts its vehicle where its last one stood; the first time that is this empty object
BIS_fnc_garage_center = createVehicle ["Land_HelipadEmpty_F", axr_garagePos, [], 0, "CAN_COLLIDE"];
BIS_fnc_garage_center setPos axr_garagePos;
BIS_fnc_garage_center enableSimulation false;
call axr_fnc_rangeInit;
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
        if (isNull _display) exitWith {[_handle] call CBA_fnc_removePerFrameHandler};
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
    // the garage puts every vehicle where the last one stood: to the place of its kind
    private _car = missionNamespace getVariable ["BIS_fnc_garage_center", objNull];
    if (_car isKindOf "AllVehicles") then {
        [_car] call axr_fnc_garagePlace;
        // TRY (the way back to the Arsenal sets axr_garageBusy): nobody can sit in a drone
        if (!axr_garageBusy && {getNumber (configOf _car >> "isUAV") > 0}) then {[_car] call axr_fnc_drone};
    };
}] call BIS_fnc_addScriptedEventHandler;
