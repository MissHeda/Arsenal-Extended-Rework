// Phase "soak": open and close the Arsenal on the same 30 BWSK rifles three times over, with or without the
// rework. tools/ingame_test/mem_sampler.ps1 samples the game's memory; growth from pass 2 to pass 3 (same weapons, nothing new to
// load) would be a leak.
private _rifles = (("true" configClasses (configFile >> "CfgWeapons")) select {
    getNumber (_x >> "scope") == 2 && {getNumber (_x >> "type") == 1} && {(configName _x) select [0, 5] == "bwsk_"}
}) apply {configName _x};
_rifles = (_rifles select {_x call axrtest_linksOk}) select [0, 30];
format ["soak: %1 rifles, rework %2", count _rifles, !isNil "axr_active" && {axr_active}] call axrtest_log;
for "_pass" from 1 to 3 do {
    format ["SOAK pass %1 start", _pass] call axrtest_log;
    {
        removeAllWeapons player;
        player addWeapon _x;
        private _t0 = diag_tickTime;
        [player, player, true] call ace_arsenal_fnc_openBox;
        waitUntil {!isNull (call axrtest_display) || {diag_tickTime - _t0 > 60}};
        sleep 2;
        private _d = call axrtest_display;
        if (!isNull _d) then {ctrlActivate (_d displayCtrl 22); sleep 0.6; _d closeDisplay 2};
        waitUntil {isNull (call axrtest_display)};
        sleep 0.4;
    } forEach _rifles;
    format ["SOAK pass %1 end", _pass] call axrtest_log;
};
[true, "soak finished without a crash"] call axrtest_check;
