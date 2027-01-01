/*
 * axr_fnc_garageInit - vehicles in ACE's test mission (main menu, "ACE Arsenal"), as in the game's own Virtual Arsenal: a
 * switch at the top leads to the Vehicle Arsenal (addon vehicles) and back, TRY there puts the player into the vehicle (Mia 2026-12-26; until
 * 1.1.0 it was the game's Virtual Garage). Here: the place for the vehicle, hiding what stands around, the way back.
 * The vehicle outside is BIS_fnc_garage_center, as the game's garage named it.
 * Called once by axr_fnc_postInit. Any other mission: does nothing, axr_garage stays false.
 */
axr_garage = false;
if (isMultiplayer || {is3DEN} || {missionName != "Arsenal"} || {isNil "ace_arsenal_fnc_createTarget"} || {isNull player}) exitWith {};
if (isNil "axr_veh_fnc_open") exitWith {};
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
// nothing chosen yet: an empty object marks the place
BIS_fnc_garage_center = createVehicle ["Land_HelipadEmpty_F", axr_garagePos, [], 0, "CAN_COLLIDE"];
BIS_fnc_garage_center setPos axr_garagePos;
BIS_fnc_garage_center enableSimulation false;
call axr_fnc_targetWatch;
["init"] call axr_fnc_garageTime;
["ace_arsenal_displayOpened", {[axr_fnc_garageCrews, [true]] call CBA_fnc_execNextFrame}] call CBA_fnc_addEventHandler;   // after the mission's own
["ace_arsenal_displayClosed", {[false] call axr_fnc_garageCrews}] call CBA_fnc_addEventHandler;

// only the vehicle and its crew are in the picture (again when the ACE Arsenal of a crew member closes, axr_veh_fnc_dress). The camera is a mission
// object too: frozen, it shows the player's view
axr_garageHide = {
    params ["_center"];
    {
        _x enableSimulation false;
        _x hideObject true;
    } forEach (allMissionObjects "" + [player] - [_center, axr_veh_s getOrDefault ["camera", objNull], axr_veh_s getOrDefault ["light", objNull], curatorCamera, getAssignedCuratorLogic player, missionNamespace getVariable ["axr_zeusLogic", objNull], axr_veh_s getOrDefault ["anchor", objNull]] - crew _center);
    [true, _center] call axr_fnc_garageCrews;
};
// ACE makes a new soldier for every dead target, also while the window is open: out of the picture, until it closes (axr_veh_closed)
addMissionEventHandler ["EntityCreated", {
    params ["_entity"];
    if (isNil "axr_veh_s" || {!(_entity isKindOf "CAManBase")}) exitWith {};
    [{
        params ["_entity"];
        // the crew sits by now, somebody who is being dressed is the double
        if (isNil "axr_veh_s" || {isNull _entity} || {_entity == player} || {!isNull objectParent _entity} || {_entity == (axr_veh_s getOrDefault ["double", objNull])}) exitWith {};
        _entity hideObject true;
        _entity enableSimulation false;
    }, [_entity]] call CBA_fnc_execNextFrame;
}];
["axr_veh_opened", {
    params ["_display", "_mode", "_center"];
    if (_mode != "mission") exitWith {};
    [_center] call axr_garageHide;
    // the same switch as in ACE's Arsenal, in the same place; it leads back there
    private _here = _display ctrlCreate ["axr_ui_spaceArsenal", 9990112];
    _here ctrlAddEventHandler ["ButtonClick", {[ctrlParent (_this select 0)] call axr_fnc_garageBack; true}];
    private _there = _display ctrlCreate ["axr_ui_spaceGarage", 9990113];
    _there ctrlEnable false;
    axr_veh_s set ["space", [_here, _there]];
    // Zeus over it: closes, no TRY
    [{
        params ["_display", "_handle"];
        if (isNull _display) exitWith {[_handle] call CBA_fnc_removePerFrameHandler};
        if (!isNull findDisplay 312) then {_display closeDisplay 4};
    }, 0, _display] call CBA_fnc_addPerFrameHandler;
}] call CBA_fnc_addEventHandler;
// exit code: 1 TRY, 2 back to ACE's Arsenal, 3 the mission ends, 4 Zeus
["axr_veh_closed", {
    params ["_exit", "_record", "_mode"];
    if (_mode != "mission") exitWith {};
    // allMissionObjects leaves out who sits in a vehicle
    {
        _x enableSimulation true;
        _x hideObject false;
    } forEach (allMissionObjects "" + [player] + crew (missionNamespace getVariable ["BIS_fnc_garage_center", objNull]));
    [false] call axr_fnc_garageCrews;
    if (_exit == 3) exitWith {};
    [_record] call axr_fnc_garageNote;
    axr_garageBusy = true;
    switch (_exit) do {
        case 1: {[{axr_garageBusy = false; call axr_fnc_garageTry}] call axr_fnc_garageFresh};
        // outside stands only what was taken there with TRY (Mia 2027-01-01); the window remembers the vehicle (axr_garageCar)
        case 2: {[{axr_garageBusy = false; [player, player, true] call ace_arsenal_fnc_openBox}, false, true] call axr_fnc_garageFresh};
        default {[{axr_garageBusy = false}, true, true] call axr_fnc_garageFresh};
    };
}] call CBA_fnc_addEventHandler;
