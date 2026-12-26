// Phase order: sorting, + and - on the last row, magazines by colour, tiles equally bright (Mia 2026-12-25). Runs with and without the mod
private _axr = isClass (configFile >> "CfgPatches" >> "axr_core");
player forceAddUniform "U_I_E_Uniform_01_sweater_F";
player addBackpack "B_Kitbag_mcamo";
player addWeapon "bwsk_mcc_HK416A8_556_11_BLK_HK";
axrtest_events = [];
call axrtest_open;
private _d = call axrtest_display;
if (_axr) then {{(_d displayCtrl _x) ctrlAddEventHandler ["LBSelChanged", {axrtest_events pushBack ctrlIDC (_this select 0)}]} forEach [16, 161, 17, 171]};
private _fnc_left = {axrtest_events = []; (_this select 0) call axrtest_tab; sleep 1};
private _l = _d displayCtrl 13;
private _t = _d displayCtrl 15;
private _fnc_right = {axrtest_events = []; isNil {[_d, _d displayCtrl (_this select 0)] call ace_arsenal_fnc_fillRightPanel}; sleep 1};
private _fnc_key = {   // same as axr_fnc_sortName, also there without the mod
    _this = ((_this regexReplace ["(Ü|ü)/g", "u"]) regexReplace ["(Ä|ä)/g", "a"]) regexReplace ["(Ö|ö)/g", "o"];
    _this = (_this regexReplace ["(Č|č)/g", "c"]) regexReplace ["(ß)/g", "ss"];
    private _out = "";
    private _from = 0;
    {
        (_x select 0) params ["_digits", "_at"];
        private _dec = _at > 1 && {_at - 1 == _from} && {_from > 0} && {(_this select [_at - 1, 1]) == "."};
        _out = _out + (_this select [_from, _at - _from]) + (["000000" select [0, (6 - count _digits) max 0], ""] select _dec) + _digits;
        _from = _at + count _digits;
    } forEach (_this regexFind ["[0-9]+"]);
    toLowerANSI (_out + (_this select [_from]))
};
private _fnc_order = {
    params ["_name", "_list", ["_mods", false]];
    private _names = [];
    private _icons = [];
    if (ctrlIDC _list == 15) then {for "_i" from 0 to ((lnbSize _list) select 0) - 1 do {_names pushBack (_list lnbText [_i, 1])}} else {
        for "_i" from 0 to (lbSize _list) - 1 do {if (_list lbData _i != "") then {_names pushBack (_list lbText _i); _icons pushBack (([configFile >> "CfgWeapons" >> (_list lbData _i)] call (missionNamespace getVariable ["axr_cl_fnc_configMod", {["", ""]}])) select 1)}};
    };
    private _bad = [];
    for "_i" from 1 to (count _names) - 1 do {
        if (_mods && {(_icons select _i) != (_icons select (_i - 1))}) then {continue};
        private _pair = [(_names select (_i - 1)) call _fnc_key, (_names select _i) call _fnc_key];
        private _sorted = +_pair;
        _sorted sort true;
        if (_sorted isNotEqualTo _pair) then {_bad pushBack [_names select (_i - 1), _names select _i]};
    };
    [_names isNotEqualTo [] && {_bad isEqualTo []}, format ["sorted by name: %1 (%2 rows, events %3)", _name, count _names, axrtest_events], str [_bad select [0, 4], _names select [0, 8]]] call axrtest_check;
};
{
    [_x] call _fnc_left;
    [format ["left %1", _x], _l] call _fnc_order;
} forEach [2002, 2008, 2012, 2010, 2014];
{
    [_x] call _fnc_right;
    [format ["right %1", _x], _t] call _fnc_order;
    if (_x == 38) then {"95_or_misc" call axrtest_shot};
} forEach [38, 32, 34, 36, 22];
if (!_axr) exitWith {call axrtest_close};

