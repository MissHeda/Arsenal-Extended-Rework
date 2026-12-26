// Phase garage, in ACE's own test mission: the switch to the vehicles and back (Mia 2026-12-26)
private _fnc_until = {
    params ["_code", ["_max", 40]];
    private _t = diag_tickTime;
    waitUntil {uiSleep 0.05; (call _code) || {diag_tickTime - _t > _max}};
    call _code
};
private _fnc_ace = {!isNull (call axrtest_display) && {!isNull (axr_ars getOrDefault ["display", displayNull])}};
private _fnc_garage = {!isNull (uiNamespace getVariable ["BIS_fnc_arsenal_cam", objNull]) && {!isNull (uiNamespace getVariable ["BIS_fnc_arsenal_display", displayNull])} && {(missionNamespace getVariable ["BIS_fnc_arsenal_center", objNull]) isKindOf "AllVehicles"} && {!((missionNamespace getVariable ["BIS_fnc_arsenal_center", player]) isKindOf "CAManBase")}};
private _fnc_screen = {uiNamespace getVariable ["BIS_fnc_arsenal_display", displayNull]};
private _fnc_vehicles = {{!(_x isKindOf "CAManBase") && {!((typeOf _x) select [0, 5] == "Land_")}} count (allMissionObjects "AllVehicles")};
format ["garage mission %1 world %2 axr_garage %3 player %4 dir %5", missionName, worldName, axr_garage, getPosASL player, getDir player] call axrtest_log;
[axr_garage, "ACE's test mission is known"] call axrtest_check;
[[_fnc_ace] call _fnc_until, "ACE's Arsenal opens by itself"] call axrtest_check;
sleep 1.5;
private _d = call axrtest_display;
private _space = axr_ars getOrDefault ["space", []];
[count _space == 2 && {_space findIf {!ctrlShown _x} < 0}, "the switch is there"] call axrtest_check;
private _places = _space apply {ctrlPosition _x};
// nothing of ACE or of ours below it
private _over = [];
{
    private _c = _x;
    if (ctrlShown _c && {isNull ctrlParentControlsGroup _c} && {!(_c in _space)} && {ctrlFade _c < 1}) then {
        (ctrlPosition _c) params ["_x0", "_y0", "_w", "_h"];
        {
            _x params ["_a", "_b", "_cw", "_ch"];
            if (_w < safeZoneW * 0.9 && {_x0 < _a + _cw - pixelW} && {_x0 + _w > _a + pixelW} && {_y0 < _b + _ch - pixelH} && {_y0 + _h > _b + pixelH}) then {_over pushBackUnique [ctrlIDC _c, ctrlClassName _c, ctrlPosition _c]};
        } forEach _places;
    };
} forEach allControls _d;
[_over isEqualTo [], "nothing lies below the switch", str _over] call axrtest_check;
"110_ga_arsenal" call axrtest_shot;
isNil {[_d] call ace_arsenal_fnc_buttonHide};
sleep 0.4;
[_space findIf {ctrlShown _x} < 0, "gone with ACE's interface"] call axrtest_check;
isNil {[_d] call ace_arsenal_fnc_buttonHide};
sleep 0.4;
[_space findIf {!ctrlShown _x} < 0, "back with ACE's interface"] call axrtest_check;

// ----- to the vehicles -----
private _start = getPosASL player;
player addWeapon "hgun_P07_F";
private _had = getUnitLoadout player;
isNil {call axr_fnc_garageOpen};
[[_fnc_garage, 90] call _fnc_until, "the garage opens"] call axrtest_check;
sleep 2;
private _g = call _fnc_screen;
private _group = _g displayCtrl 27903;
private _at = [26603, 26604] apply {private _p = ctrlPosition (_g displayCtrl _x); private _q = ctrlPosition _group; [(_p select 0) + (_q select 0), (_p select 1) + (_q select 1), _p select 2, _p select 3]};
private _far = 0;
{
    private _i = _forEachIndex;
    {_far = _far max abs (_x - ((_places select _i) select _forEachIndex))} forEach _x;
} forEach _at;
[ctrlShown _group && {_far < 2 * pixelW}, "the garage has its switch, in the same place", str [_at, _places]] call axrtest_check;
[ctrlEnabled (_g displayCtrl 26803) && {!ctrlEnabled (_g displayCtrl 26804)}, "its Arsenal side can be clicked"] call axrtest_check;
[isObjectHidden player && {allMissionObjects "CAManBase" findIf {!isObjectHidden _x && {isNull objectParent _x}} < 0}, "player and targets are hidden"] call axrtest_check;
"111_ga_garage" call axrtest_shot;
// one of every kind
{
    private _list = _g displayCtrl (960 + _x);
    format ["garage list %1: %2 rows", _x, lbSize _list] call axrtest_log;
} forEach [0, 1, 2, 3, 4, 5];
private _fnc_pick = {
    params ["_tab", "_part"];
    private _list = _g displayCtrl (960 + _tab);
    private _i = -1;
    for "_n" from 0 to lbSize _list - 1 do {if (_i < 0 && {_part in toLower (_list lbData _n)}) then {_i = _n}};
    if (_i < 0) then {_i = 0};
    isNil {with uiNamespace do {["TabSelectLeft", [_g, _tab]] call BIS_fnc_garage}};
    sleep 0.3;
    _list lbSetCurSel _i;
    sleep 1.5;
    missionNamespace getVariable ["BIS_fnc_arsenal_center", objNull]
};
private _v = [2, "heli"] call _fnc_pick;
[_v isKindOf "Helicopter" && {!isObjectHidden _v}, "a helicopter is shown", typeOf _v] call axrtest_check;
_v = [0, "mrap_01"] call _fnc_pick;
[_v isKindOf "Car" && {!isObjectHidden _v}, "a car is shown", typeOf _v] call axrtest_check;
"112_ga_car" call axrtest_shot;
private _count = call _fnc_vehicles;

