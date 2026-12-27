// Phase zeus, in ACE's own test mission: Arsenal and garage with Zeus open, one vehicle of every kind at its place, drones (Mia 2026-12-27)
private _fnc_until = {
    params ["_code", ["_max", 40]];
    private _t = diag_tickTime;
    waitUntil {uiSleep 0.05; (call _code) || {diag_tickTime - _t > _max}};
    call _code
};
private _fnc_ace = {!isNull (call axrtest_display) && {!isNull (axr_ars getOrDefault ["display", displayNull])}};
private _fnc_noAce = {isNil "ace_arsenal_camera" && {isNull (uiNamespace getVariable ["ace_arsenal_display", displayNull])}};
private _fnc_screen = {uiNamespace getVariable ["BIS_fnc_arsenal_display", displayNull]};
private _fnc_garage = {!isNull (uiNamespace getVariable ["BIS_fnc_arsenal_cam", objNull]) && {!isNull (uiNamespace getVariable ["BIS_fnc_arsenal_display", displayNull])} && {(missionNamespace getVariable ["BIS_fnc_arsenal_center", objNull]) isKindOf "AllVehicles"} && {!((missionNamespace getVariable ["BIS_fnc_arsenal_center", player]) isKindOf "CAManBase")}};
private _fnc_noGarage = {isNull (uiNamespace getVariable ["BIS_fnc_arsenal_cam", objNull]) && {isNull (call _fnc_screen)}};
private _fnc_state = {
    format [
        "STATE %1: displays %2, curatorCamera %3, view at %4, player at %5 in '%6', cameraOn %7, ace cam %8, bis cam %9, busy %10", _this,
        allDisplays apply {ctrlIDD _x}, [curatorCamera, getPosASL curatorCamera], (AGLToASL positionCameraToWorld [0, 0, 0]) apply {round _x}, (getPosASL player) apply {round _x}, typeOf objectParent player,
        cameraOn, !isNil "ace_arsenal_camera", !isNull (uiNamespace getVariable ["BIS_fnc_arsenal_cam", objNull]), missionNamespace getVariable ["axr_garageBusy", false]
    ] call axrtest_log;
};
private _fnc_zeus = {!isNull findDisplay 312 && {!isNull curatorCamera}};
private _fnc_at = {(getPosASL _this) distance2D (AGLToASL positionCameraToWorld [0, 0, 0])};
[[_fnc_ace] call _fnc_until, "ACE's Arsenal opens by itself"] call axrtest_check;
[{!isNull getAssignedCuratorLogic player}, 20] call _fnc_until;
// ----- Zeus is there -----
private _own = !isNull getAssignedCuratorLogic player;
[_own, "Zeus is on by itself"] call axrtest_check;
if (!_own) then {
    ["ace_zeus_createZeus", [player]] call CBA_fnc_localEvent;
    [{!isNull getAssignedCuratorLogic player}, 10] call _fnc_until;
};
private _zeus = getAssignedCuratorLogic player;
format ["zeus %1, addons %2 of %3, editable %4", _zeus, count curatorAddons _zeus, count ("true" configClasses (configFile >> "CfgPatches")), count curatorEditableObjects _zeus] call axrtest_log;

// ----- A: Zeus opens while the Arsenal is open -----
openCuratorInterface;
[_fnc_zeus, 5] call _fnc_until;
uiSleep 1;
"A1 Zeus over the Arsenal" call _fnc_state;
"200_ze_over" call axrtest_shot;
private _d = call axrtest_display;
format ["A: display null %1, noted null %2", isNull _d, isNull (axr_ars getOrDefault ["display", displayNull])] call axrtest_log;
[[_fnc_noAce, 5] call _fnc_until, "A: the Arsenal closes, its camera is gone"] call axrtest_check;
uiSleep 1;
"A2 Arsenal closed" call _fnc_state;
[allMissionObjects "CAManBase" findIf {isObjectHidden _x} < 0, "A: the targets are back"] call axrtest_check;
[curatorEditableObjects _zeus isEqualTo [], "Zeus shows nothing of the mission", str count curatorEditableObjects _zeus] call axrtest_check;
"201_ze_closed" call axrtest_shot;
if (isNull findDisplay 312) then {openCuratorInterface; [_fnc_zeus, 5] call _fnc_until};
uiSleep 1;

