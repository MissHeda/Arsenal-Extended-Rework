// Phase cargo: defaults, folds, tooltips, space and the container list (Mia 2026-12-25)
{
    _x params ["_name", "_want"];
    [([_name, "default"] call cba_settings_fnc_get) isEqualTo _want, format ["default of %1: %2", _name, _want]] call axrtest_check;
} forEach [["axr_showIcon", true], ["axr_showTick", false], ["axr_showBorder", true]];
axr_showIcon = true;
axr_showTick = false;
axr_showBorder = true;
player forceAddUniform "U_I_E_Uniform_01_tanktop_F";
for "_i" from 1 to 3 do {player addItemToUniform "ACE_EarPlugs"};
call axrtest_open;
private _d = call axrtest_display;
private _fnc_tab = {
    params ["_idc"];
    private _code = "";
    private _walk = {
        params ["_cfg"];
        {
            if (getNumber (_x >> "idc") == _idc && {isText (_x >> "onButtonClick")}) exitWith {_code = getText (_x >> "onButtonClick")};
            if (isClass (_x >> "controls")) then {[_x >> "controls"] call _walk};
            if (_code != "") exitWith {};
        } forEach ("true" configClasses _cfg);
    };
    [configFile >> "ace_arsenal_display" >> "controls"] call _walk;
    private _ctrl = _d displayCtrl _idc;
    isNil {[_ctrl] call compile _code};
    sleep 1;
};
[2010] call _fnc_tab;
isNil {[_d, _d displayCtrl 38] call ace_arsenal_fnc_fillRightPanel};
sleep 1;
private _t = _d displayCtrl 15;
private _fnc_rows = {(lnbSize _t) select 0};
private _fnc_row = {params ["_cls"]; private _r = -1; for "_i" from 0 to (call _fnc_rows) - 1 do {if ((_t lnbData [_i, 0]) == _cls) exitWith {_r = _i}}; _r};

// ----- tooltips -----
private _fnc_tips = {
    params ["_name", "_side"];
    private _bad = [];
    private _tips = [];
    {
        _x params ["", "", "", "", "_value", "", "_button"];
        if (!isNull _button) then {
            [_button] call axr_fnc_uiHint;
            private _tip = ctrlTooltip _button;
            private _lines = _tip splitString toString [10];
            private _state = _button getVariable ["axr_state", 0];
            _tips pushBack [_state, _lines];
            // free: the name alone; blocked: why, a blank line, the name
            private _name = _lines param [count _lines - 1, ""];
            private _good = _name != "" && {_name == trim _name} && {!(": " in _name)} && {if (_state == 1) then {
                count _lines >= 3 && {(_lines select (count _lines - 2)) == " "} && {((_lines select 0) select [0, 2]) == "! "}
            } else {count _lines == 1}};
            if (!_good) then {_bad pushBack [_value, _state, _lines]};
        };
    } forEach ((axr_ars get _side) getOrDefault ["cells", []]);
    [_tips isNotEqualTo [] && {_bad isEqualTo []}, format ["tooltips built alike: %1 (%2, blocked %3)", _name, count _tips, {(_x select 0) == 1} count _tips], str _bad] call axrtest_check;
    {format ["cargo tip %1 %2", _name, _x] call axrtest_log} forEach _tips;
};
["tank top", "left"] call _fnc_tips;

