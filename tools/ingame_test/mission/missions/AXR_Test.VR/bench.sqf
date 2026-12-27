// Phase bench: the same actions timed with this mod or, with -NoAxr -Extra 2522638637, with the original Arsenal Extended.
// Nothing here may call axr_ functions. "call" = how long the code of the action ran, "frame" = longest frame in the 1.5 s from its start.
axrbench_max = 0;
axrbench_last = diag_tickTime;
addMissionEventHandler ["EachFrame", {
    private _t = diag_tickTime;
    axrbench_max = axrbench_max max (_t - axrbench_last);
    axrbench_last = _t;
}];
private _mod = ["original", "rework"] select isClass (configFile >> "CfgPatches" >> "axr_core");
private _fnc_time = {
    params ["_name", "_code", ["_wait", 1.5]];
    private _ms = 0;
    isNil {
        axrbench_max = 0;
        private _t = diag_tickTime;
        call _code;
        _ms = (diag_tickTime - _t) * 1000;
    };
    uiSleep _wait;
    format ["BENCH %1 | %2 | call %3 | frame %4", _mod, _name, _ms toFixed 1, (axrbench_max * 1000) toFixed 1] call axrtest_log;
};
removeAllWeapons player;
removeHeadgear player;
player addWeapon "arifle_MX_F";
player addHeadgear "H_HelmetB";
// how many versions every model has, and which model a class belongs to
private _models = createHashMap;
{
    private _cls = configName _x;
    private _cfg = configFile >> "CfgWeapons" >> _cls;
    if (isClass _cfg && {getNumber (_cfg >> "scope") == 2}) then {(_models getOrDefault [getText (_x >> "model"), [], true]) pushBack _cls};
} forEach ("isText (_x >> 'model')" configClasses (configFile >> "XtdGearInfos" >> "CfgWeapons"));
{
    (_models getOrDefault [getText (_x >> "XtdGearInfo" >> "model"), [], true]) pushBackUnique configName _x;
} forEach ("getNumber (_x >> 'scope') == 2 && {isText (_x >> 'XtdGearInfo' >> 'model')}" configClasses (configFile >> "CfgWeapons"));
uiSleep 3;
for "_i" from 1 to 3 do {
    [format ["open %1", _i], {[player, player, true] call ace_arsenal_fnc_openBox}, 8] call _fnc_time;
    if (_i < 3) then {call axrtest_close; uiSleep 2};
};
private _d = call axrtest_display;
private _list = _d displayCtrl 13;
{
    _x params ["_idc", "_tab"];
    [_tab + ": tab", {_idc call axrtest_tab}, 3] call _fnc_time;
    // the listed row whose model has most versions, and one without a model to switch to
    private _best = [0, -1, ""];
    private _plain = 0;
    for "_i" from 0 to lbSize _list - 1 do {
        private _model = ["CfgWeapons", _list lbData _i] call aceax_gearinfo_fnc_getConfigModel;
        if (_model == "") then {_plain = _i} else {
            private _n = count (_models getOrDefault [_model, []]);
            if (_n > _best select 0) then {_best = [_n, _i, _model]};
        };
    };
    _best params ["_n", "_row", "_model"];
    format ["BENCH %1 | %2 | rows %3, largest model %4 with %5 versions", _mod, _tab, lbSize _list, _model, _n] call axrtest_log;
    if (_row >= 0) then {
        {[format ["%1: select %2", _tab, _x], {_list lbSetCurSel _row}, 3] call _fnc_time; _list lbSetCurSel _plain; uiSleep 1.5} forEach [1, 2];
        _list lbSetCurSel _row;
        uiSleep 2;
        // clicks: the option with most values, every other value in turn
        private _options = getArray (configFile >> "XtdGearModels" >> "CfgWeapons" >> _model >> "options");
        private _values = _options apply {getArray (configFile >> "XtdGearModels" >> "CfgWeapons" >> _model >> _x >> "values")};
        // round 1 loads models and textures the game has not shown yet, round 2 is the price of the click alone
        for "_round" from 1 to 2 do {
        private _done = 0;
        private _moved = 0;
        {
            private _oi = _forEachIndex;
            private _option = _options select _oi;
            {
                if (_done >= 10) exitWith {};
                private _data = [_oi, _option, _forEachIndex, _x, "options"];
                private _was = _list lbData lbCurSel _list;
                [format ["%1: round %5 click %2 %3=%4", _tab, _done + 1, _option, _x, _round], {[_d, _data] call aceax_arsenal_fnc_changeCurrentConfig}] call _fnc_time;
                _done = _done + 1;
                if ((_list lbData lbCurSel _list) != _was) then {_moved = _moved + 1};
            } forEach (_x select [0, 4]);
        } forEach _values;
        format ["BENCH %1 | %2 | %3 of %4 clicks changed the item", _mod, _tab, _moved, _done] call axrtest_log;
        };
    };
} forEach [[2002, "weapon"], [2008, "helmet"], [2010, "uniform"], [2012, "vest"]];
["idle", {}] call _fnc_time;
"290_bench" call axrtest_shot;
call axrtest_close;