// ----- + and - on every kind of row -----
{
    _x params ["_tab", "_name"];
    [_tab] call _fnc_right;
    private _n = (lnbSize _t) select 0;
    {
        _t ctrlSetScrollValues [0, -1];
        sleep 0.2;
        _t lnbSetCurSelRow _x;
        sleep 0.8;
        private _rowH = ([15] call axr_fnc_listMetrics) select 2;
        private _whole = ((ctrlPosition _t) select 3) / _rowH;
        private _py = (ctrlPosition (_d displayCtrl 102)) select 1;
        (ctrlPosition _t) params ["", "_y", "", "_h"];
        private _top = ([_t] call axr_fnc_listView) select 0;
        [_whole - floor _whole < 0.1 && {abs (_py - _y - (_x - _top) * _rowH) < 0.2 * _rowH} && {_py + _rowH < _y + _h + 0.01}, format ["whole rows, + on the chosen row: %1 row %2 of %3", _name, _x, _n], str [_whole, _y, _h, _py, _top, _rowH, ctrlScrollValues _t]] call axrtest_check;
        format ["96_or_%1_%2", _name, _x] call axrtest_shot;
    } forEach ([0, 40, _n - 1] select {_x < _n});   // 40: the list jumps to a row in its middle
} forEach [[32, "mags"], [38, "misc"]];

// ----- smoke and flares by colour, magazines by their own colour only -----
[32] call _fnc_right;
private _rows = [];
for "_i" from 0 to ((lnbSize _t) select 0) - 1 do {_rows pushBack [_t lnbData [_i, 0], _t lnbText [_i, 1]]};
private _smoke = _rows select {"smoke round (" in toLower (_x select 1)};
[count _smoke == 1, "one row for the smoke rounds of all colours", str _smoke] call axrtest_check;
{
    if ((_x get "root") == "CfgMagazines") then {
        format ["order family %1: %2", _x get "label", ((_x get "def:options") select 0 select 4) apply {_x select 1}] call axrtest_log;
        private _hits = [];
        {
            private _ammo = getText (configFile >> "CfgMagazines" >> _x >> "ammo");
            private _sim = toLower getText (configFile >> "CfgAmmo" >> _ammo >> "simulation");
            // colours of the tracer may be mixed (Mia 2026-12-26), never what a round does
            private _cls = _x;
            private _does = if ("smoke" in _sim || {"illum" in _sim}) then {_sim} else {
                ["hit", "indirectHit", "indirectHitRange", "caliber", "typicalSpeed", "airFriction", "explosive"] apply {getNumber (configFile >> "CfgAmmo" >> _ammo >> _x)}
            };
            _hits pushBackUnique [_does, ["count", "tracersEvery", "lastRoundsTracer", "initSpeed"] apply {getNumber (configFile >> "CfgMagazines" >> _cls >> _x)}];
        } forEach (_x get "members");
        if (count _hits != 1) then {[false, "a family mixes ammunition", str [_x get "label", _hits]] call axrtest_check};
    };
} forEach axr_autoRecords;
[axr_autoRecords findIf {(_x get "root") == "CfgMagazines"} != -1, "there are magazine families"] call axrtest_check;
if (_smoke isNotEqualTo []) then {
    private _cls = (_smoke select 0) select 0;
    _t lnbSetCurSelRow (_rows findIf {(_x select 0) == _cls});
    sleep 0.8;
    private _cells = (axr_ars get "right") getOrDefault ["cells", []];
    [count _cells >= 5, "colours of the smoke round in the panel", str (_cells apply {ctrlText (_x select 6)})] call axrtest_check;
    "97_or_smoke" call axrtest_shot;
    private _other = _cells findIf {!cbChecked (_x select 5)};
    if (_other >= 0) then {
        [(_cells select _other) select 6] call axr_fnc_uiClick;
        sleep 0.8;
        private _now = _t lnbData [lnbCurSelRow _t, 0];
        [_now != _cls && {isClass (configFile >> "CfgMagazines" >> _now)}, "another colour picked", str [_cls, _now]] call axrtest_check;
        isNil {[_d, 1] call ace_arsenal_fnc_buttonCargo};
        sleep 0.5;
        [_now in backpackMagazines player || {_now in backpackItems player}, "+ puts that colour in", str [_now, backpackItems player]] call axrtest_check;
    };
};