// ----- the + button and the amounts stay where they are, with and without a scroll bar -----
private _fnc_where = {
    params ["_name"];
    private _sel = lnbCurSelRow _t;
    private _view = [_t] call axr_fnc_listView;
    format ["cargo where %1: rows %2 view %3 list %4 columns %5 minus %6 plus %7 sel %8", _name, call _fnc_rows, _view, (ctrlPosition _t) apply {_x / pixelW}, lnbGetColumnsPosition _t, (ctrlPosition (_d displayCtrl 101)) apply {_x / pixelW}, (ctrlPosition ((axr_ars get "ends") select 1)) apply {_x / pixelW}, _sel] call axrtest_log;
    [ctrlPosition (_d displayCtrl 101), ctrlPosition ((axr_ars get "ends") select 1), (_view select 4) > 0]
};
private _fnc_search = {
    private _sb = _d displayCtrl 19;
    _sb ctrlSetText _this;
    isNil {[_d, _sb, false] call ace_arsenal_fnc_handleSearchbar};
    sleep 0.6;
};
// all magazines: more rows than fit
isNil {[_d, _d displayCtrl 32] call ace_arsenal_fnc_fillRightPanel};
sleep 1;
_t lnbSetCurSelRow 3;
sleep 0.8;
private _long = ["long list"] call _fnc_where;
"90_cg_long" call axrtest_shot;
(_t lnbText [3, 1]) call _fnc_search;
_t lnbSetCurSelRow 0;
sleep 0.8;
private _short = ["short list"] call _fnc_where;
"91_cg_short" call axrtest_shot;
private _amountEnd = ((ctrlPosition _t) select 0) + ((lnbGetColumnsPosition _t) select 2) * ((ctrlPosition _t) select 2) + 0.0078 + ("000" getTextWidth [([15] call axr_fnc_listMetrics) select 0, ctrlFontHeight _t]);
[_amountEnd <= ((_short select 1) select 0) + 1.5 * pixelW, "three digits fit before the + button", str [_amountEnd, _short select 1]] call axrtest_check;
[(_long select 2) && {!(_short select 2)}, "one list scrolls, the other does not", str [_long, _short]] call axrtest_check;
format ["cargo plusOff %1 res %2 pixelW %3 grid %4 safeZoneW %5 list %6", [] call axr_fnc_barWidth, getResolution select [0, 2], pixelW, pixelGridNoUIScale, safeZoneW, ctrlPosition _t] call axrtest_log;
[abs (((_long select 1) select 0) - ((_short select 1) select 0)) < pixelW && {abs (((_long select 0) select 0) - ((_short select 0) select 0)) < pixelW}, "+ and - stay where they are when the scroll bar comes", str [_long, _short]] call axrtest_check;
"" call _fnc_search;
isNil {[_d, _d displayCtrl 38] call ace_arsenal_fnc_fillRightPanel};
sleep 1;

// ----- right end: logos as in the left list, the + on the selected row, right at the scroll bar -----
private _fnc_ends = {
    params ["_name"];
    (axr_ars get "ends") params ["", "_plus", "_pool"];
    ([_t] call axr_fnc_listView) params ["_first", "_fits", "_rowH", "", "_more"];
    private _sel = lnbCurSelRow _t;
    (ctrlPosition _t) params ["_x0", "_y0"];
    private _edge = _x0 + (((axr_ars get "right") get "orig15") select 2) - ([true] call axr_fnc_barWidth);
    private _want = [];
    for "_i" from round _first to ((round _first + floor (_fits + 0.01)) min (call _fnc_rows)) - 1 do {
        if (_i != _sel) then {private _logo = [_t lnbData [_i, 0], ace_arsenal_enableModIcons] call axr_fnc_rowLogo; if (_logo != "") then {_want pushBack [_i, _logo]}};
    };
    private _have = (_pool select {ctrlShown _x}) apply {[round (_first + (((ctrlPosition _x) select 1) - _y0) / _rowH), ctrlText _x]};
    [_have isEqualTo _want && {_want isNotEqualTo []}, "every row has its logo, the selected one none: " + _name, str [count _have, count _want, _sel, (_have - _want) select [0, 3], (_want - _have) select [0, 3]]] call axrtest_check;
    (ctrlPosition _plus) params ["_x1", "_y1", "_w1"];
    private _over = (_pool select {ctrlShown _x}) select {(ctrlPosition _x) params ["_x2", "", "_w2"]; _x2 < _x1 + 0.5 * pixelW || {_x2 + _w2 > _x1 + _w1 - 0.5 * pixelW}};
    [_over isEqualTo [], "logos stay inside the edges of the +: " + _name, str (_over apply {ctrlPosition _x})] call axrtest_check;
    [ctrlShown _plus && {abs (_x1 + _w1 - _edge) < 1.5 * pixelW} && {abs (_y1 - ((ctrlPosition (_d displayCtrl 101)) select 1)) < 0.5 * pixelH} && {ctrlEnabled _plus isEqualTo ctrlEnabled (_d displayCtrl 102)}, "+ at the scroll bar, on the selected row: " + _name, str [(_x1 + _w1 - _edge) / pixelW, _y1, _sel, _first]] call axrtest_check;
};
isNil {[_d, _d displayCtrl 32] call ace_arsenal_fnc_fillRightPanel};
sleep 1;
_t lnbSetCurSelRow 5;
sleep 0.6;
["magazines"] call _fnc_ends;
axrtest_shotWait = 8;   // outside is late on a busy machine
"98_cg_ends" call axrtest_shot;
_t lnbSetCurSelRow ((call _fnc_rows) - 1);
sleep 0.8;
["last row"] call _fnc_ends;
"99_cg_last" call axrtest_shot;
axrtest_shotWait = 1.7;
private _icons = ace_arsenal_enableModIcons;
ace_arsenal_enableModIcons = 0;
sleep 0.4;
[((axr_ars get "ends") select 2) findIf {ctrlShown _x} < 0, "ACE's setting without mod icons: none here either"] call axrtest_check;
ace_arsenal_enableModIcons = _icons;
isNil {[_d, _d displayCtrl 38] call ace_arsenal_fnc_fillRightPanel};
sleep 1;
_t lnbSetCurSelRow (["ACE_EarPlugs"] call _fnc_row);
sleep 0.6;
if ((([_t] call axr_fnc_listView) select 4) == 0) then {["no scroll bar"] call _fnc_ends};

