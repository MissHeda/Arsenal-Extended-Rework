// Phase preview: takes the pictures for the preview box of the settings window, every setting off and on. Only items of the game
// and ACE (Mia 2026-12-26: nothing of BWSK), both pictures of a pair show the same items in the same place. tools/preview/crop.py
// cuts them out, the places come from the lines "pvrect" here. Mods: ready-made data 2939048233; for the checklist 1069692316
// and 1187306764, so that it has something to list.
axrtest_shotWait = 9;   // the picture is taken outside, up to 11 s late on a busy machine; tools/preview/crop.py refuses late ones
player forceAddUniform "U_I_E_Uniform_01_sweater_F";
player addVest "V_PlateCarrier1_rgr";
player addBackpack "B_Kitbag_mcamo";
player addWeapon "arifle_MX_F";
private _normal = [["axr_showIcon", true], ["axr_showLabel", false], ["axr_showTick", false], ["axr_showBorder", true], ["axr_showStripes", true], ["axr_imageScale", 1.2], ["axr_enableArsenal", true], ["axr_enableRightPanel", true], ["axr_enableContainerGroups", true], ["axr_enableAuto", true], ["axr_enableChecklist", true], ["axr_enableLoadouts", true], ["axr_enableIngame", true]];
{missionNamespace setVariable _x} forEach _normal;
call axrtest_open;
private _d = call axrtest_display;
private _fnc_px = {
    if (isNull _this || {!ctrlShown _this}) exitWith {[0, 0, 0, 0]};
    (ctrlPosition _this) params ["_x", "_y", "_w", "_h"];
    [round ((_x - safeZoneX) / pixelW), round ((_y - safeZoneY) / pixelH), round (_w / pixelW), round (_h / pixelH)]
};
private _fnc_shot = {
    params ["_file"];
    private _group = {((missionNamespace getVariable ["axr_ars", createHashMap]) getOrDefault [_this, createHashMap]) getOrDefault ["group", controlNull]};
    format ["pvrect %1|%2|%3|%4|%5|%6", _file, (_d displayCtrl 13) call _fnc_px, (_d displayCtrl 14) call _fnc_px, (_d displayCtrl 15) call _fnc_px, ("left" call _group) call _fnc_px, ("right" call _group) call _fnc_px] call axrtest_log;
    _file call axrtest_shot;
};
private _fnc_rows = {   // what the list shows, for choosing the items
    private _list = _this;
    private _rows = [];
    if (ctrlIDC _list == 15) then {
        for "_i" from 0 to (((lnbSize _list) select 0) - 1) min 11 do {_rows pushBack (_list lnbText [_i, 1])};
    } else {
        for "_i" from 0 to (lbSize _list - 1) min 11 do {_rows pushBack (_list lbText _i)};
    };
    _rows
};
// -Slice 0-1 takes only the first two again, with more time for each
(uiNamespace getVariable ["axrtest_slice", [0, 99]]) params ["_first", "_last"];
private _part = _last < 99;
if (_part) then {axrtest_shotWait = 20};
private _scenes = [
    ["axr_enableArsenal", "axr_enableArsenal", 2008, -1, "boonie hat", "boonie hat"],
    ["axr_enableAuto", "axr_enableAuto", 2014, 38, "chalk", "chalk"],
    ["axr_enableRightPanel", "axr_enableRightPanel", 2002, 28, "bipod (", "nato"],
    ["axr_enableContainerGroups", "axr_enableContainerGroups", 2014, 34, "smoke grenade", "smoke"],
    ["axr_showIcon", "axr_showIcon", 2010, -1, "", ""],
    ["axr_showTick", "axr_showTick", 2010, -1, "combat fatigues (mtp)", "(mtp)"],
    ["axr_showBorder", "axr_showBorder", 2010, -1, "combat fatigues (mtp)", "(mtp)"],
    ["axr_showStripes", "axr_showStripes", 2010, -1, "sweater", "sweater"],
    ["axr_imageScale", "axr_imageScale", 2010, -1, "combat fatigues (mtp)", "(mtp)", 0.9, 1.5],
    ["axr_showLabel", "axr_showLabel", 2010, -1, "", ""]   // last: the name given stays with the group
];
// [file name, setting, left tab, right tab or -1, search text, text of the row to select ("" = as it is), off, on]
{
    _x params ["_file", "_name", "_left", "_right", "_search", "_row", ["_off", false], ["_on", true]];
    private _default = missionNamespace getVariable _name;
    private _list = _d displayCtrl (if (_right < 0) then {13} else {[14, 15] select (_left in [2010, 2012, 2014])});
    private _bar = _d displayCtrl ([18, 19] select (_right >= 0));
    {
        missionNamespace setVariable [_name, _x];
        sleep 1;
        _left call axrtest_tab;
        sleep 1;
        if (_right > 0) then {isNil {[_d, _d displayCtrl _right] call ace_arsenal_fnc_fillRightPanel}; sleep 0.8};
        isNil {_bar ctrlSetText _search; [_d, _bar, false] call ace_arsenal_fnc_handleSearchbar};
        sleep 0.8;
        if (_row != "") then {
            isNil {
                if (ctrlIDC _list == 15) then {
                    for "_i" from 0 to ((lnbSize _list) select 0) - 1 do {if (_row in toLower (_list lnbText [_i, 1])) exitWith {_list lnbSetCurSelRow _i}};
                } else {
                    for "_i" from 0 to (lbSize _list) - 1 do {if (_row in toLower (_list lbText _i)) exitWith {_list lbSetCurSel _i}};
                };
            };
            sleep 0.8;
        };
        format ["preview %1 %2: %3", _file, _x, _list call _fnc_rows] call axrtest_log;
        // the group name: the ready-made data for the game has none that is shown (axr_fnc_rowLabels), so one is given here
        if (_name == "axr_showLabel" && {_x}) then {
            isNil {
                for "_i" from 0 to (lbSize _list) - 1 do {
                    private _m = ["CfgWeapons", _list lbData _i, false] call axr_fnc_modelOf;
                    if (!isNil "_m") then {(_m select 0) set ["ownLabel", true]; (_m select 0) set ["label", "Group name"]};
                };
                [_list, "CfgWeapons"] call axr_fnc_rowLabels;
            };
            sleep 0.3;
        };
        [format ["pv_%1_%2", _file, _forEachIndex]] call _fnc_shot;
        isNil {_bar ctrlSetText ""; [_d, _bar, false] call ace_arsenal_fnc_handleSearchbar};
    } forEach [_off, _on];
    missionNamespace setVariable [_name, _default];
    sleep 0.6;
} forEach (_scenes select [_first, _last - _first + 1]);
if (_part) exitWith {call axrtest_close};
// mod checklist: the sort field without it, the open checklist with it
private _combo = _d displayCtrl 16;
axr_enableChecklist = false;
2010 call axrtest_tab;
sleep 1.5;
["pv_axr_enableChecklist_0"] call _fnc_shot;
axr_enableChecklist = true;
sleep 1.5;
for "_i" from 0 to (lbSize _combo) - 1 do {if ("checklist" in toLower (_combo lbData _i)) exitWith {_combo lbSetCurSel _i}};
sleep 1.5;
isNil {[_d, 0] call axr_cl_fnc_openList};
sleep 0.8;
["pv_axr_enableChecklist_1"] call _fnc_shot;
// loadout screen: ACE's own and ours, the same loadouts in both, every one with gear of its own
private _old = profileNamespace getVariable ["ace_arsenal_saved_loadouts", []];
private _oldCats = profileNamespace getVariable "axr_loadouts";
private _mine = getUnitLoadout player;
private _kits = [["Rifleman", "B_Soldier_F"], ["Medic", "B_medic_F"], ["Marksman", "B_soldier_M_F"], ["Autorifleman", "B_soldier_AR_F"], ["Grenadier", "B_Soldier_GL_F"], ["Pilot", "B_Pilot_F"], ["Helicopter Crew", "B_helicrew_F"], ["Diver", "B_diver_F"]] apply {
    _x params ["_title", "_cls"];
    player setUnitLoadout _cls;
    [_title, player call CBA_fnc_getLoadout]
};
player setUnitLoadout _mine;
profileNamespace setVariable ["ace_arsenal_saved_loadouts", _kits];
profileNamespace setVariable ["axr_loadouts", [1, ["Infantry", "Air", "Water"], [["Rifleman", "Infantry"], ["Medic", "Infantry"], ["Marksman", "Infantry"], ["Autorifleman", "Infantry"], ["Grenadier", "Infantry"], ["Pilot", "Air"], ["Helicopter Crew", "Air"], ["Diver", "Water"]]]];
{
    axr_enableLoadouts = _x;
    createDialog "ace_arsenal_loadoutsDisplay";
    sleep 2;
    if (_x) then {
        private _cats = axr_lo getOrDefault ["catList", controlNull];
        for "_i" from 0 to (lbSize _cats) - 1 do {if ((_cats lbText _i) == "Infantry") exitWith {_cats lbSetCurSel _i}};
        sleep 1;
    };
    [format ["pv_axr_enableLoadouts_%1", _forEachIndex]] call _fnc_shot;
    private _o = findDisplay 1127002;
    if (!isNull _o) then {
        {if (ctrlShown _x && {ctrlParentControlsGroup _x isEqualTo controlNull}) then {format ["pvload %1 %2 %3 %4", _forEachIndex, ctrlIDC _x, ctrlClassName _x, _x call _fnc_px] call axrtest_log}} forEach allControls _o;
        _o closeDisplay 2;
    };
    sleep 1;
} forEach [false, true];
profileNamespace setVariable ["ace_arsenal_saved_loadouts", _old];
if (isNil "_oldCats") then {profileNamespace setVariable ["axr_loadouts", nil]} else {profileNamespace setVariable ["axr_loadouts", _oldCats]};
call axrtest_close;
// the field menu: ACE's self interaction, opened by its own function, without a cursor (ACE would set the mouse). With the setting
// "Gear change" is moved to the middle, where the menu looks for the entry pointed at: it opens and shows what can be changed
player forceAddUniform "U_I_E_Uniform_01_shortsleeve_F";
removeAllWeapons player;   // nothing in front of the menu
player switchCamera "INTERNAL";
ace_interact_menu_alwaysUseCursorSelfInteraction = false;
{
    axr_enableIngame = _x;
    sleep 1;
    [1] call ace_interact_menu_fnc_keyDown;
    sleep 1.5;
    format ["menu %1 cursor %2: %3", _x, ace_interact_menu_useCursorMenu, ace_interact_menu_currentOptions apply {[((_x select 2) select (count (_x select 2) - 1)) select 0, _x select 1]}] call axrtest_log;
    if (!_x) then {["pv_axr_enableIngame_0"] call _fnc_shot} else {
        for "_k" from 1 to 6 do {
            isNil {
                private _i = ace_interact_menu_currentOptions findIf {"gear" in toLower str ((_x select 2) select (count (_x select 2) - 1))};
                if (_i >= 0) then {
                    ((ace_interact_menu_currentOptions select _i) select 1) params ["_sx", "_sy"];
                    private _a = positionCameraToWorld [0, 0, 2];
                    private _r = positionCameraToWorld [0.1, 0, 2];
                    private _u = positionCameraToWorld [0, 0.1, 2];
                    private _sa = worldToScreen _a;
                    private _wx = ((worldToScreen _r) select 0) - (_sa select 0);
                    private _wy = ((worldToScreen _u) select 1) - (_sa select 1);
                    ace_interact_menu_selfMenuOffset = ace_interact_menu_selfMenuOffset
                        vectorAdd ((_r vectorDiff _a) vectorMultiply (((_sa select 0) - _sx) / _wx))
                        vectorAdd ((_u vectorDiff _a) vectorMultiply (((_sa select 1) - _sy) / _wy));
                };
            };
            sleep 0.05;
        };
        sleep 1.5;
        format ["menu open: %1", ace_interact_menu_currentOptions apply {[((_x select 2) select (count (_x select 2) - 1)) select 0, _x select 1]}] call axrtest_log;
        ["pv_axr_enableIngame_1"] call _fnc_shot;
    };
    [1, false] call ace_interact_menu_fnc_keyUp;
    sleep 0.5;
} forEach [false, true];
