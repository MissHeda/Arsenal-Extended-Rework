// Phase shots: pictures for the Workshop page, without BWSK: game, ACE and the ready-made data for both
private _d = displayNull;
// the pointer rests somewhere over the window: no tooltips in the pictures
addMissionEventHandler ["EachFrame", {
    {if (!isNull _x) then {{if (ctrlTooltip _x != "") then {_x ctrlSetTooltip ""}} forEach allControls _x}} forEach [axr_cat getOrDefault ["display", displayNull]];
}];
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
// the mod checklist, on the left list and open in the catalogue
2010 call axrtest_tab;
uiSleep 3;
{private _c = _d displayCtrl _x; for "_i" from 0 to (lbSize _c) - 1 do {if ((_c lbText _i) == axr_cl_sortName) then {_c lbSetCurSel _i}}} forEach [16];
uiSleep 2;
isNil {["left"] call axr_fnc_catOpen};
uiSleep 3;
format ["shots checklist: sort '%1', catalog %2, settings %3, fps %4", (_d displayCtrl 16) lbText lbCurSel (_d displayCtrl 16), "cat" in axr_ars, axr_ars getOrDefault ["settings", displayNull], diag_fps] call axrtest_log;
isNil {["toggle"] call axr_fnc_catChecks};
sleep 0.5;
"146_checklist" call axrtest_shot;
(axr_cat getOrDefault ["display", displayNull]) closeDisplay 2;
sleep 1;
{private _c = _d displayCtrl _x; _c lbSetCurSel 0} forEach [16];
sleep 1;
// one frame per version for the moving pictures: the same uniform in every colour, the same rifle in every colour
{
    _x params ["_idc", "_class", "_name"];
    [_idc, _class] call _fnc_worn;
    private _model = ["CfgWeapons", _class] call aceax_gearinfo_fnc_getConfigModel;
    private _root = configFile >> "XtdGearModels" >> "CfgWeapons" >> _model;
    private _n = 0;
    {
        private _oi = _forEachIndex;
        private _option = _x;
        {
            private _was = _list lbData lbCurSel _list;
            isNil {[_d, [_oi, _option, _forEachIndex, _x, "options"]] call aceax_arsenal_fnc_changeCurrentConfig};
            sleep 1.5;
            private _is = _list lbData lbCurSel _list;
            if (_is != _was) then {
                format ["shots gif %1 %2: %3=%4 -> %5", _name, _n, _option, _x, _is] call axrtest_log;
                (format ["15%1_%2", _n, _name]) call axrtest_shot;
                _n = _n + 1;
            };
            if (_n >= 9) exitWith {};
        } forEach getArray (_root >> _option >> "values");
        if (_n >= 9) exitWith {};
    } forEach getArray (_root >> "options");
} forEach [[2010, "U_B_T_Soldier_F", "uniform"], [2012, "V_PlateCarrier1_tna_F", "vest"], [2002, primaryWeapon player, "rifle"]];
call axrtest_close;
[true, "pictures taken"] call axrtest_check;
