// Phase lastrow: which list height makes the engine draw + and - on the lowest visible row (measuring run, no judgement)
player forceAddUniform "U_I_E_Uniform_01_sweater_F";
player addBackpack "B_Kitbag_mcamo";
axr_enableContainerGroups = false;
call axrtest_open;
private _d = call axrtest_display;
2014 call axrtest_tab;
sleep 1;
isNil {[_d, _d displayCtrl 32] call ace_arsenal_fnc_fillRightPanel};
sleep 1.5;
private _t = _d displayCtrl 15;
removeMissionEventHandler ["Draw3D", axr_ars get "tick"];   // our own fitting rests
private _rowH = ([15] call axr_fnc_listMetrics) select 2;
private _n = (lnbSize _t) select 0;
private _pos = ctrlPosition _t;
private _plus = _d displayCtrl 102;
private _fnc_rowOf = {(((ctrlPosition _plus) select 1) - (_pos select 1)) / _rowH};
format ["lastrow rows %1 rowH %2 = %3 px, list %4", _n, _rowH, _rowH / pixelH, _pos] call axrtest_log;
{
    _x params ["_what", "_rows"];
    _pos set [3, _rows * _rowH];
    _t ctrlSetPosition _pos;
    _t ctrlCommit 0;
    private _out = [];
    // the last row of the list, scrolled to by the engine; then the lowest rows of a list in the middle
    _t ctrlSetScrollValues [0, -1];
    _t lnbSetCurSelRow 0;
    sleep 0.12;
    private _r0 = call _fnc_rowOf;
    _t lnbSetCurSelRow (_n - 1);
    sleep 0.2;
    _out pushBack ["end", _r0, call _fnc_rowOf, ctrlShown _plus, ctrlScrollValues _t select 0];
    if (_forEachIndex in [2, 5]) then {format ["97_lr_%1", _forEachIndex] call axrtest_shot};
    _t ctrlSetScrollValues [1, -1];
    sleep 0.2;
    _out pushBack ["end, scroll 1", call _fnc_rowOf, ctrlScrollValues _t select 0];
    {
        _t ctrlSetScrollValues [0, -1];
        _t lnbSetCurSelRow 0;
        sleep 0.12;
        _t lnbSetCurSelRow ((floor (_rows + 0.01)) - _x);
        sleep 0.15;
        _out pushBack [format ["top, lowest-%1", _x - 1], call _fnc_rowOf, ctrlScrollValues _t select 0];
    } forEach [1, 2];
    format ["lastrow %1 (%2 rows): %3", _what, _rows toFixed 3, _out] call axrtest_log;
} forEach [
    ["20 - 1 px", 20 - pixelH / _rowH], ["20", 20], ["20 + 1 px", 20 + pixelH / _rowH], ["20 + 2 px", 20 + 2 * pixelH / _rowH],
    ["20 + 3 px", 20 + 3 * pixelH / _rowH], ["20 + 5 px", 20 + 5 * pixelH / _rowH], ["20.2", 20.2], ["20.35", 20.35], ["20.5", 20.5], ["20.65", 20.65],
    ["20.8", 20.8], ["20.95", 20.95]
];
call axrtest_close;
