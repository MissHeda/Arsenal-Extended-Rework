/*
 * axr_fnc_drone - TRY with a drone (Mia 2026-12-27): nobody can sit in it, so it gets its crew, the player stands at the start with their gear and
 * a terminal of their side, connected, and flies or drives it at once. Disconnecting (axr_fnc_targetWatch) and the way back take the
 * terminal away again, before ACE saves the gear.
 * Arguments: 0: drone <OBJECT> (default objNull: end)
 */
params [["_drone", objNull, [objNull]]];
if (isNull _drone) exitWith {
    if (isNil "axr_droneGps") exitWith {};
    axr_droneGps params ["_terminal", "_before"];
    axr_droneGps = nil;
    if (!isNull getConnectedUAV player) then {
        player action ["BackFromUAV", getConnectedUAV player];
        player connectTerminalToUAV objNull;
    };
    objNull remoteControl player;
    if (cameraOn != player) then {player switchCamera "INTERNAL"};
    if ((player getSlotItemName 612) == _terminal) then {
        player unlinkItem _terminal;
        if (_before != "") then {player linkItem _before};
    };
};
[] call axr_fnc_drone;
axr_droneOut = true;   // the pause menu leads back to the garage, also after the controls were released (axr_fnc_garagePause)
[{isNull (uiNamespace getVariable ["BIS_fnc_arsenal_cam", objNull])}, {
    params ["_drone"];
    if (isNull _drone) exitWith {};
    if (crew _drone isEqualTo [] || {player in _drone}) then {
        moveOut player;
        createVehicleCrew _drone;
    };
    player setVelocity [0, 0, 0];
    player setDir (axr_garageStart select 1);
    player setPosASL (axr_garageStart select 0);
    // a terminal reaches drones of its own side only
    private _side = side group player;
    private _group = createGroup [_side, true];
    (crew _drone) joinSilent _group;
    axr_garageOwn pushBackUnique _group;
    private _terminal = switch (_side) do {
        case west: {"B_UavTerminal"};
        case east: {"O_UavTerminal"};
        case independent: {"I_UavTerminal"};
        default {"C_UavTerminal"};
    };
    axr_droneGps = [_terminal, player getSlotItemName 612];
    player linkItem _terminal;
    private _fnc_seat = {["SwitchToUAVDriver", "SwitchToUAVGunner"] select (isNull driver _this)};
    [
        {!isNil "axr_droneGps" && {(player connectTerminalToUAV (_this select 0)) || {getConnectedUAV player == (_this select 0)}}},
        {params ["_drone", "_fnc_seat"]; axr_droneGps set [2, true]; player action [_drone call _fnc_seat, _drone]},
        [_drone, _fnc_seat], 5
    ] call CBA_fnc_waitUntilAndExecute;
}, [_drone], 5] call CBA_fnc_waitUntilAndExecute;
