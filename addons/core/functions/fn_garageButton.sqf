/*
 * axr_fnc_garageButton - the switch between Arsenal and vehicles at the top of ACE's Arsenal, where the garage has its own.
 * With the display (once, axr_fnc_arsenalOpened): creates it, only in ACE's test mission. Without (every frame,
 * axr_fnc_tick): it comes and goes with ACE's menu bar (hidden interface, loadout screen).
 * Arguments: 0: Arsenal display <DISPLAY> (left out: only show / hide)
 */
params [["_display", displayNull, [displayNull]]];
private _ars = axr_ars;
if (!isNull _display) exitWith {
    if !(missionNamespace getVariable ["axr_garage", false]) exitWith {};
    private _here = _display ctrlCreate ["axr_ui_spaceArsenal", 9990112];
    _here ctrlEnable false;
    private _there = _display ctrlCreate ["axr_ui_spaceGarage", 9990113];
    _there ctrlAddEventHandler ["ButtonClick", {
        // somebody of the crew is in the Arsenal: back to the vehicle
        if (isNil "axr_veh_s") then {call axr_fnc_garageOpen} else {(ctrlParent (_this select 0)) closeDisplay 2};
    }];
    _ars set ["space", [_here, _there]];
};
private _bar = ctrlShown ((_ars getOrDefault ["display", displayNull]) displayCtrl 10);
{if (ctrlShown _x isNotEqualTo _bar) then {_x ctrlShow _bar}} forEach (_ars getOrDefault ["space", []]);
