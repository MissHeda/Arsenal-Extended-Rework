// Phase mphost: the main menu hosts the test mission, the lobby and the briefing are left with their OK button.
// The phase is set by -init, which can come after the menu has loaded: it is asked for in the clock.
params ["_display"];
diag_log text format ["AXRTEST menu display %1 phase %2", _display, uiNamespace getVariable ["axrtest_phase", "-"]];
if (isNull _display || {!isNull (_display getVariable ["axrtest_clock", controlNull])}) exitWith {};
private _clock = _display ctrlCreate ["RscMapControlEmpty", -1];
_display setVariable ["axrtest_clock", _clock];
_clock ctrlSetPosition [safeZoneX, safeZoneY, 0.02, 0.02];
_clock ctrlCommit 0;
_clock setVariable ["axrtest_next", diag_tickTime + 5];
_clock ctrlAddEventHandler ["Draw", {
    params ["_clock"];
    if (diag_tickTime < _clock getVariable "axrtest_next") exitWith {};
    _clock setVariable ["axrtest_next", diag_tickTime + 5];
    if ((uiNamespace getVariable ["axrtest_phase", ""]) != "mphost") exitWith {};
    private _display = ctrlParent _clock;
    diag_log text format ["AXRTEST menu press %1", _display];
    if (ctrlIDD _display != 0) exitWith {ctrlActivate (_display displayCtrl 1)};
    private _button = _display getVariable ["axrtest_button", controlNull];
    if (isNull _button) then {
        _button = _display ctrlCreate ["RscButton", -1];
        _button ctrlSetPosition [0, 0, 0.1, 0.1];
        _button ctrlCommit 0;
        _button ctrlAddEventHandler ["ButtonClick", {hostMission [configFile >> "CfgMissions" >> "MPMissions" >> "AXR_Test", ctrlParent (_this select 0)]}];
        _display setVariable ["axrtest_button", _button];
    };
    ctrlActivate _button;
}];
