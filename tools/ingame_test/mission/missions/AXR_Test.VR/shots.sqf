// Phase shots: pictures for the Workshop page, without BWSK: game, ACE and the ready-made data for both
private _d = displayNull;
setDate [2035, 6, 28, 13, 0];
0 setOvercast 0;
forceWeatherChange;
player setUnitLoadout [
    ["arifle_MX_khk_F", "", "acc_pointer_IR", "optic_Hamr_khk_F", ["30Rnd_65x39_caseless_khaki_mag", 30], [], ""], [], ["hgun_P07_khk_F", "", "", "", ["16Rnd_9x21_Mag", 16], [], ""],
    ["U_B_T_Soldier_F", [["FirstAidKit", 2], ["SmokeShell", 1, 1]]], ["V_PlateCarrier1_tna_F", [["30Rnd_65x39_caseless_khaki_mag", 5, 30]]], ["B_AssaultPack_tna_F", [["ACE_CableTie", 4], ["Chemlight_green", 3, 1]]],
    "H_HelmetB_tna_F", "", ["Binocular", "", "", "", [], [], ""], ["ItemMap", "ItemGPS", "ItemRadio", "ItemCompass", "ItemWatch", ""]
];
call axrtest_open;
_d = call axrtest_display;
private _list = _d displayCtrl 13;
private _fnc_worn = {
    params ["_idc", "_class"];
    _idc call axrtest_tab;
    sleep 1;
    for "_i" from 0 to lbSize _list - 1 do {if ((_list lbData _i) == _class) exitWith {_list lbSetCurSel _i}};
    sleep 2;
};
// what has most to choose from, per tab
{
    _x params ["_idc", "_root", "_name"];
    _idc call axrtest_tab;
    sleep 0.8;
    private _best = [0, ""];
    for "_i" from 0 to lbSize _list - 1 do {
        private _m = [_root, _list lbData _i, false] call axr_fnc_modelOf;
        if (!isNil "_m" && {!((_m select 0) getOrDefault ["auto", false])}) then {
            private _n = count values ((_m select 0) get "byTuple") + 20 * count ((_m select 0) get "options");
            if (_n > _best select 0) then {_best = [_n, _list lbData _i]};
        };
    };
    format ["shots %1 best %2", _name, _best] call axrtest_log;
    [_idc, _best select 1] call _fnc_worn;
    ("140_" + _name) call axrtest_shot;
} forEach [[2002, "CfgWeapons", "primary"], [2008, "CfgWeapons", "helmet"], [2010, "CfgWeapons", "uniform"], [2012, "CfgWeapons", "vest"]];
[2002, primaryWeapon player] call _fnc_worn;
isNil {[_d, _d displayCtrl 22] call ace_arsenal_fnc_fillRightPanel};
sleep 1.5;
"141_optics" call axrtest_shot;
[2014, backpack player] call _fnc_worn;
isNil {[_d, _d displayCtrl 38] call ace_arsenal_fnc_fillRightPanel};
sleep 1.5;
(_d displayCtrl 15) lnbSetCurSelRow 4;
sleep 1;
"142_backpack" call axrtest_shot;
isNil {["right"] call axr_fnc_catOpen};
sleep 2.5;
"143_catalogue_contents" call axrtest_shot;
(axr_cat getOrDefault ["display", displayNull]) closeDisplay 2;
sleep 1;
{
    _x params ["_idc", "_name"];
    _idc call axrtest_tab;
    sleep 1;
    isNil {["left"] call axr_fnc_catOpen};
    sleep 2.5;
    ("144_catalogue_" + _name) call axrtest_shot;
    (axr_cat getOrDefault ["display", displayNull]) closeDisplay 2;
    sleep 1;
} forEach [[2010, "uniforms"], [2002, "rifles"], [2008, "helmets"], [2012, "vests"]];
isNil {call axr_fnc_setOpen};
sleep 1.5;
isNil {[axr_ars get "settings", "axr_showStripes"] call axr_fnc_setPreview};
sleep 1;
"145_settings" call axrtest_shot;
(axr_ars get "settings") closeDisplay 2;
sleep 1;
private _old = profileNamespace getVariable ["ace_arsenal_saved_loadouts", []];
private _oldCats = profileNamespace getVariable ["axr_loadouts", nil];
private _fnc_kit = {
    params ["_weapon", "_uniform", "_vest", "_pack", "_helmet"];
    [[[_weapon, "", "", "", [], [], ""], [], [], [_uniform, []], [_vest, []], [[_pack, []], []] select (_pack == ""), _helmet, "", [], ["ItemMap", "", "ItemRadio", "ItemCompass", "ItemWatch", ""]], createHashMap]
};
private _kits = [
    ["Rifleman", "Infantry", "arifle_MX_F", "U_B_CombatUniform_mcam", "V_PlateCarrier1_rgr", "B_AssaultPack_mcamo", "H_HelmetB"],
    ["Medic", "Infantry", "arifle_MXC_F", "U_B_CombatUniform_mcam_tshirt", "V_PlateCarrier2_rgr", "B_Kitbag_mcamo", "H_HelmetB_light"],
    ["Machine gunner", "Infantry", "arifle_MX_SW_F", "U_B_CombatUniform_mcam_vest", "V_PlateCarrierGL_rgr", "B_Carryall_mcamo", "H_HelmetB_grass"],
    ["Marksman", "Recon", "srifle_EBR_F", "U_B_GhillieSuit", "V_Chestrig_rgr", "", ""],
    ["Jungle recon", "Recon", "arifle_MX_khk_F", "U_B_T_Soldier_F", "V_PlateCarrier1_tna_F", "B_AssaultPack_tna_F", "H_HelmetB_tna_F"],
    ["Helicopter crew", "Pilots", "SMG_01_F", "U_B_HeliPilotCoveralls", "V_TacVest_blk", "", "H_PilotHelmetHeli_B"],
    ["Jet pilot", "Pilots", "SMG_05_F", "U_B_PilotCoveralls", "", "B_Parachute", "H_PilotHelmetFighter_B"],
    ["Diver", "", "arifle_SDAR_F", "U_B_Wetsuit", "V_RebreatherB", "B_AssaultPack_blk", ""]
];
profileNamespace setVariable ["ace_arsenal_saved_loadouts", _kits apply {[_x select 0, (_x select [2]) call _fnc_kit]}];
profileNamespace setVariable ["axr_loadouts", [1, ["Infantry", "Pilots", "Recon"], (_kits select {(_x select 1) != ""}) apply {_x select [0, 2]}]];
createDialog "ace_arsenal_loadoutsDisplay";
sleep 2;
"146_loadouts" call axrtest_shot;
(findDisplay 1127002) closeDisplay 2;
sleep 1;
profileNamespace setVariable ["ace_arsenal_saved_loadouts", _old];
profileNamespace setVariable ["axr_loadouts", if (isNil "_oldCats") then {nil} else {_oldCats}];
call axrtest_close;
[true, "pictures taken"] call axrtest_check;