// ----- TRY -----
private _try = _g displayCtrl 44347;
[ctrlEnabled _try || {(allControls _g) findIf {ctrlText _x == localize "STR_A3_RscDisplayArsenal_ButtonTry" && {ctrlEnabled _x}} >= 0}, "TRY can be clicked", ctrlText _try] call axrtest_check;
isNil {with uiNamespace do {["buttonTry", [_g]] call BIS_fnc_garage}};
[[{!isNull objectParent player}, 15] call _fnc_until, "TRY: the player sits in the vehicle", str [typeOf objectParent player, typeOf _v]] call axrtest_check;
sleep 2;
[!isObjectHidden _v && {simulationEnabled _v} && {allMissionObjects "CAManBase" findIf {isObjectHidden _x} < 0}, "everything is back outside"] call axrtest_check;
[(getUnitLoadout player) isEqualTo _had, "the player keeps the gear"] call axrtest_check;
"113_ga_try" call axrtest_shot;
// it drives
[!isObjectHidden player && {simulationEnabled player}, "the player in the seat is not frozen", str [isObjectHidden player, simulationEnabled player, player in allMissionObjects ""]] call axrtest_check;
_v engineOn true;
private _p0 = getPosASL _v;
_v setVelocityModelSpace [0, 8, 0];
sleep 1;
[(getPosASL _v) distance _p0 > 1, "it moves", str ((getPosASL _v) distance _p0)] call axrtest_check;
_v setVelocity [0, 0, 0];
// pause menu: its button leads to the garage
private _pause = (findDisplay 46) createDisplay "RscDisplayInterrupt";
uiSleep 1;
[ctrlText (_pause displayCtrl 104) == localize "STR_A3_Garage", "pause menu in the vehicle names the garage", ctrlText (_pause displayCtrl 104)] call axrtest_check;
_pause closeDisplay 2;
uiSleep 0.5;
isNil {call axr_fnc_garageOpen};
[[_fnc_garage] call _fnc_until, "garage again, out of the vehicle's seat"] call axrtest_check;
sleep 1.5;
private _anew = missionNamespace getVariable ["BIS_fnc_arsenal_center", objNull];
[isNull _v && {typeOf _anew == "B_MRAP_01_F"} && {!isObjectHidden _anew} && {!isEngineOn _anew}, "with the same kind of vehicle, a new one", typeOf _anew] call axrtest_check;
"114_ga_again" call axrtest_shot;

// ----- back to the Arsenal -----
_g = call _fnc_screen;
isNil {[_g] call axr_fnc_garageBack};
[[_fnc_ace] call _fnc_until, "back to ACE's Arsenal"] call axrtest_check;
sleep 1.5;
[isNull objectParent player && {!isObjectHidden player} && {(getPosASL player) distance _start < 0.5}, "the player stands at the start, visible", str [_start, getPosASL player]] call axrtest_check;
[(getUnitLoadout player) isEqualTo _had, "with the same gear"] call axrtest_check;
"115_ga_back" call axrtest_shot;
// back and forth: nothing piles up
for "_i" from 1 to 3 do {
    isNil {call axr_fnc_garageOpen};
    [_fnc_garage] call _fnc_until;
    sleep 0.5;
    isNil {[call _fnc_screen] call axr_fnc_garageBack};
    [_fnc_ace] call _fnc_until;
    sleep 0.5;
};
[call _fnc_ace && {(call _fnc_vehicles) == _count}, "three times back and forth: still one vehicle", str [_count, call _fnc_vehicles]] call axrtest_check;
// closed: walking around, the vehicle stays
(call axrtest_display) closeDisplay 2;
sleep 1.5;
_v = missionNamespace getVariable ["BIS_fnc_garage_center", objNull];
[!isObjectHidden player && {!isObjectHidden _v} && {_v isKindOf "Car"} && {allMissionObjects "CAManBase" findIf {isObjectHidden _x} < 0}, "Arsenal closed: all is there, also the vehicle"] call axrtest_check;
"116_ga_out" call axrtest_shot;