// ----- space needed: last on page 1, not in the tooltip -----
{
    _x params ["_tab", "_name"];
    [_tab] call _fnc_right;
    private _bad = [];
    private _seen = 0;
    for "_i" from 0 to ((((lnbSize _t) select 0) - 1) min 60) step 4 do {
        _t lnbSetCurSelRow _i;
        sleep 0.1;
        private _cls = _t lnbData [_i, 0];
        private _cfg = _cls call CBA_fnc_getItemConfig;
        private _all = (ace_arsenal_statsListRightPanel select ([[32, 34, 36] find _tab, 3] select (_tab == 38)) + 4) select {[_x select 1, _cfg] call ((_x select 4) param [2, {true}])};
        private _page = (_all select [0, 5]) apply {_x select 2};
        _seen = _seen max count _all;
        if (_page isEqualTo [] || {(_page select (count _page - 1)) != localize "STR_axr_stat_space"}) then {_bad pushBack [_cls, _page]};
    };
    [_bad isEqualTo [], format ["space needed is the last line of page 1: %1 (up to %2 lines)", _name, _seen], str (_bad select [0, 3])] call axrtest_check;
    format ["98_or_stats_%1", _name] call axrtest_shot;
} forEach [[32, "mags"], [34, "throw"], [36, "put"], [38, "misc"]];

// ----- every tile that can be picked has equally bright text; the tile with the keyboard -----
{
    _x params ["_name", "_tab"];
    [_tab] call _fnc_left;
    private _cells = (axr_ars get "left") getOrDefault ["cells", []];
    private _bad = [];
    {
        _x params ["", "", "", "", "_value", "", "_button"];
        if ((_button getVariable ["axr_state", 0]) != 1) then {
            private _c = ctrlTextColor (_button getVariable ["axr_text", controlNull]);
            if ((_c select 3) < 0.99) then {_bad pushBack [_value, _c]};
        };
    } forEach _cells;
    [_cells isNotEqualTo [] && {_bad isEqualTo []}, "text of free tiles equally bright: " + _name, str _bad] call axrtest_check;
    format ["98_or_%1", _name] call axrtest_shot;
} forEach [["uniform", 2010], ["rifle", 2002]];

// ----- sorted by checklist: by mod, then by name; the group names stay -----
private _combo = _d displayCtrl 16;
private _own = -1;
for "_i" from 0 to (lbSize _combo) - 1 do {if ("checklist" in toLower (_combo lbData _i)) then {_own = _i}};
[_own >= 0, "sort by checklist is there"] call axrtest_check;
if (_own >= 0) then {
    axrtest_events = [];
    _combo lbSetCurSel _own;
    sleep 1.5;
    ["checklist", _l, true] call _fnc_order;
    private _runs = [];
    for "_i" from 0 to (lbSize _l) - 1 do {
        if (_l lbData _i != "") then {
            private _mod = ([configFile >> "CfgWeapons" >> (_l lbData _i)] call axr_cl_fnc_configMod) select 1;
            if (_runs isEqualTo [] || {(_runs select (count _runs - 1)) != _mod}) then {_runs pushBack _mod};
        };
    };
    [count _runs > 1 && {count _runs == count (_runs arrayIntersect _runs)}, "checklist: every mod in one block", str _runs] call axrtest_check;
    private _labels = 0;
    for "_i" from 0 to (lbSize _l) - 1 do {if (_l lbTextRight _i != "") then {_labels = _labels + 1}};
    [_labels > 0, "group names after sorting by checklist", str _labels] call axrtest_check;
    "99_or_checklist" call axrtest_shot;
    _combo lbSetCurSel 0;
    sleep 1;
    ["back to names", _l] call _fnc_order;
};
call axrtest_close;
