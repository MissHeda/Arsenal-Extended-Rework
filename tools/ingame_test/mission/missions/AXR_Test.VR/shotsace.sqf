// Phase shotsace, in ACE's own test mission: pictures of the switch, the garage and the vehicles on their square for the Workshop page
private _fnc_until = {
    params ["_code", ["_max", 40]];
    private _t = diag_tickTime;
    waitUntil {uiSleep 0.05; (call _code) || {diag_tickTime - _t > _max}};
    call _code
};
private _fnc_ace = {!isNull (call axrtest_display) && {!isNull (axr_ars getOrDefault ["display", displayNull])}};
private _fnc_screen = {uiNamespace getVariable ["BIS_fnc_arsenal_display", displayNull]};
private _fnc_noGarage = {isNull (uiNamespace getVariable ["BIS_fnc_arsenal_cam", objNull]) && {isNull (call _fnc_screen)}};
private _fnc_garage = {!isNull (uiNamespace getVariable ["BIS_fnc_arsenal_cam", objNull]) && {!isNull (call _fnc_screen)} && {(missionNamespace getVariable ["BIS_fnc_arsenal_center", player]) isKindOf "AllVehicles"} && {!((missionNamespace getVariable ["BIS_fnc_arsenal_center", player]) isKindOf "CAManBase")}};
[_fnc_ace] call _fnc_until;
sleep 1;
call axrtest_close;
player setUnitLoadout [
    ["arifle_MX_khk_F", "", "acc_pointer_IR", "optic_Hamr_khk_F", ["30Rnd_65x39_caseless_khaki_mag", 30], [], ""], [], [],
    ["U_B_T_Soldier_F", []], ["V_PlateCarrier1_tna_F", []], ["B_AssaultPack_tna_F", []],
    "H_HelmetB_tna_F", "", [], ["ItemMap", "ItemGPS", "ItemRadio", "ItemCompass", "ItemWatch", ""]
];
isNil {[player, player, true] call ace_arsenal_fnc_openBox};
[[_fnc_ace] call _fnc_until, "the Arsenal opens"] call axrtest_check;
sleep 2;
"160_switch" call axrtest_shot;
axrtest_screen = _fnc_screen;
{
    _x params ["_tab", "_part", "_what"];
    isNil {call axr_fnc_garageOpen};
    [[_fnc_garage, 60] call _fnc_until, _what + ": the garage opens"] call axrtest_check;
    uiSleep 1.5;
    private _list = (call _fnc_screen) displayCtrl (960 + _tab);
    private _i = -1;
    for "_n" from 0 to lbSize _list - 1 do {if (_i < 0 && {_part in toLower (_list lbData _n)}) then {_i = _n}};
    isNil {with uiNamespace do {["TabSelectLeft", [[] call (missionNamespace getVariable "axrtest_screen"), _tab]] call BIS_fnc_garage}};
    uiSleep 0.3;
    _list lbSetCurSel _i;
    uiSleep 2;
    ("161_garage_" + _what) call axrtest_shot;
    isNil {with uiNamespace do {["buttonTry", [[] call (missionNamespace getVariable "axrtest_screen")]] call BIS_fnc_garage}};
    [_fnc_noGarage, 10] call _fnc_until;
    uiSleep 2;
    private _v = missionNamespace getVariable ["BIS_fnc_garage_center", objNull];
    _v switchCamera "EXTERNAL";
    uiSleep 2;
    ("162_try_" + _what) call axrtest_shot;
    // from the side, the targets behind it
    private _cam = "camera" camCreate (_v modelToWorld [-14, -13, 5]);
    _cam camSetTarget (_v modelToWorld [4, 8, 0]);
    _cam camSetFov 0.75;
    _cam cameraEffect ["Internal", "Back"];
    _cam camCommit 0;
    showCinemaBorder false;
    uiSleep 1.5;
    ("163_side_" + _what) call axrtest_shot;
    _cam cameraEffect ["Terminate", "Back"];
    camDestroy _cam;
    uiSleep 0.5;
} forEach [[0, "mrap_01", "car"], [2, "heli_light_01", "heli"], [2, "uav_01", "drone"], [1, "mbt_01", "tank"]];
