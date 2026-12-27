// Phase cmp: the same rows with this mod or, with -NoAxr -Extra 2522638637, with the original Arsenal Extended: how many there are, and a picture.
// Nothing here may call axr_ functions without looking first.
private _mod = ["original", "rework"] select isClass (configFile >> "CfgPatches" >> "axr_core");
setDate [2035, 6, 28, 13, 0];
0 setOvercast 0;
forceWeatherChange;
player setUnitLoadout [
    ["arifle_MX_khk_F", "", "acc_pointer_IR", "optic_Hamr_khk_F", ["30Rnd_65x39_caseless_khaki_mag", 30], [], ""], [], [],
    ["U_B_T_Soldier_F", []], ["V_PlateCarrier1_tna_F", []], ["B_AssaultPack_tna_F", [["ACE_CableTie", 4], ["Chemlight_green", 3, 1]]],
    "H_HelmetB_tna_F", "", [], ["ItemMap", "ItemGPS", "ItemRadio", "ItemCompass", "ItemWatch", ""]
];
call axrtest_open;
private _d = call axrtest_display;
{
    _x params ["_tab", "_right", "_name"];
    _tab call axrtest_tab;
    sleep 1.5;
    isNil {[_d, _d displayCtrl _right] call ace_arsenal_fnc_fillRightPanel};
    sleep 1.5;
    private _shown = [14, 15] select {ctrlShown (_d displayCtrl _x)};
    format ["CMP %1 | %2 | left rows %3, right lists %4", _mod, _name, lbSize (_d displayCtrl 13),
        _shown apply {if (_x == 14) then {lbSize (_d displayCtrl 14)} else {(lnbSize (_d displayCtrl 15)) select 0}}] call axrtest_log;
    ("30" + str _forEachIndex + "_cmp_" + _name) call axrtest_shot;
} forEach [[2002, 22, "optics"], [2002, 24, "lights"], [2014, 38, "misc"], [2014, 30, "throw"], [2014, 26, "magazines"]];
if (_mod == "rework") then {
    // an optic with versions, selected: its buttons on the right
    2002 call axrtest_tab;
    sleep 1.5;
    {
        _x params ["_tab", "_name"];
        isNil {[_d, _d displayCtrl _tab] call ace_arsenal_fnc_fillRightPanel};
        sleep 1.5;
        private _r = _d displayCtrl 14;
        private _best = [0, 0];
        for "_i" from 1 to lbSize _r - 1 do {
            private _m = ["CfgWeapons", _r lbData _i, false] call axr_fnc_modelOf;
            if (!isNil "_m") then {
                private _n = count values ((_m select 0) get "byTuple");
                format ["CMP %1 %2: %3", _name, _r lbText _i, _n] call axrtest_log;
                if (_n > _best select 0) then {_best = [_n, _i]};
            };
        };
        _r lbSetCurSel (_best select 1);
        sleep 2.5;
        ("310_versions_" + _name) call axrtest_shot;
    } forEach [[22, "optic"], [24, "light"], [26, "muzzle"], [28, "bipod"]];
};
call axrtest_close;
