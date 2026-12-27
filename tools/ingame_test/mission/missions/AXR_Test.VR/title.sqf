// Phase title: soldiers for the title picture of the Workshop page, at night with lamps of their own, each picture once before
// a black and once before a white wall, with and without the men (the differences give the exact mask).
disableUserInput true;
setDate [2035, 6, 28, 0, 30];
0 setOvercast 0;
forceWeatherChange;
player setPosASL [4096, 4150, 5];
player hideObject true;
private _at = [4096, 4096, 5];
private _wall = [];
for "_i" from -2 to 2 do {
    {
        private _w = "UserTexture10m_F" createVehicleLocal [0, 0, 0];
        _w setPosASL [4096 + _i * 9.9, 4096 + 14, 7 + 5 * _x];
        _w setDir 180;
        _wall pushBack _w;
        _w = "UserTexture10m_F" createVehicleLocal [0, 0, 0];
        _w setPosASL [4096 + _i * 9.9, 4096 + 14.1, 7 + 5 * _x];
        _w setDir 0;
        _wall pushBack _w;
    } forEach [0, 1.9];
};
private _fnc_wall = {
    params ["_c"];
    {
        _x setObjectTexture [0, format ["#(argb,8,8,3)color(%1,%1,%1,1.0,ca)", _c]];
    } forEach _wall;
};
private _group = createGroup [west, true];
private _kits = [
    ["U_B_CombatUniform_mcam", "V_PlateCarrier2_rgr", "H_HelmetSpecB", "arifle_MX_F", "optic_Hamr", "G_Combat", "WhiteHead_05"],
    ["U_B_T_Soldier_F", "V_PlateCarrier2_tna_F", "H_HelmetB_Enh_tna_F", "arifle_MX_khk_F", "optic_Hamr_khk_F", "G_Tactical_Clear", "AfricanHead_02"],
    ["U_B_CombatUniform_mcam_wdl_f", "V_PlateCarrier2_wdl", "H_HelmetSpecB_wdl", "arifle_MX_Black_F", "optic_Hamr", "G_Combat", "WhiteHead_11"]
];
private _men = _kits apply {
    _x params ["_uniform", "_vest", "_helmet", "_rifle", "_optic", "_glasses", "_face"];
    private _m = _group createUnit ["B_Soldier_F", [4096, 4096, 0], [], 0, "CAN_COLLIDE"];
    _m disableAI "ALL";
    _m setUnitLoadout [[_rifle, "", "acc_pointer_IR", _optic, ["30Rnd_65x39_caseless_mag", 30], [], ""], [], [], [_uniform, []], [_vest, []], [], _helmet, _glasses, [], ["ItemMap", "", "ItemRadio", "ItemCompass", "ItemWatch", ""]];
    [uniform _m == _uniform && {vest _m == _vest} && {headgear _m == _helmet}, "kit " + _uniform, str [uniform _m, vest _m, headgear _m]] call axrtest_check;
    _m setFace _face;
    _m
};
private _lamps = [];
private _fnc_lamp = {
    params ["_pos", "_color", "_bright"];
    private _l = "#lightpoint" createVehicleLocal [0, 0, 0];
    _l setPosASL (_at vectorAdd _pos);
    _l setLightColor _color;
    _l setLightAmbient (_color apply {_x * 0.08});
    _l setLightIntensity _bright;
    _l setLightAttenuation [0, 0, 0, 1];
    _l setLightDayLight true;
    _l setLightUseFlare false;
    _lamps pushBack _l;
};
private _cam = "camera" camCreate [4096, 4090, 6];
_cam cameraEffect ["Internal", "Back"];
showCinemaBorder false;
cameraEffectEnableHUD false;
{
    _x params ["_name", "_moves", "_places", "_eye", "_target", "_fov", "_key", "_rim", "_aperture"];
    {deleteVehicle _x} forEach _lamps;
    _lamps = [];
    [[-3, -5, 3.6], [1, 0.95, 0.88], _key] call _fnc_lamp;
    [[3.5, -4.5, 2], [0.75, 0.82, 1], _key * 0.35] call _fnc_lamp;
    [[-3.2, 3.2, 3], [1, 0.12, 0.16], _rim] call _fnc_lamp;
    [[3.2, 3.2, 3], [1, 0.12, 0.16], _rim] call _fnc_lamp;
    // the wall has lamps of its own, too far behind the men to matter
    {[[_x, 10, 2], [1, 1, 1], _key * 0.8] call _fnc_lamp} forEach [-6, 0, 6];
    {
        (_places select _forEachIndex) params ["_dx", "_dy", "_dir"];
        _x enableSimulation true;
        _x setPosASL (_at vectorAdd [_dx, _dy, 0]);
        _x setDir _dir;
        _x switchMove [_moves select (_forEachIndex % count _moves), 0.3, 0, false];
    } forEach _men;
    _cam camSetPos (ASLToAGL (_at vectorAdd _eye));
    _cam camSetTarget (ASLToAGL (_at vectorAdd _target));
    _cam camSetFov _fov;
    _cam camCommit 0;
    setApertureNew [_aperture, _aperture, _aperture, 1];
    sleep 1.6;
    {_x enableSimulation false} forEach _men;
    sleep 0.3;
    {
        _x params ["_white", "_hidden", "_tag"];
        [_white] call _fnc_wall;
        {_x hideObject _hidden} forEach _men;
        sleep 0.4;
        (_name + _tag) call axrtest_shot;
    } forEach [[0, false, "_b"], [1, false, "_w"], [1, true, "_e"], [0, true, "_f"]];
    {_x hideObject false} forEach _men;
} forEach [
    ["400_low", ["AmovPercMstpSlowWrflDnon"], [[-0.62, 0.35, 160], [0, 0, 165], [0.66, 0.4, 170]], [0.3, -4.2, 1.35], [0, 0, 1.22], 0.32, 900, 1400, 12],
    ["401_low_bright", ["AmovPercMstpSlowWrflDnon"], [[-0.62, 0.35, 160], [0, 0, 165], [0.66, 0.4, 170]], [0.3, -4.2, 1.35], [0, 0, 1.22], 0.32, 3000, 4000, 12],
    ["402_low_open", ["AmovPercMstpSlowWrflDnon"], [[-0.62, 0.35, 160], [0, 0, 165], [0.66, 0.4, 170]], [0.3, -4.2, 1.35], [0, 0, 1.22], 0.32, 900, 1400, 4],
    ["403_ready", ["AidlPercMstpSrasWrflDnon_G01"], [[-0.72, 0.45, 155], [0, 0, 160], [0.74, 0.5, 165]], [0.3, -4.2, 1.3], [0, 0, 1.2], 0.34, 900, 1400, 8],
    ["404_mixed", ["AmovPercMstpSrasWrflDnon", "AmovPercMstpSlowWrflDnon", "AmovPercMstpSlowWrflDnon"], [[-0.72, 0.5, 150], [0, 0, 165], [0.74, 0.45, 175]], [0.2, -4.2, 1.2], [0, 0, 1.2], 0.34, 900, 1400, 8],
    ["405_single", ["AmovPercMstpSlowWrflDnon"], [[-1.6, 0, 160], [0, 0, 160], [1.6, 0, 160]], [0.4, -5.5, 1.35], [0, 0, 1.15], 0.36, 900, 1400, 8]
];
_cam cameraEffect ["Terminate", "Back"];
camDestroy _cam;