// ----- B: the Arsenal from Zeus -----
[call _fnc_zeus, "Zeus is open"] call axrtest_check;
"B1 Zeus" call _fnc_state;
"202_ze_zeus" call axrtest_shot;
private _cur = getPosASL curatorCamera;
isNil {[player, player, true] call ace_arsenal_fnc_openBox};
[[_fnc_ace, 15] call _fnc_until, "B: the Arsenal opens from Zeus"] call axrtest_check;
uiSleep 2;
"B2 Arsenal from Zeus" call _fnc_state;
[(player call _fnc_at) < 12, "B: the Arsenal shows the player", str (player call _fnc_at)] call axrtest_check;
"203_ze_ars" call axrtest_shot;
(call axrtest_display) closeDisplay 2;
[[_fnc_noAce, 5] call _fnc_until, "B: closed"] call axrtest_check;
uiSleep 1;
"B3 back in Zeus" call _fnc_state;
[call _fnc_zeus && {_cur distance (AGLToASL positionCameraToWorld [0, 0, 0]) < 3}, "B: Zeus again, where it was"] call axrtest_check;
"204_ze_back" call axrtest_shot;

// ----- C: the garage from there, TRY, back -----
isNil {[player, player, true] call ace_arsenal_fnc_openBox};
[_fnc_ace, 15] call _fnc_until;
uiSleep 1;
isNil {call axr_fnc_garageOpen};
[[_fnc_garage, 90] call _fnc_until, "C: the garage opens"] call axrtest_check;
uiSleep 2;
"C1 garage" call _fnc_state;
"205_ze_garage" call axrtest_shot;
private _fnc_pick = {
    params ["_tab", "_part"];
    private _list = (call _fnc_screen) displayCtrl (960 + _tab);
    private _i = -1;
    for "_n" from 0 to lbSize _list - 1 do {if (_i < 0 && {_part in toLower (_list lbData _n)}) then {_i = _n}};
    if (_i < 0) exitWith {format ["no %1 in list %2", _part, _tab] call axrtest_log; objNull};
    isNil {with uiNamespace do {["TabSelectLeft", [[] call (missionNamespace getVariable "axrtest_screen"), _tab]] call BIS_fnc_garage}};
    uiSleep 0.3;
    _list lbSetCurSel _i;
    uiSleep 1.5;
    missionNamespace getVariable ["BIS_fnc_arsenal_center", objNull]
};
axrtest_screen = _fnc_screen;
{
    _x params ["_tab", "_part", "_what"];
    if !(call _fnc_garage) then {
        isNil {call axr_fnc_garageOpen};
        [[_fnc_garage, 40] call _fnc_until, _what + ": the garage opens"] call axrtest_check;
        uiSleep 1;
    };
    if (_forEachIndex == 2) then {
        openCuratorInterface;
        uiSleep 2;
        (_what + ": Zeus over the garage") call _fnc_state;
        [call _fnc_noGarage && {!axr_garageBusy} && {call _fnc_zeus}, "Zeus over the garage: it is closed"] call axrtest_check;
        isNil {call axr_fnc_garageOpen};
        [[_fnc_garage, 40] call _fnc_until, "and opens again"] call axrtest_check;
        uiSleep 1;
    };
    private _v = [_tab, _part] call _fnc_pick;
    if (isNull _v) then {continue};
    private _try = (call _fnc_screen) displayCtrl 44347;
    [ctrlEnabled _try, _what + ": TRY can be clicked", ctrlText _try] call axrtest_check;
    isNil {with uiNamespace do {["buttonTry", [[] call (missionNamespace getVariable "axrtest_screen")]] call BIS_fnc_garage}};
    [_fnc_noGarage, 10] call _fnc_until;
    uiSleep 3;
    (_what + ": TRY") call _fnc_state;
    _v = missionNamespace getVariable ["BIS_fnc_garage_center", objNull];
    private _uav = getNumber (configOf _v >> "isUAV") > 0;
    format ["%1 %2 at %3 from the start %4, dir %5, crew %6, uav %7, terminal %8, connected %9, control %10", _what, typeOf _v, getPosATL _v, ((getPosATL _v) vectorDiff [4271.28, 4170.25, 0]) apply {round _x}, getDir _v, crew _v apply {[typeOf _x, side _x]}, _uav, player getSlotItemName 612, getConnectedUAV player, UAVControl _v] call axrtest_log;
    private _feet = boundingBoxReal [_v, "LandContact"];
    private _pad = axr_garagePad;
    [abs ((getDir _v - ([0, 90] select (_v isKindOf "Plane")) + 540) % 360 - 180) < 2, _what + ": looks the right way", str getDir _v] call axrtest_check;
    private _middle = _v modelToWorld [((_feet select 0 select 0) + (_feet select 1 select 0)) / 2, ((_feet select 0 select 1) + (_feet select 1 select 1)) / 2, 0];
    [_middle distance2D _pad < 0.3, _what + ": in the middle of its square", str [_middle distance2D _pad, getObjectScale _pad, boundingBoxReal _pad, boundingBoxReal _v, _feet]] call axrtest_check;
    if (_uav) then {
        [(getPosASL player) distance (axr_garageStart select 0) < 0.5, _what + ": the player stands at the start"] call axrtest_check;
        [getConnectedUAV player == _v && {(UAVControl _v) select 0 == player} && {cameraOn == _v}, _what + ": the player flies the drone", str [getConnectedUAV player, UAVControl _v, cameraOn]] call axrtest_check;
    } else {
        [objectParent player == _v && {cameraOn == _v}, _what + ": the player sits in it"] call axrtest_check;
    };
    [isNull findDisplay 312, _what + ": no Zeus over it"] call axrtest_check;
    ("21" + str _forEachIndex + "_ze_" + _what) call axrtest_shot;
    if (_uav) then {
        // controls released: the pause menu still leads to the garage
        player action ["BackFromUAV", _v];
        uiSleep 2;
        private _pause = (findDisplay 46) createDisplay "RscDisplayInterrupt";
        uiSleep 1;
        format ["%1 released: connected %2, button '%3'", _what, getConnectedUAV player, ctrlText (_pause displayCtrl 104)] call axrtest_log;
        [ctrlText (_pause displayCtrl 104) == localize "STR_A3_Garage", _what + ": controls released, the pause menu names the garage"] call axrtest_check;
        _pause closeDisplay 2;
        uiSleep 0.5;
        player connectTerminalToUAV objNull;
        uiSleep 2;
        [cameraOn == player && {!("UavTerminal" in (player getSlotItemName 612))}, _what + ": disconnected, the terminal is gone", str [cameraOn, player getSlotItemName 612]] call axrtest_check;
        ("21" + str _forEachIndex + "b_ze_" + _what) call axrtest_shot;
    };
} forEach [[0, "mrap_01", "car"], [2, "heli", "heli"], [3, "plane", "jet"], [2, "uav_01", "quad"], [3, "uav_02", "wingdrone"], [0, "ugv_01", "ugv"], [1, "mbt", "tank"]];

