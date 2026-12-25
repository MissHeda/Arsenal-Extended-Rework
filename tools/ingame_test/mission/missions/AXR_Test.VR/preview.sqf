// Phase preview: takes the pictures for the preview box of the settings window, every setting off and on
player forceAddUniform "U_I_E_Uniform_01_sweater_F";
player addBackpack "B_Kitbag_mcamo";
player addWeapon "bwsk_mcc_HK416A8_556_11_BLK_HK";
{missionNamespace setVariable _x} forEach [["axr_showIcon", true], ["axr_showLabel", true], ["axr_showTick", false], ["axr_showBorder", true], ["axr_showStripes", true], ["axr_imageScale", 1.2], ["axr_enableArsenal", true], ["axr_enableRightPanel", true], ["axr_enableContainerGroups", true], ["axr_enableAuto", true], ["axr_enableChecklist", true]];
call axrtest_open;
private _d = call axrtest_display;
private _l = _d displayCtrl 13;
private _t = _d displayCtrl 15;
// [setting, left tab, right tab or -1, class to select on the left or "", right row to select or ""]
{
    _x params ["_name", "_left", "_right", ["_off", false], ["_on", true], ["_first", ""]];
    private _default = missionNamespace getVariable _name;
    {
        missionNamespace setVariable [_name, _x];
        sleep 1;
        _left call axrtest_tab;
        sleep 1;
        if (_right > 0) then {isNil {[_d, _d displayCtrl _right] call ace_arsenal_fnc_fillRightPanel}; sleep 1};
        if (_first != "") then {
            private _list = [_l, _t] select (_right in [30, 32, 34, 36, 38] && {_left in [2010, 2012, 2014]});
            if (_list isEqualTo _t) then {
                for "_i" from 0 to ((lnbSize _t) select 0) - 1 do {if (_first in toLower (_t lnbText [_i, 1])) exitWith {_t lnbSetCurSelRow _i}};
            };
            sleep 0.6;
        };
        format ["preview %1 %2: list %3 %4 panel %5 right %6 %7", _name, _x, ctrlPosition _l, lbCurSel _l, ctrlPosition ((axr_ars get "left") get "group"), ctrlPosition _t, ctrlPosition ((axr_ars get "right") get "group")] call axrtest_log;
        format ["pv_%1_%2", _name, _forEachIndex] call axrtest_shot;
    } forEach [_off, _on];
    missionNamespace setVariable [_name, _default];
    sleep 0.6;
} forEach [
    ["axr_enableArsenal", 2010, -1],
    ["axr_enableRightPanel", 2002, 22],
    ["axr_enableContainerGroups", 2014, 38, false, true, "chalk"],
    ["axr_enableAuto", 2014, 38, false, true, "chalk"],
    ["axr_showIcon", 2010, -1],
    ["axr_showLabel", 2002, -1],
    ["axr_showTick", 2002, -1],
    ["axr_showBorder", 2010, -1],
    ["axr_showStripes", 2010, -1],
    ["axr_imageScale", 2002, -1, 0.9, 1.5]
];
// mod checklist: the sort field without it, the open checklist with it
private _combo = _d displayCtrl 16;
axr_enableChecklist = false;
2010 call axrtest_tab;
sleep 1.5;
"pv_axr_enableChecklist_0" call axrtest_shot;
axr_enableChecklist = true;
sleep 1.5;
for "_i" from 0 to (lbSize _combo) - 1 do {if ("checklist" in toLower (_combo lbData _i)) exitWith {_combo lbSetCurSel _i}};
sleep 1.5;
isNil {[_d, 0] call axr_cl_fnc_openList};
sleep 0.8;
"pv_axr_enableChecklist_1" call axrtest_shot;
// loadout screen: ACE's own and ours
private _old = profileNamespace getVariable ["ace_arsenal_saved_loadouts", []];
private _oldCats = profileNamespace getVariable "axr_loadouts";
private _data = player call CBA_fnc_getLoadout;
profileNamespace setVariable ["ace_arsenal_saved_loadouts", ["Rifleman", "Medic", "Sniper", "Pilot", "Diver", "Crew", "Engineer", "Officer"] apply {[_x, +_data]}];
profileNamespace setVariable ["axr_loadouts", [1, ["Infantry", "Air"], [["Rifleman", "Infantry"], ["Medic", "Infantry"], ["Pilot", "Air"]]]];
{
    axr_enableLoadouts = _x;
    createDialog "ace_arsenal_loadoutsDisplay";
    sleep 1.5;
    format ["pv_axr_enableLoadouts_%1", _forEachIndex] call axrtest_shot;
    private _o = findDisplay 1127002;
    if (!isNull _o) then {_o closeDisplay 2};
    sleep 1;
} forEach [false, true];
profileNamespace setVariable ["ace_arsenal_saved_loadouts", _old];
if (isNil "_oldCats") then {profileNamespace setVariable ["axr_loadouts", nil]} else {profileNamespace setVariable ["axr_loadouts", _oldCats]};
call axrtest_close;
// the field menu: ACE's self interaction, opened by its own function
player forceAddUniform "U_I_E_Uniform_01_shortsleeve_F";
{
    axr_enableIngame = _x;
    sleep 1;
    [1] call ace_interact_menu_fnc_keyDown;
    sleep 1.5;
    format ["pv_axr_enableIngame_%1", _forEachIndex] call axrtest_shot;
    [1, false] call ace_interact_menu_fnc_keyUp;
    sleep 0.5;
} forEach [false, true];
