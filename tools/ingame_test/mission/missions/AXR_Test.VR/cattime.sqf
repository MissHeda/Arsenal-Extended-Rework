// Phase cattime: what the catalogue spends its time on when it opens (130 s on 2026-12-25 with other games running).
player forceAddUniform "U_B_CombatUniform_mcam";
call axrtest_open;
2010 call axrtest_tab;
sleep 1;
private _fnc_time = {
    params ["_name", "_code"];
    isNil {
        private _t0 = diag_tickTime;
        private _n = call _code;
        format ["catalog time %1: %2 ms (%3)", _name, ((diag_tickTime - _t0) * 1000) toFixed 1, _n] call axrtest_log;
    };
};
axrtest_entries = [];
["read", {axrtest_entries = ["left"] call axr_fnc_catRead; ["left", true] call axr_fnc_catSearch; count axrtest_entries}] call _fnc_time;
axrtest_paths = (axrtest_entries apply {_x select 2}) select {_x != "" && {(_x select [0, 1]) != "#"}};
{
    _x params ["_name", "_want"];
    [([_name] call axr_fnc_sortName) isEqualTo _want, "sorted as: " + _name, [_name] call axr_fnc_sortName] call axrtest_check;
} forEach [["Überlebensweste", "uberlebensweste"], ["Čapek", "capek"], ["Großer Äskulap", "grosser askulap"], ["Mag 5.56", "mag 000005.56"], ["", ""], ["100% [LDF]", "000100% [ldf]"]];
// the first lookup of 2026-12-25: every way of writing each time, on pictures nothing has read yet
["old lookup, 40 uncached", {
    private _old = ("true" configClasses (configFile >> "CfgVehicles") select {getNumber (_x >> "isBackpack") > 0 && {getNumber (_x >> "scope") == 2}} apply {getText (_x >> "picture")}) select {_x != ""} select [0, 40];
    {
        private _path = _x;
        private _other = if ((_path select [0, 1]) == "\") then {_path select [1]} else {"\" + _path};
        [_path, _path + ".paa", _other, _other + ".paa"] select {fileExists _x};
    } forEach _old;
    count _old
}] call _fnc_time;
["paths", {str (axrtest_paths select [0, 6])}] call _fnc_time;
["fileExists, there, 10", {{fileExists _x} count (axrtest_paths select [0, 10])}] call _fnc_time;
["fileExists, there, 10 again", {{fileExists _x} count (axrtest_paths select [0, 10])}] call _fnc_time;
["fileExists, missing with \, 3", {{fileExists (_x + "x.paa")} count (axrtest_paths select [10, 3])}] call _fnc_time;
["fileExists, missing without \, 3", {{fileExists ((_x select [1]) + "x.paa")} count (axrtest_paths select [13, 3])}] call _fnc_time;
["fileExists, there without \, 3", {{fileExists (_x select [1])} count (axrtest_paths select [16, 3])}] call _fnc_time;
["catPicture, all", {{([_x] call axr_fnc_catPicture) != ""} count axrtest_paths}] call _fnc_time;
[{([_x] call axr_fnc_catPicture) == ""} count axrtest_paths == 0, "every picture is found", str (axrtest_paths select {([_x] call axr_fnc_catPicture) == ""} select [0, 3])] call axrtest_check;
isNil {
    private _ctrl = (call axrtest_display) ctrlCreate ["axr_ui_setPicture", -1];
    _ctrl ctrlSetPosition [0, 0, 0.1, 0.1];
    _ctrl ctrlCommit 0;
    private _ms = axrtest_paths apply {
        private _t = diag_tickTime;
        _ctrl ctrlSetText ([_x] call axr_fnc_catPicture);
        [(diag_tickTime - _t) * 1000, _x]
    };
    ctrlDelete _ctrl;
    _ms sort false;
    private _sum = 0;
    {_sum = _sum + (_x select 0)} forEach _ms;
    format ["catalog time pictures set: %1 of them %2 ms, slowest %3", count _ms, _sum toFixed 0, _ms select [0, 4]] call axrtest_log;
};
["wrap, 40 names", {{[_x select 1, 0.2, 0.03, 2] call axr_fnc_catWrap} count [] + count ((axrtest_entries select [0, 40]) apply {[_x select 1, 180 * pixelW, 18 * pixelH, 2] call axr_fnc_catWrap})}] call _fnc_time;
{
    axrtest_tabIdc = _x;
    if (_forEachIndex > 0) then {_x call axrtest_tab; sleep 1};
    {
        [format ["open %1 %2", axrtest_tabIdc, _x], {["left"] call axr_fnc_catOpen; [count (axr_cat getOrDefault ["entries", []]), axr_cat getOrDefault ["ms", -1]]}] call _fnc_time;
        private _f = diag_frameNo;
        private _t0 = diag_tickTime;
        private _worst = 0;
        for "_i" from 1 to 20 do {
            private _t = diag_tickTime;
            waitUntil {diag_frameNo > _f};
            _f = diag_frameNo;
            _worst = _worst max (diag_tickTime - _t);
        };
        format ["catalog time after opening: 20 frames %1 ms, worst %2 ms", ((diag_tickTime - _t0) * 1000) toFixed 0, (_worst * 1000) toFixed 0] call axrtest_log;
        // the whole list once from top to bottom, half a page per step
        private _max = axr_cat getOrDefault ["max", 0];
        private _step = (axr_cat getOrDefault ["viewH", 100]) / 2;
        private _worstDraw = 0;
        private _worstFrame = 0;
        for "_s" from 0 to _max step _step do {
            isNil {
                private _t = diag_tickTime;
                axr_cat set ["scroll", _s];
                axr_cat set ["target", _s];
                [] call axr_fnc_catDraw;
                _worstDraw = _worstDraw max (diag_tickTime - _t);
            };
            private _t = diag_tickTime;
            _f = diag_frameNo;
            waitUntil {diag_frameNo > _f + 1};
            _worstFrame = _worstFrame max (diag_tickTime - _t);
        };
        format ["catalog time scrolling half pages: worst draw %1 ms, worst two frames %2 ms", (_worstDraw * 1000) toFixed 1, (_worstFrame * 1000) toFixed 0] call axrtest_log;
        isNil {[] call axr_fnc_catClose};
        sleep 0.6;
    } forEach ["first", "again"];
} forEach [2010, 2002, 2008, 2012, 2014];