// ----- back to the Arsenal, the terminal is gone -----
isNil {call axr_fnc_garageOpen};
[[_fnc_garage, 40] call _fnc_until, "the garage opens again"] call axrtest_check;
uiSleep 1;
[!("UavTerminal" in (player getSlotItemName 612)), "the drone terminal is gone", player getSlotItemName 612] call axrtest_check;
isNil {[call _fnc_screen] call axr_fnc_garageBack};
[[_fnc_ace, 20] call _fnc_until, "back to ACE's Arsenal"] call axrtest_check;
uiSleep 1;
"D1 back" call _fnc_state;
(call axrtest_display) closeDisplay 2;
[_fnc_noAce, 5] call _fnc_until;

// ----- what belongs to the mission cannot be deleted, what Zeus places can -----
openCuratorInterface;
[_fnc_zeus, 5] call _fnc_until;
uiSleep 1;
private _tree = (findDisplay 312) displayCtrl 270;
format ["Zeus tree of units: %1 factions: %2", _tree tvCount [], ([1, _tree tvCount []] call {private _r = []; for "_i" from 0 to (_this select 1) - 1 do {_r pushBack (_tree tvText [_i])}; _r})] call axrtest_log;
private _car = "B_MRAP_01_F" createVehicle ((getPosATL player) vectorAdd [0, -60, 0]);
createVehicleCrew _car;
_zeus addCuratorEditableObjects [[_car], true];
uiSleep 3;
private _can = curatorEditableObjects _zeus;
axr_zeusObjects = true;
uiSleep 2;
_can = curatorEditableObjects _zeus;
[axr_targets findIf {!((_x get "object") in _can)} < 0 && {!(player in _can)}, "with the setting the targets can be edited", str [count axr_targets, count _can]] call axrtest_check;
axr_zeusObjects = false;
uiSleep 2;
[axr_targets findIf {(_x get "object") in curatorEditableObjects _zeus} < 0 && {_car in curatorEditableObjects _zeus}, "without it they are gone, what Zeus placed stays"] call axrtest_check;
"220_ze_zeus" call axrtest_shot;
// the crew of a vehicle Zeus placed does not float in the Arsenal's picture
isNil {[player, player, true] call ace_arsenal_fnc_openBox};
[_fnc_ace, 15] call _fnc_until;
uiSleep 1;
[isObjectHidden _car && {(crew _car) findIf {!isObjectHidden _x} < 0}, "a vehicle of Zeus is hidden with its crew"] call axrtest_check;
(call axrtest_display) closeDisplay 2;
[_fnc_noAce, 5] call _fnc_until;
uiSleep 1;
[!isObjectHidden _car && {(crew _car) findIf {isObjectHidden _x} < 0}, "and shown again"] call axrtest_check;
"E1 end" call _fnc_state;