// ----- an item that does not fit: the bright bar still reaches to the + (Mia 2026-12-26), with and without a scroll bar -----
axrtest_shotWait = 8;
private _fnc_nofit = {
    params ["_name"];
    private _i = -1;
    for "_r" from 0 to (call _fnc_rows) - 1 do {if !(uniformContainer player canAdd [_t lnbData [_r, 0], 1]) exitWith {_i = _r}};
    if (_i < 0) exitWith {format ["cargo nofit %1: everything fits", _name] call axrtest_log};
    _t lnbSetCurSelRow _i;
    sleep 0.8;
    (axr_ars get "ends") params ["_strip", "_plus"];
    private _p = ctrlPosition _strip;
    format ["cargo nofit %1: row %2 %3 enabled %4 strip %5 %6 plus %7 engine %8", _name, _i, _t lnbData [_i, 0], ctrlEnabled _plus, ctrlShown _strip, _p, ctrlPosition _plus, ctrlPosition (_d displayCtrl 102)] call axrtest_log;
    [!ctrlEnabled _plus && {ctrlShown _plus} && {(([_t] call axr_fnc_listView) select 4) == 0 || {ctrlShown _strip && {abs ((_p select 0) + (_p select 2) - ((ctrlPosition _plus) select 0)) < 0.5 * pixelW}}}, "an item that does not fit: bright bar up to the +: " + _name, str [_p, ctrlPosition _plus]] call axrtest_check;
};
isNil {[_d, _d displayCtrl 32] call ace_arsenal_fnc_fillRightPanel};
sleep 1;
["magazines"] call _fnc_nofit;
"95_cg_nofit" call axrtest_shot;
isNil {[_d, _d displayCtrl 36] call ace_arsenal_fnc_fillRightPanel};
sleep 1;
["explosives"] call _fnc_nofit;
"96_cg_nofit_short" call axrtest_shot;
// ----- automatic families: ACE's extra tabs, chemlights, trip flares -----
private _fnc_one = {
    params ["_name", "_part", "_max"];
    private _rows = [];
    for "_r" from 0 to (call _fnc_rows) - 1 do {if ((toLowerANSI _part) in toLowerANSI (_t lnbData [_r, 0])) then {_rows pushBack (_t lnbData [_r, 0])}};
    [_rows isNotEqualTo [] && {count _rows <= _max}, format ["grouped: %1", _name], str _rows] call axrtest_check;
};
["trip flares", "FlareTripMine", 1] call _fnc_one;
isNil {[_d, _d displayCtrl 34] call ace_arsenal_fnc_fillRightPanel};
sleep 1;
["chemlights (all, Hi, Ultra-Hi, IR)", "chemlight", 4] call _fnc_one;
"97_cg_throw" call axrtest_shot;
{
    if (!isNil "_x" && {"ChemicalDetector_01_black_F" in (_x select 0)}) then {
        isNil {[_d, _d displayCtrl (61 + 2 * _forEachIndex)] call ace_arsenal_fnc_fillRightPanel};
        sleep 1;
        ["chemical detectors", "ChemicalDetector_01_", 2] call _fnc_one;
        "97_cg_tools" call axrtest_shot;
    };
} forEach (missionNamespace getVariable ["ace_arsenal_customRightPanelButtons", []]);
{if ((_x select 0) == "CfgMagazines" || {(_x select 3) findIf {"ace_" in toLowerANSI (_x select 0)} != -1}) then {format ["cargo family %1: %2", _x select 2, (_x select 3) apply {_x select 0}] call axrtest_log}} forEach (uiNamespace getVariable ["axr_auto", []]);
isNil {[_d, _d displayCtrl 38] call ace_arsenal_fnc_fillRightPanel};
sleep 1;
axrtest_shotWait = 1.7;

