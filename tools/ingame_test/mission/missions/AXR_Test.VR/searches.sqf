// Phase searches: many searches in a row, the item worn must stay (once, 2026-12-26, the phase feedback found another backpack).
// The game calls ACE's search from an event, in one piece. The phase feedback called it from a script, which the engine may
// interrupt in the middle of a refill: "script" repeats that, with little time per frame, and only writes down what happens.
call axrtest_open;
private _d = call axrtest_display;
private _pack = ["B_AssaultPack_khk", "BWA3_TacticalPack_Fleck"] select isClass (configFile >> "CfgVehicles" >> "BWA3_TacticalPack_Fleck");
isNil {[_d, _d displayCtrl 2014] call ace_arsenal_fnc_fillLeftPanel};
sleep 0.5;
private _l = _d displayCtrl 13;
for "_i" from 0 to (lbSize _l) - 1 do {if ((_l lbData _i) == _pack) exitWith {_l lbSetCurSel _i}};
sleep 0.5;
[backpack player == _pack, "the backpack is worn", backpack player] call axrtest_check;
axrtest_trace = [];
_l ctrlAddEventHandler ["LBSelChanged", {
    params ["_c", "_i"];
    axrtest_trace pushBack format ["%1 '%2' of %3, frame %4, from %5", _i, _c lbData _i, lbSize _c, diag_frameNo,
        (diag_stacktrace apply {[(_x select 0) select [((count (_x select 0)) - 28) max 0], _x select 1]})];
}];
private _all = [];
for "_i" from 0 to (lbSize _l) - 1 do {if ((_l lbData _i) != "") then {_all pushBack [_l lbText _i, _l lbData _i]}};
private _bar = _d displayCtrl 18;
{
    _x params ["_mode", "_rounds", "_burn"];
    axrtest_burn = _burn;
    private _eh = addMissionEventHandler ["EachFrame", {private _t = diag_tickTime + axrtest_burn; while {diag_tickTime < _t} do {}}];
    private _changed = 0;
    private _start = diag_tickTime;
    private _done = 0;
    for "_n" from 1 to _rounds do {
        if (diag_tickTime - _start > 100) exitWith {};
        axrtest_trace = [];
        axrtest_text = if (_n % 4 == 0) then {""} else {selectRandom selectRandom _all};
        if (_mode == "event") then {
            axrtest_bar = _bar;
            isNil {axrtest_bar ctrlSetText axrtest_text; [ctrlParent axrtest_bar, axrtest_bar, false] call ace_arsenal_fnc_handleSearchbar};
        } else {
            _bar ctrlSetText axrtest_text;
            [_d, _bar, false] call ace_arsenal_fnc_handleSearchbar;
        };
        sleep (random 0.15);
        _done = _n;
        if (backpack player != _pack) then {
            _changed = _changed + 1;
            if (_changed < 4) then {
                format ["searches WORN CHANGED, %1, round %2, text '%3': %4", _mode, _n, axrtest_text, backpack player] call axrtest_log;
                {("searches trace " + _x) call axrtest_log} forEach axrtest_trace;
            };
            // back to the pack
            isNil {axrtest_bar = _bar; axrtest_bar ctrlSetText ""; [_d, _bar, false] call ace_arsenal_fnc_handleSearchbar};
            sleep 0.2;
            for "_i" from 0 to (lbSize _l) - 1 do {if ((_l lbData _i) == _pack) exitWith {_l lbSetCurSel _i}};
            sleep 0.2;
        };
    };
    removeMissionEventHandler ["EachFrame", _eh];
    private _text = format ["%1 searches (%2), worn changed %3 times", _done, _mode, _changed];
    ("searches " + _text) call axrtest_log;
    if (_mode == "event") then {[_changed == 0 && {_done > 50}, _text] call axrtest_check};
} forEach [["event", 300, 0], ["event", 300, 0.03], ["script", 300, 0], ["script", 300, 0.03]];
call axrtest_close;
