// Phase again: the sorting survives the end of a mission, as with TRY in the editor, back, and TRY again (Mia 2026-12-25).
// Round 1 sorts by checklist, closes the Arsenal and ends the mission; round 2 (new mission, same game) finds it, sorts by mod
// ascending and ends the mission with the Arsenal still open; round 3 finds that.
private _round = (uiNamespace getVariable ["axrtest_round", 0]) + 1;
uiNamespace setVariable ["axrtest_round", _round];
private _kept = uiNamespace getVariable ["axrtest_kept", []];
format ["again round %1, ACE's own memory: %2", _round, [missionNamespace getVariable "ace_arsenal_lastSortLeft", missionNamespace getVariable "ace_arsenal_lastSortRight"]] call axrtest_log;
axr_rememberSort = false;
call axrtest_open;
private _d = call axrtest_display;
private _fnc_state = {[16, 17, 161, 171] apply {(_d displayCtrl _x) lbText (lbCurSel (_d displayCtrl _x))}};
private _fnc_pick = {
    params ["_idc", "_text"];
    private _c = _d displayCtrl _idc;
    for "_i" from 0 to (lbSize _c) - 1 do {if ((_c lbText _i) == _text) exitWith {_c lbSetCurSel _i}};
    sleep 0.5;
};
private _is = call _fnc_state;
if (_round == 1) then {
    [!(axr_cl_sortName in _is), "round 1: the game starts alphabetically", str _is] call axrtest_check;
    [16, axr_cl_sortName] call _fnc_pick;
    [17, axr_cl_sortName] call _fnc_pick;
} else {
    [_is isEqualTo _kept, format ["round %1: sorting kept in a new mission", _round], str [_is, _kept]] call axrtest_check;
    private _combo = _d displayCtrl 16;
    private _mod = _combo lbText 1;
    if (_mod == axr_cl_sortName) then {_mod = _combo lbText 2};
    [16, _mod] call _fnc_pick;
    (_d displayCtrl 161) lbSetCurSel 1;
    sleep 0.5;
};
_kept = call _fnc_state;
uiNamespace setVariable ["axrtest_kept", _kept];
if (_round < 3) then {
    if (_round == 1) then {
        call axrtest_close;
        (findDisplay 0) displayAddEventHandler ["ChildDestroyed", {
            if ((uiNamespace getVariable ["axrtest_round", 0]) < 3) then {playMission ["", "\z\axr_test\missions\AXR_Test.VR"]};
        }];
    };
    format ["again: mission %1 ends, sorting %2", _round, _kept] call axrtest_log;
    [axrtest_fail == 0, format ["round %1 clean", _round]] call axrtest_check;
    // the script ends with the mission
    endMission "END1";
    (findDisplay 46) closeDisplay 2;
    // the engine keeps a mission alive while a window above it is open: round 2 ends when the Arsenal closes
    uiSleep 15;
    "again: the open Arsenal holds the mission, it is closed now" call axrtest_log;
};
call axrtest_close;