// ----- space: bottom line, stats page -----
private _words = axr_ars getOrDefault ["loadWords", []];
private _max = maxLoad uniformContainer player;
private _text = ctrlText (_words param [1, controlNull]);
[_max > 0 && {_text == format ["%1 / %2 (%3 %4)", (round (10 * _max * loadUniform player)) / 10, _max, round (100 * loadUniform player), "%"]}, "space used of the whole", str [_text, _max, loadUniform player]] call axrtest_check;
private _bad = [];
for "_i" from 0 to (call _fnc_rows) - 1 do {if ([_t lnbData [_i, 0]] call axr_fnc_itemMass <= 0) then {_bad pushBack (_t lnbData [_i, 0])}};
format ["cargo items without mass: %1", _bad] call axrtest_log;
private _mass = ["ACE_EarPlugs"] call axr_fnc_itemMass;
[_mass == getNumber (configFile >> "CfgWeapons" >> "ACE_EarPlugs" >> "ItemInfo" >> "mass"), "space of an item is its mass", str _mass] call axrtest_check;
_t lnbSetCurSelRow (["ACE_EarPlugs"] call _fnc_row);
sleep 0.5;
private _stats = (allControls _d) select {ctrlType _x == 0 && {ctrlFade _x < 0.5}} apply {ctrlText _x};
[localize "STR_axr_stat_space" in _stats, "space needed stands on the stats page", str (_stats select {_x != ""} select [0, 30])] call axrtest_check;
"92_cg_stats" call axrtest_shot;
private _before = _text;
isNil {[_d, 1] call ace_arsenal_fnc_buttonCargo};
sleep 0.4;
[ctrlText (_words select 1) != _before || {_mass == 0}, "the numbers follow a click on +", str [_before, ctrlText (_words select 1)]] call axrtest_check;

// ----- squares: none on the selected row, name clear of the picture -----
private _r = -1;
for "_i" from 0 to (call _fnc_rows) - 1 do {if ([true, "CfgWeapons", _t lnbData [_i, 0]] call axr_fnc_hasOptions) exitWith {_r = _i}};
[_r >= 0, "a row with options in the container list"] call axrtest_check;
if (_r >= 0) then {
    _t lnbSetCurSelRow _r;
    sleep 0.8;
    private _marks = (((axr_ars get "marks") getOrDefault [15, []]) select {ctrlShown _x}) apply {_x getVariable ["axr_row", -1]};
    [_marks isNotEqualTo [] && {!((lnbCurSelRow _t) in _marks)}, "no squares behind the - button", str [lnbCurSelRow _t, _marks]] call axrtest_check;
    ["container item", "right"] call _fnc_tips;
    ["with options"] call _fnc_where;
    "93_cg_selected" call axrtest_shot;
    _t lnbSetCurSelRow ([_r + 1, _r - 1] select (_r > 0));
    sleep 0.6;
    _marks = (((axr_ars get "marks") getOrDefault [15, []]) select {ctrlShown _x}) apply {_x getVariable ["axr_row", -1]};
    [_r in _marks || {((axr_ars get "right") get "mode") != "cargo"}, "squares back when another row is chosen", str [_r, _marks]] call axrtest_check;
};
private _columns = (lnbGetColumnsPosition _t) apply {_x * ((ctrlPosition _t) select 2)};
private _row = (([15] call axr_fnc_listMetrics) select 2) / pixelH * pixelW;
[(_columns select 1) >= (_columns select 0) + _row, "name starts behind the picture", str [_columns, _row]] call axrtest_check;
[abs ((_columns select 0) + 0.0078 - _row) < pixelW, "picture starts right where the - button ends", str [_columns, _row]] call axrtest_check;

// ----- folded blocks are open again the next time -----
{[_x select 3] call axr_fnc_uiFold} forEach +((axr_ars get "left") get "blocks");
sleep 0.4;
[(axr_layout select 1) isNotEqualTo [], "folded now", str axr_layout] call axrtest_check;
call axrtest_close;
call axrtest_open;
_d = call axrtest_display;
[2010] call _fnc_tab;
[(axr_layout select 1) isEqualTo [] && {((axr_ars get "left") getOrDefault ["cells", []]) findIf {!isNull (_x select 6) && {!ctrlShown (_x select 6)}} == -1}, "all open after the Arsenal was closed", str axr_layout] call axrtest_check;
"94_cg_reopened" call axrtest_shot;
// more tooltips
{
    _x params ["_name", "_class", "_tab"];
    call axrtest_close;
    if (_tab == 2008) then {player addHeadgear _class} else {player addWeapon _class};
    call axrtest_open;
    _d = call axrtest_display;
    [_tab] call _fnc_tab;
    [_name, "left"] call _fnc_tips;
} forEach [["cap", "bwsk_Cap_Fleck", 2008], ["helmet", "H_HelmetB", 2008], ["rifle", "bwsk_mcc_HK416A8_556_11_BLK_HK", 2002]];
call axrtest_close;
