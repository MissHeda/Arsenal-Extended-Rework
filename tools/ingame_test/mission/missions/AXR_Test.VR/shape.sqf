// Phase "shape": another resolution / interface size. Default and widest layout: the lists stay on the screen and
// apart, the option panels fit, folding works.
profileNamespace setVariable ["axr_layout", nil];
private _st = [] call axr_fnc_selfTest;
[(_st select 1) == 0, "selftest without Arsenal", str _st] call axrtest_check;
[call axrtest_open, "arsenal opens"] call axrtest_check;
private _d = call axrtest_display;
_st = [] call axr_fnc_selfTest;
[(_st select 1) == 0, "selftest with Arsenal open", str _st] call axrtest_check;
"31_default" call axrtest_shot;

private _fnc_onScreen = {
    params ["_name"];
    private _l = ctrlPosition (_d displayCtrl 13);
    private _r = ctrlPosition (_d displayCtrl 5);
    private _gl = ctrlPosition ((axr_ars get "left") get "group");
    format ["%1: left list %2..%3, right frame %4..%5, left panel %6, safeZone x %7..%8", _name, _l select 0, (_l select 0) + (_l select 2),
        _r select 0, (_r select 0) + (_r select 2), _gl, safeZoneX, safeZoneX + safeZoneW] call axrtest_log;
    [(_l select 0) >= safeZoneX - 0.001 && {(_l select 0) + (_l select 2) < (_r select 0)} && {(_r select 0) + (_r select 2) <= safeZoneX + safeZoneW + 0.001},
        _name + ": lists on the screen and apart"] call axrtest_check;
};
"default" call _fnc_onScreen;
axr_layout set [4, [2000, 2000]];
call axr_fnc_layoutWidth;
sleep 0.5;
"widest" call _fnc_onScreen;
"32_widest" call axrtest_shot;
private _blocks = (axr_ars get "left") getOrDefault ["blocks", []];
if (_blocks isNotEqualTo [] && {call axrtest_toFront}) then {
    ((_blocks select 0) select 3) call axrtest_click;
    sleep 0.5;
    [(axr_layout select 1) isNotEqualTo [], "fold works here"] call axrtest_check;
    "33_widest_folded" call axrtest_shot;
    call axrtest_back;
};
call axrtest_close;
profileNamespace setVariable ["axr_layout", nil];
saveProfileNamespace;
