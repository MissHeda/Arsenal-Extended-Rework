// Phase catalog: the catalogue window (Mia 2026-12-25): button, tiles, tabs, search, scrolling, options, taking, closing.
// No real input: everything goes through the functions the handlers call, unscheduled as from the window.
private _theCtrl = controlNull;
player forceAddUniform "U_B_CombatUniform_mcam";
player addVest "V_PlateCarrier1_rgr";
player addBackpack "B_Kitbag_mcamo";
player addItemToBackpack "FirstAidKit";
call axrtest_open;
private _d = call axrtest_display;
private _fnc_left = {_this call axrtest_tab; sleep 1};
private _fnc_right = {isNil {[_d, _d displayCtrl _this, false] call ace_arsenal_fnc_fillRightPanel}; sleep 0.8};
private _fnc_open = {   // side -> opened
    axrtest_side = _this;
    private _t0 = diag_tickTime;
    isNil {[axrtest_side] call axr_fnc_catOpen};
    format ["catalog time open: %1 ms (%2 entries)", ((diag_tickTime - _t0) * 1000) toFixed 1, count (axr_cat getOrDefault ["entries", []])] call axrtest_log;
    sleep 0.4;
    count axr_cat > 0 && {!isNull (axr_cat get "display")}
};
private _fnc_shut = {isNil {[] call axr_fnc_catClose}; sleep 0.6};
private _fnc_worn = {getUnitLoadout player};
private _fnc_listed = {   // list, class: its row is selected and whole in view
    params ["_idc", "_class"];
    private _l = _d displayCtrl _idc;
    private _row = lbCurSel _l;
    private _rowH = getNumber (configFile >> "ace_arsenal_display" >> "controls" >> "leftTabContent" >> "rowHeight");
    if (_rowH == 0) then {_rowH = call compile getText (configFile >> "ace_arsenal_display" >> "controls" >> "leftTabContent" >> "rowHeight")};
    private _top = _row * _rowH - ((ctrlScrollValues _l) select 0) * ((lbSize _l * _rowH - ((ctrlPosition _l) select 3)) max 0);
    private _data = _l lbData _row;
    if (_idc == 13 && {ace_arsenal_currentLeftPanel in [2002, 2004, 2006]}) then {_class = _class call ace_arsenal_fnc_baseWeapon; _data = _data call ace_arsenal_fnc_baseWeapon};
    [_data == _class && {_top > -2 * pixelH} && {_top + _rowH < ((ctrlPosition _l) select 3) + 2 * pixelH}, format ["taken item selected and in view in list %1", _idc],
        str [_data, _class, _row, lbSize _l, _top / _rowH, ctrlScrollValues _l]] call axrtest_check;
};
private _fnc_tile = {   // entry -> its tile, [] when it has none now
    params ["_index"];
    private _tiles = axr_cat get "tiles";
    private _i = _tiles findIf {(_x select 6) == _index};
    if (_i < 0) then {[]} else {_tiles select _i}
};
private _fnc_inView = {   // entry: whole tile between the edges
    private _tile = [_this] call _fnc_tile;
    _tile isNotEqualTo [] && {(_tile select 7) >= 0} && {(_tile select 7) + (axr_cat get "tileH") <= (axr_cat get "viewH")}
};
// every tile shows the entry that belongs there, name and place
private _fnc_tilesOk = {
    params ["_name"];
    private _shown = axr_cat get "shown";
    private _cols = axr_cat get "cols";
    private _rowH = axr_cat get "rowH";
    private _scroll = round (axr_cat get "scroll");
    private _bad = [];
    private _seen = 0;
    {
        private _tile = _x;
        private _index = _tile select 6;
        private _pos = ctrlPosition (_tile select 0);
        if (_index < 0) then {
            if (ctrlShown (_tile select 0)) then {_bad pushBack ["empty tile shown", _forEachIndex]};
        } else {
            _seen = _seen + 1;
            private _k = _shown find _index;
            private _y = floor (_k / _cols) * _rowH - _scroll;
            if (_k < 0 || {abs ((_pos select 1) / pixelH - _y) > 0.6}) then {_bad pushBack [_index, _k, _pos select 1, _y]};
            private _want = (((axr_cat get "own") getOrDefault [_index, (axr_cat get "entries") select _index]) select 1) select [0, 3];
            if (((ctrlText (_tile select 2)) select [0, 3]) != _want && {!(" " in _want)}) then {_bad pushBack [ctrlText (_tile select 2), _want]};
        };
    } forEach (axr_cat get "tiles");
    // what is in view has to have a tile
    private _from = floor (_scroll / _rowH) * _cols;
    private _until = (ceil ((_scroll + (axr_cat get "viewH")) / _rowH) * _cols - 1) min (count _shown - 1);
    for "_k" from _from to _until do {
        if (([_shown select _k] call _fnc_tile) isEqualTo []) then {_bad pushBack ["no tile", _k]};
    };
    [_bad isEqualTo [], format ["tiles right: %1 (%2 tiles, %3 entries)", _name, _seen, count _shown], str (_bad select [0, 4])] call axrtest_check;
};

// ----- one line per side without holes, above the sort fields: left search bar, magnifier, catalogue, gear; right mirrored (v13) -----
2010 call _fnc_left;
38 call _fnc_right;
private _button = axr_ars get "catButton";
{
    _x params ["_line", "_field", "_list", "_name"];
    private _pos = _line apply {ctrlPosition _x};
    private _pf = ctrlPosition (_d displayCtrl _field);
    private _pl = ctrlPosition (_d displayCtrl _list);
    private _gap = 3 * pixelW * pixelGridNoUIScale * 0.25;
    private _holes = 0;
    for "_i" from 1 to (count _pos - 1) do {
        private _space = (_pos select _i select 0) - (_pos select (_i - 1) select 0) - (_pos select (_i - 1) select 2);
        if (_space < -pixelW || {_space > _gap}) then {_holes = _holes + 1};
    };
    [_holes == 0 && {_line findIf {!ctrlShown _x} == -1} && {_pos findIf {(_x select 1) + (_x select 3) > (_pf select 1) + pixelH} == -1}
        && {abs ((_pl select 1) - (_pf select 1) - (_pf select 3)) < 1.5 * pixelH},
        "search, catalogue in one line, list right below the sort fields: " + _name, str [_pos, _pf, _pl]] call axrtest_check;
} forEach [
    [[_d displayCtrl 18, _d displayCtrl 41, _button, axr_ars get "gear"], 16, 13, "left"],
    [[_d displayCtrl 42, _d displayCtrl 19], 17, 15, "contents"],
    [[_d displayCtrl 42, _d displayCtrl 19], 17, 14, "attachments"]
];
"70_ca_button" call axrtest_shot;
isNil {[_d] call ace_arsenal_fnc_buttonHide};
sleep 0.5;
[!ctrlShown _button, "button gone with ACE's interface"] call axrtest_check;
isNil {[_d] call ace_arsenal_fnc_buttonHide};
sleep 0.5;
[ctrlShown _button, "button back with ACE's interface"] call axrtest_check;
2008 call _fnc_left;
sleep 0.5;
[ctrlShown _button, "helmets: button there"] call axrtest_check;

// ----- every kind of category: layout, worn item, scrolling to the end -----
{
    _x params ["_leftTab", "_rightTab", "_side", "_name"];
    _leftTab call _fnc_left;
    if (_rightTab > 0) then {_rightTab call _fnc_right};
    private _worn = call _fnc_worn;
    private _opened = _side call _fnc_open;
    [_opened, "catalogue opens: " + _name] call axrtest_check;
    if (!_opened) then {continue};
    private _entries = axr_cat get "entries";
    private _mark = axr_cat get "mark";
    format ["catalog %1: %2 entries, %3 tabs, %4 x %5 tiles of %6 x %7 px, view %8 px, res %9", _name, count _entries, count (axr_cat get "tabs"), axr_cat get "cols",
        axr_cat get "rows", axr_cat get "tileW", axr_cat get "tileH", axr_cat get "viewH", getResolution select [0, 2]] call axrtest_log;
    [_entries isNotEqualTo [] && {count (axr_cat get "shown") == count _entries}, "all entries on the tab All: " + _name] call axrtest_check;
    if (_mark >= 0) then {[_mark call _fnc_inView, "worn item marked and in view: " + _name, str (_entries select _mark)] call axrtest_check};
    // everything inside the screen and the window
    (axr_cat get "rect") params ["_wx", "_wy", "_ww", "_wh"];
    private _out = (allControls (axr_cat get "display")) select {
        (ctrlPosition _x) params ["_x0", "_y0", "_w0", "_h0"];
        isNull (ctrlParentControlsGroup _x) && {ctrlShown _x} && {!(_x isEqualTo (axr_cat get "park"))} && {_w0 < safeZoneW - pixelW}
            && {_x0 < _wx - pixelW || {_y0 < _wy - pixelH} || {_x0 + _w0 > _wx + _ww + pixelW} || {_y0 + _h0 > _wy + _wh + pixelH}}
    };
    [_out isEqualTo [] && {_wx >= safeZoneX} && {_wy >= safeZoneY} && {_wx + _ww <= safeZoneX + safeZoneW} && {_wy + _wh <= safeZoneY + safeZoneH},
        "controls inside the window: " + _name, str (_out apply {[ctrlClassName _x, ctrlPosition _x]})] call axrtest_check;
    [_name + " open"] call _fnc_tilesOk;
    ("71_ca_" + _name) call axrtest_shot;
    // class name, stats as ACE shows them, outlines
    private _cls = axr_cat get "cls";
    [[_cls in ctrlTooltip (axr_cat get "bigHit"), !(endl in ctrlTooltip (axr_cat get "bigHit"))] select (_cls == ""), "class name in the tooltip on the right: " + _name, ctrlTooltip (axr_cat get "bigHit")] call axrtest_check;
    private _hasStats = !(_leftTab in [2033, 2035, 2037]);
    private _names = ((axr_cat get "statPool") select {ctrlShown (_x select 0)}) apply {ctrlText (_x select 0)};
    [count _names == (axr_cat get "statCount") && {(_names isNotEqualTo []) isEqualTo (_hasStats && {_cls != ""})}, "stats on the right: " + _name, str _names] call axrtest_check;
    if (_side == "left" && {_hasStats} && {_cls != ""}) then {
        // the first page of ACE's own box, line by line
        private _aceNames = [];
        private _all = ((_d displayCtrl 13) lbData (0 max lbCurSel (_d displayCtrl 13)));
        private _tab = [2002, 2004, 2006, 2010, 2012, 2014, 2008] find _leftTab;
        private _cfg = configFile >> (["CfgWeapons", "CfgVehicles"] select (_leftTab == 2014)) >> _all;
        _aceNames = ((ace_arsenal_statsListLeftPanel select _tab) select {[_x select 1, _cfg] call ((_x select 4) param [2, {true}])}) apply {_x select 2};
        [count _aceNames == count _names && {(_names select 0) == (_aceNames select 0)}, "stats: every line ACE has: " + _name, str [_names, _aceNames]] call axrtest_check;
    };
    (ctrlPosition (axr_cat get "statGroup")) params ["", "_sy", "", "_sh"];
    private _st = axr_ars get "cat";
    (_st get "orig") params ["", "_oy", "", "_oh"];
    private _by = (ctrlPosition ((axr_cat get "buttons") select 0)) select 1;
    [_oh > 0 && {_oy + _oh <= _sy + pixelH} && {_sy + _sh <= _by + pixelH}, "options, stats and button below each other: " + _name, str [_oy, _oh, _sy, _sh, _by]] call axrtest_check;
    // stats scroll only when the options really need the room, and then the values end left of the bar
    private _pool = (axr_cat get "statPool") select {ctrlShown (_x select 0)};
    private _end = 0;
    private _right = 0;
    {
        (ctrlPosition (_x select 1)) params ["_tx", "_ty", "_tw", "_th"];
        _end = _end max (_ty + _th);
        _right = _right max (_tx + _tw - 0.008);
    } forEach _pool;
    private _scrolls = _end > _sh + pixelH;
    private _optH = if (isNil {_st get "rec"}) then {0} else {(_st get "height") * pixelH * pixelGridNoUIScale * 0.25};
    private _room = (axr_cat get "statRoom") select 3;
    [!_scrolls || {_sh >= 0.5 * _room - 2 * pixelH && {_sh + _optH >= _room - 4 * (axr_cat get "unit") * pixelH}}, "stats use the free room: " + _name, str [_scrolls, _end, _sh, _optH, _room]] call axrtest_check;
    private _clear = ((ctrlPosition (axr_cat get "statGroup")) select 2) - _right;
    [_pool isEqualTo [] || {_clear >= ([1.5, 5.5] select _scrolls) * (axr_cat get "unit") * pixelW}, "stat values clear of the scroll bar: " + _name, str [_scrolls, _clear]] call axrtest_check;
    private _wornCls = axr_cat get "wornCls";
    private _worns = !isNil "_wornCls";
    [_worns isEqualTo (_side == "left" || {_rightTab in [22, 24, 26, 28]}) && {!_worns || {_wornCls == _cls}}, "the worn item is the one marked at first: " + _name] call axrtest_check;
    private _ticked = {ctrlShown (axr_cat get "wornLine") && {((ctrlPosition (axr_cat get "wornLine")) select 2) > 0}};
    private _framed = {((ctrlPosition ((axr_cat get "frame") select 0)) select 2) > 0};
    [(call _ticked) isEqualTo (_worns && {_mark >= 0}), "line only below a worn item: " + _name] call axrtest_check;
    if (_worns && {_mark >= 0}) then {
        private _other = (axr_cat get "shown") findIf {_x != _mark && {_x call _fnc_inView}};
        if (_other >= 0) then {
            axrtest_index = (axr_cat get "shown") select _other;
            private _pw = ctrlPosition (axr_cat get "wornLine");
            isNil {[axrtest_index] call axr_fnc_catMark};
            [call _framed && {call _ticked} && {(ctrlPosition (axr_cat get "wornLine")) isEqualTo _pw}, "another tile marked: the worn one keeps its line: " + _name] call axrtest_check;
            ("71b_ca_other_" + _name) call axrtest_shot;
            axrtest_index = _mark;
            isNil {[axrtest_index] call axr_fnc_catMark};
        };
    };
    private _sorts = [];
    for "_i" from 0 to lbSize (axr_cat get "sortBox") - 1 do {_sorts pushBack ((axr_cat get "sortBox") lbData _i)};
    [_sorts isNotEqualTo [] && {_sorts findIf {"checklist" in toLower _x} < 0}, "no sort by checklist in the catalogue: " + _name, str _sorts] call axrtest_check;
    // down in steps of a wheel turn, then to the end at once; the longest and the average step
    private _steps = [];
    axrtest_ms = 0;
    isNil {[0, true] call axr_fnc_catScroll};
    for "_i" from 1 to 40 do {
        isNil {
            private _t0 = diag_tickTime;
            [(axr_cat get "scroll") + 0.75 * (axr_cat get "rowH"), true] call axr_fnc_catScroll;
            axrtest_ms = (diag_tickTime - _t0) * 1000;
        };
        _steps pushBack axrtest_ms;
        if ((axr_cat get "scroll") >= (axr_cat get "max")) exitWith {};
    };
    private _sum = 0;
    {_sum = _sum + _x} forEach _steps;
    format ["catalog time scroll %1: %2 steps, average %3 ms, longest %4 ms", _name, count _steps, (_sum / count _steps) toFixed 2, (selectMax _steps) toFixed 2] call axrtest_log;
    [_name + " on the way"] call _fnc_tilesOk;
    isNil {[1e9, true] call axr_fnc_catScroll};
    [_name + " end"] call _fnc_tilesOk;
    private _lastEntry = (axr_cat get "shown") select (count (axr_cat get "shown") - 1);
    [_lastEntry call _fnc_inView, "last entry in view at the end: " + _name] call axrtest_check;
    sleep 0.3;
    private _values = ctrlScrollValues (axr_cat get "group");
    [_values findIf {_x > 0} < 0, "the engine does not scroll the tiles itself: " + _name, str _values] call axrtest_check;
    ("72_ca_end_" + _name) call axrtest_shot;
    [(call _fnc_worn) isEqualTo _worn, "looking changes nothing on the unit: " + _name] call axrtest_check;
    call _fnc_shut;
    [count axr_cat == 0 && {!("cat" in axr_ars)} && {!isNull (call axrtest_display)}, "closed, the Arsenal stays: " + _name] call axrtest_check;
} forEach [[2010, -1, "left", "uniforms"], [2002, -1, "left", "rifles"], [2002, 22, "right", "optics"], [2014, 32, "right", "contents"], [2033, -1, "left", "faces"], [2035, -1, "left", "voices"]];

// ----- the row of categories: every tab in the same window, also from the right side; nothing changes on the unit -----
2010 call _fnc_left;
(_d displayCtrl 18) ctrlSetText "abc";   // ACE empties it with another tab: must not come back
if ("left" call _fnc_open) then {
    private _window = axr_cat get "display";
    private _worn = call _fnc_worn;
    private _nav = axr_cat get "nav";
    [count _nav == 18 && {(_nav apply {_x select 0}) isEqualTo [2002, 2004, 2006, 2008, 2010, 2012, 2014, 2016, 2018, 2020, 2022, 2024, 2026, 2029, 2031, 2033, 2035, 2037]}
        && {_nav findIf {ctrlText (_x select 2) == "" || {ctrlText (_x select 3) == ""}} < 0}, "row of all 18 categories with picture and name", str (_nav apply {[_x select 0, ctrlText (_x select 3)]})] call axrtest_check;
    private _ids = _nav apply {_x select 0};
    private _took = [];
    {
        private _idc = _x;
        private _button = ((axr_cat get "nav") select ((axr_cat get "nav") findIf {(_x select 0) == _idc})) select 1;
        if (!ctrlEnabled _button) then {
            format ["catalog row: %1 is off in ACE", _idc] call axrtest_log;
            continue;
        };
        private _before = ace_arsenal_currentLeftPanel;
        axr_cat set ["goto", _idc];
        private _t0 = diag_tickTime;
        waitUntil {ace_arsenal_currentLeftPanel == _idc || {diag_tickTime - _t0 > 10}};
        sleep 0.3;
        private _ok = count axr_cat > 0 && {(axr_cat get "display") isEqualTo _window} && {!isNull _window} && {ace_arsenal_currentLeftPanel == _idc}
            && {((axr_cat get "panels") select 0) == _idc} && {(axr_cat get "side") == "left"};
        [_ok, format ["row: from %1 to %2 in the same window", _before, _idc], str [ace_arsenal_currentLeftPanel, count axr_cat]] call axrtest_check;
        if (!_ok) exitWith {};
        private _on = (axr_cat get "nav") select {ctrlShown (_x select 4)};
        [count _on == 1 && {((_on select 0) select 0) == _idc}, format ["row: %1 is the one lit", _idc]] call axrtest_check;
        ["category " + str _idc] call _fnc_tilesOk;
        _took pushBack round (axr_cat get "ms");
        if (_idc in [2002, 2008, 2020, 2037]) then {(format ["71c_ca_row_%1", _idc]) call axrtest_shot};
    } forEach ((_ids - [2010]) + [2010]);
    format ["catalog time per category (window only), ms: %1", _took] call axrtest_log;
    private _controls = count allControls _window;
    isNil {axr_cat set ["goto", 2010]};   // the open one: nothing happens
    sleep 0.3;
    [count allControls _window == _controls && {count axr_cat > 0}, "row: the open category again changes nothing"] call axrtest_check;
    for "_i" from 1 to 12 do {
        axr_cat set ["goto", [2008, 2010] select (_i % 2)];
        sleep 0.1;
    };
    sleep 0.4;
    [count axr_cat > 0 && {count allControls _window <= 1.6 * _controls}, "row: quick changes leave no old controls", str [_controls, count allControls _window]] call axrtest_check;
    [(call _fnc_worn) isEqualTo _worn, "row: nothing changed on the unit"] call axrtest_check;
    isNil {[axr_cat get "display", 1, false, false, false] call axr_fnc_catKey};
    sleep 0.6;
    [count axr_cat == 0 && {ctrlText (_d displayCtrl 18) == ""} && {!isNull (call axrtest_display)}, "row: closed afterwards, the old search text stays away", ctrlText (_d displayCtrl 18)] call axrtest_check;
};
2002 call _fnc_left;
22 call _fnc_right;
if ("right" call _fnc_open) then {
    axr_cat set ["goto", 2002];
    sleep 0.6;
    [count axr_cat > 0 && {(axr_cat get "side") == "left"} && {ace_arsenal_currentLeftPanel == 2002}, "row: from the attachments to their weapon"] call axrtest_check;
    call _fnc_shut;
};

// ----- tabs, search, filter, sorting -----
2010 call _fnc_left;
if ("left" call _fnc_open) then {
    private _tabs = axr_cat get "tabs";
    private _all = count (axr_cat get "entries");
    {
        axrtest_mod = _x select 0;
        isNil {[axrtest_mod] call axr_fnc_catTab};
        private _shown = axr_cat get "shown";
        [count _shown == parseNumber (_x select 3) && {_shown findIf {(((axr_cat get "entries") select _x) select 3) != axrtest_mod} < 0}, "tab shows its mod: " + (_x select 5),
            str [count _shown, _x select 3]] call axrtest_check;
        private _i = _tabs find _x;
        [_i >= (axr_cat get "tabFirst") && {_i <= (axr_cat get "tabLast")}, "chosen tab in view: " + (_x select 5)] call axrtest_check;
    } forEach ((_tabs select [1, 3]) + (_tabs select [(count _tabs - 1) max 4, 1]));
    "73_ca_tab" call axrtest_shot;
    // many mods with long names: only whole tabs, the arrows reach both ends
    isNil {
        axrtest_tabs = axr_cat get "entries";   // the array itself: the filter knows it by reference
        private _many = [];
        for "_i" from 1 to 60 do {
            private _entry = +(axrtest_tabs select (_i min (count axrtest_tabs - 1)));
            _entry set [3, "test" + str _i];
            _entry set [4, format ["%1 Mod with quite a long name that never fits into a tab", _i]];
            _many pushBack _entry;
        };
        axr_cat set ["mod", ""];
        axr_cat set ["entries", _many];
        ["new"] call axr_fnc_catTabs;
    };
    (axr_cat get "tabPos") params ["_tx", "", "_tw"];
    private _bad = [];
    private _reached = 0;
    for "_i" from 1 to 60 do {
        {
            (ctrlPosition (_x select 0)) params ["_bx", "", "_bw"];
            if (ctrlShown (_x select 0) && {_bx + _bw > _tx + _tw - 17 * (axr_cat get "unit") * pixelW}) then {_bad pushBack [_bx, _bw]};
        } forEach (axr_cat get "tabPool");
        _reached = axr_cat get "tabLast";
        isNil {["on"] call axr_fnc_catTabs};
    };
    [_bad isEqualTo [] && {_reached == count (axr_cat get "tabs") - 1}, "many tabs: none under the arrows, the arrow reaches the last", str [_bad select [0, 2], _reached]] call axrtest_check;
    "74_ca_many_tabs" call axrtest_shot;
    for "_i" from 1 to 60 do {isNil {["back"] call axr_fnc_catTabs}};
    [(axr_cat get "tabFirst") == 0, "arrow back to All"] call axrtest_check;
    isNil {
        axr_cat set ["entries", axrtest_tabs];
        ["new"] call axr_fnc_catTabs;
        ["top"] call axr_fnc_catList;
    };
    private _fnc_search = {   // text -> number of tiles; typed text counts 0.25 s after the last letter, names of variants follow
        (axr_cat get "edit") ctrlSetText _this;
        private _t0 = diag_tickTime;
        waitUntil {(axr_cat getOrDefault ["text", _this]) isEqualTo _this && {!(axr_cat getOrDefault ["reading", false])} || {diag_tickTime - _t0 > 20}};
        sleep 0.1;
        count (axr_cat get "shown")
    };
    private _word = ((((axr_cat get "entries") select ((axr_cat get "mark") max 1)) select 1) splitString " ") select 0;
    private _t0 = diag_tickTime;
    private _hits = _word call _fnc_search;
    format ["catalog time first search: %1 s, 0.35 s of it waiting", (diag_tickTime - _t0) toFixed 2] call axrtest_log;
    [_hits > 0 && {_hits <= _all}, "search finds the worn item: " + _word, str [_hits, _all]] call axrtest_check;
    [_word] call _fnc_tilesOk;
    private _none = "zzqqxx" call _fnc_search;
    [_none == 0 && {ctrlShown (axr_cat get "none")}, "search without a hit shows the sentence", str _none] call axrtest_check;
    ["nothing"] call _fnc_tilesOk;
    "75_ca_none" call axrtest_shot;
    isNil {{[axr_cat get "display", _x, false, false, false] call axr_fnc_catKey} forEach [208, 209, 207, 200]};   // keys without tiles
    {
        private _n = _x call _fnc_search;
        [_n >= 0 && {_n < _all}, "special characters are plain text: " + _x, str _n] call axrtest_check;
    } forEach ["[.*", "\", "%1", "a+b?", "ÄÖÜ ß", "'"" <t>"];
    _none = "" call _fnc_search;
    [_none == _all && {!ctrlShown (axr_cat get "none")}, "empty search shows everything", str _none] call axrtest_check;
    isNil {
        axr_cat set ["onlyOptions", true];
        ["top"] call axr_fnc_catList;
    };
    [(axr_cat get "shown") findIf {!(((axr_cat get "entries") select _x) select 5)} < 0, "only with options", str count (axr_cat get "shown")] call axrtest_check;
    isNil {
        axr_cat set ["onlyOptions", false];
        ["top"] call axr_fnc_catList;
    };
    private _before = +(axr_cat get "shown");
    private _dir = axr_cat get "dirBox";
    [lbSize _dir == 2 && {(_dir lbText 0) == ((_d displayCtrl 161) lbText 0)}, "direction named as in ACE's field", _dir lbText 0] call axrtest_check;
    _dir lbSetCurSel (1 - lbCurSel _dir);
    sleep 0.4;
    [(axr_cat get "shown") isNotEqualTo _before && {count (axr_cat get "shown") == _all}, "other direction, same entries"] call axrtest_check;
    _dir lbSetCurSel (1 - lbCurSel _dir);
    sleep 0.4;
    [(axr_cat get "shown") isEqualTo _before, "and back"] call axrtest_check;
    private _sort = axr_cat get "sortBox";
    for "_i" from 0 to lbSize _sort - 1 do {
        _sort lbSetCurSel _i;
        sleep 0.2;
        [count (axr_cat get "shown") == _all, "sorting keeps every entry: " + (_sort lbText _i)] call axrtest_check;
    };
    _sort lbSetCurSel 0;
    sleep 0.3;

    // ----- wheel, scroll bar, keys -----
    if ((axr_cat get "max") > 0) then {
        (axr_cat get "gridPos") params ["_gx", "_gy", "_gw", "_gh"];
        axrtest_at = [_gx + _gw / 2, _gy + _gh / 2];
        isNil {[0, true] call axr_fnc_catScroll; ["wheel", -1, axrtest_at] call axr_fnc_catMouse};
        sleep 0.8;
        private _step = axr_cat get "scroll";
        [_step > 0 && {_step == (axr_cat get "target")}, "wheel glides down", str _step] call axrtest_check;
        isNil {["wheel", 1, axrtest_at] call axr_fnc_catMouse};
        sleep 0.8;
        [(axr_cat get "scroll") == 0, "wheel glides back up"] call axrtest_check;
        (axr_cat get "barPos") params ["_bx", "_by", "_bw", "_bh"];
        axrtest_bar = [_bx + _bw / 2, _by, _bh];
        isNil {
            axrtest_bar params ["_x", "_y", "_h"];
            ["down", 0, [_x, _y + 2 * pixelH]] call axr_fnc_catMouse;
            ["move", 0, [_x + 0.3, _y + _h / 2]] call axr_fnc_catMouse;
            axrtest_mid = axr_cat get "scroll";
            ["move", 0, [_x, _y + 2 * _h]] call axr_fnc_catMouse;
            ["up"] call axr_fnc_catMouse;
        };
        [axrtest_mid > 0 && {axrtest_mid < (axr_cat get "max")} && {(axr_cat get "scroll") == (axr_cat get "max")}, "scroll bar dragged to the middle and the end",
            str [axrtest_mid, axr_cat get "scroll", axr_cat get "max"]] call axrtest_check;
        ["dragged"] call _fnc_tilesOk;
    };
    private _ok = true;
    {
        axrtest_key = _x;
        isNil {[axr_cat get "display", axrtest_key, false, false, false] call axr_fnc_catKey};
        sleep 0.8;
        if !((axr_cat get "mark") call _fnc_inView) then {_ok = false};
    } forEach [207, 200, 201, 199, 208, 209, 205, 203];
    [_ok, "keys: the marked tile stays in view"] call axrtest_check;
    isNil {[axr_cat get "display", 1, false, false, false] call axr_fnc_catKey};
    sleep 0.6;
    [count axr_cat == 0 && {!isNull (call axrtest_display)}, "Esc closes the catalogue alone"] call axrtest_check;
};

// ----- options: nothing is put on before Select, the panels of the Arsenal stay as they are -----
private _withOptions = 0;
{
    _x params ["_leftTab", "_rightTab", "_side", "_name"];
    _leftTab call _fnc_left;
    if (_rightTab > 0) then {_rightTab call _fnc_right};
    if !(_side call _fnc_open) then {continue};
    private _worn = call _fnc_worn;
    private _panels = ["left", "right"] apply {(axr_ars get _x) getOrDefault ["cls", ""]};
    // an entry with options where another value can be picked
    private _found = controlNull;
    {
        axrtest_index = _x;
        isNil {[axrtest_index, true] call axr_fnc_catMark};
        private _cells = (axr_ars get "cat") get "cells";
        private _i = _cells findIf {(_x select 1) == 0 && {!cbChecked (_x select 5)} && {((_x select 6) getVariable ["axr_state", 1]) == 0}};
        if (_i >= 0) exitWith {_found = (_cells select _i) select 6};
    } forEach (((axr_cat get "shown") select {((axr_cat get "entries") select _x) select 5}) select [0, 40]);
    if (isNull _found) then {
        ("catalog, options: no item with a second value: " + _name) call axrtest_skip;
        call _fnc_shut;
        continue;
    };
    _withOptions = _withOptions + 1;
    sleep 0.8;
    private _cls = axr_cat get "cls";
    private _optGroup = (axr_ars get "cat") get "group";
    [ctrlShown _optGroup && {((ctrlPosition _optGroup) select 3) > 0}, "options on the right: " + _name] call axrtest_check;
    ("76_ca_options_" + _name) call axrtest_shot;
    // a blocked value names its reason, as in the Arsenal
    private _cells = (axr_ars get "cat") get "cells";
    private _blocked = _cells findIf {!isNull (_x select 6) && {((_x select 6) getVariable ["axr_state", 0]) == 1}};
    if (_blocked >= 0) then {
        _theCtrl = (_cells select _blocked) select 6;
        isNil {[_theCtrl] call axr_fnc_uiHint};
        ["!" in ctrlTooltip _theCtrl, "blocked value says why: " + _name, ctrlTooltip _theCtrl] call axrtest_check;
    };
    // folding stays in the window
    private _keys = +(axr_layout select 1);
    _theCtrl = (((axr_ars get "cat") get "blocks") select 0) select 3;
    private _high = (axr_ars get "cat") get "height";
    isNil {[_theCtrl] call axr_fnc_uiFold};
    [((axr_ars get "cat") get "height") < _high && {(axr_layout select 1) isEqualTo _keys}, "fold in the catalogue: " + _name] call axrtest_check;
    isNil {[_theCtrl] call axr_fnc_uiFold};
    _theCtrl = _found;
    isNil {[_theCtrl] call axr_fnc_uiClick};
    sleep 0.3;
    private _new = axr_cat get "cls";
    private _root = ((axr_cat get "entries") select (axr_cat get "mark")) select 7;
    [_new != _cls && {isClass (configFile >> _root >> _new)}, "option changes the marked class: " + _name, str [_cls, _new]] call axrtest_check;
    [(call _fnc_worn) isEqualTo _worn && {(["left", "right"] apply {(axr_ars get _x) getOrDefault ["cls", ""]}) isEqualTo _panels}, "nothing put on before Select: " + _name] call axrtest_check;
    ["variant " + _name] call _fnc_tilesOk;
    ("77_ca_variant_" + _name) call axrtest_shot;
    isNil {[1] call axr_fnc_catSelect};
    sleep 1;
    if (_side == "left") then {
        private _now = ace_arsenal_currentItems select (ace_arsenal_idxMap get _leftTab);   // for a weapon catCurrent gives the base class
        [count axr_cat == 0 && {_now == _new}, "Select puts the variant on, the window closes: " + _name, str [_new, _now]] call axrtest_check;
        [13, _new] call _fnc_listed;
        ("78_ca_taken_" + _name) call axrtest_shot;
        private _st = axr_ars get "left";
        private _panelCls = if (_leftTab == 2002) then {_new call ace_arsenal_fnc_baseWeapon} else {_new};
        [(_st getOrDefault ["cls", ""]) == _panelCls && {(_st get "cells") isNotEqualTo []}, "the Arsenal's own panel shows it: " + _name, str (_st getOrDefault ["cls", ""])] call axrtest_check;
    } else {
        [count axr_cat > 0 && {(axr_cat get "cls") == _new} && {_new in (backpackItems player + backpackMagazines player)}, "+ puts the variant in, the window stays: " + _name, str _new] call axrtest_check;
        ["after + " + _name] call _fnc_tilesOk;
        ("78_ca_taken_" + _name) call axrtest_shot;
        call _fnc_shut;
    };
} forEach [[2010, -1, "left", "uniforms"], [2008, -1, "left", "helmets"], [2002, -1, "left", "rifles"], [2014, 32, "right", "contents"]];
[_withOptions > 0, "a category with options was found", str _withOptions] call axrtest_check;

// ----- contents: a variant with a new row leaves the variants picked on other tiles alone; marking a hidden entry -----
private _tried = false;
{
    if (_tried) exitWith {};
    clearAllItemsFromBackpack player;
    2014 call _fnc_left;
    _x call _fnc_right;
    if !("right" call _fnc_open) then {continue};
    private _picked = [];   // [class of the entry, variant without an entry]
    {
        axrtest_index = _x;
        _theCtrl = controlNull;
        isNil {
            [axrtest_index, true] call axr_fnc_catMark;
            private _cells = (axr_ars get "cat") get "cells";
            private _i = _cells findIf {(_x select 1) == 0 && {!cbChecked (_x select 5)} && {((_x select 6) getVariable ["axr_state", 1]) == 0}};
            if (_i >= 0) then {
                _theCtrl = (_cells select _i) select 6;
                [_theCtrl] call axr_fnc_uiClick;
            };
        };
        if (isNull _theCtrl) then {continue};
        private _cls = axr_cat get "cls";
        if ((axr_cat get "mark") == _x && {((axr_cat get "entries") findIf {(_x select 0) == _cls}) < 0}) then {_picked pushBack [((axr_cat get "entries") select _x) select 0, _cls]};
        if (count _picked == 2) exitWith {};
    } forEach +((axr_cat get "shown") select {((axr_cat get "entries") select _x) select 5});
    if (count _picked == 2) then {
        _tried = true;
        (_picked select 0) params ["_firstCls", "_firstVariant"];
        private _variant = (_picked select 1) select 1;
        isNil {[1] call axr_fnc_catSelect};
        sleep 0.5;
        private _entries = axr_cat get "entries";
        private _at = _entries findIf {(_x select 0) == _firstCls};
        private _new = _entries findIf {(_x select 0) == _variant};
        [_new >= 0 && {(axr_cat get "mark") == _new}, "the variant put in has a tile of its own, marked", str [_variant, _new]] call axrtest_check;
        [(((axr_cat get "own") getOrDefault [_at, [""]]) select 0) == _firstVariant, "the variant picked on another tile stays", str [_picked, _at, keys (axr_cat get "own")]] call axrtest_check;
        axrtest_index = _at;
        axrtest_class = _variant;
        axrtest_new = _new;
        isNil {
            [axrtest_index, true] call axr_fnc_catMark;
            axr_cat set ["shown", (axr_cat get "shown") - [axrtest_new]];   // as search or a tab would
            [axrtest_class] call axr_fnc_catVariant;
        };
        [(axr_cat get "mark") == _at && {(axr_cat get "cls") == _variant}, "variant whose own tile is hidden: the mark stays"] call axrtest_check;
        isNil {["keep"] call axr_fnc_catList};
        [(axr_cat get "mark") == _new && {!(_at in (axr_cat get "own"))}, "its tile is shown again: the mark goes there"] call axrtest_check;
    };
    call _fnc_shut;
} forEach [22, 32, 34, 38];
if (!_tried) then {"catalog, variants picked on two tiles of the contents: no category with two models" call axrtest_skip};

// ----- arrow keys after closing: the list of that side has the keyboard -----
{
    _x params ["_leftTab", "_rightTab", "_side", "_idc"];
    _leftTab call _fnc_left;
    if (_rightTab > 0) then {_rightTab call _fnc_right};
    if !(_side call _fnc_open) then {continue};
    call _fnc_shut;
    private _key = axr_ars getOrDefault ["keyList", controlNull];
    [ctrlIDC _key == _idc && {ctrlIDC focusedCtrl _d == _idc}, format ["closed: list %1 has the keyboard", _idc], str [_key, focusedCtrl _d]] call axrtest_check;
} forEach [[2010, -1, "left", 13], [2002, 22, "right", 14], [2014, 38, "right", 15]];

// ----- double click takes, the engine's double report counts once -----
2012 call _fnc_left;
if ("left" call _fnc_open) then {
    private _shown = axr_cat get "shown";
    private _index = _shown select (_shown findIf {_x != (axr_cat get "mark") && {(((axr_cat get "entries") select _x) select 0) != ""}});
    axrtest_index = _index;
    isNil {[axrtest_index, true] call axr_fnc_catMark; [axr_cat get "target", true] call axr_fnc_catScroll};
    sleep 0.6;
    _theCtrl = ([_index] call _fnc_tile) select 5;
    private _cls = ((axr_cat get "entries") select _index) select 0;
    isNil {[_theCtrl] call axr_fnc_catClick};
    [count axr_cat > 0 && {vest player != _cls}, "one click only marks"] call axrtest_check;
    axrtest_took = true;
    isNil {[_theCtrl, true] call axr_fnc_catClick; axrtest_took = count axr_cat == 0; [_theCtrl] call axr_fnc_catClick};
    [!axrtest_took, "double click: not before the button is up"] call axrtest_check;
    sleep 1;
    [count axr_cat == 0 && {isNull (findDisplay 9990102)} && {vest player == _cls}, "double click takes, the window closes", str [_cls, vest player]] call axrtest_check;
    [13, _cls] call _fnc_listed;
};

// ----- contents: + and -, amounts on the tiles, greyed when nothing fits -----
2014 call _fnc_left;
38 call _fnc_right;
if ("right" call _fnc_open) then {
    private _index = (axr_cat get "entries") findIf {(_x select 0) == "FirstAidKit"};
    if (_index < 0) then {_index = ((axr_cat get "entries") findIf {!(_x select 8) && {(_x select 9) == 0}}) max 0};   // ACE medical replaces it
    axrtest_index = _index;
    isNil {[axrtest_index, true] call axr_fnc_catMark};
    private _cls = axr_cat get "cls";
    private _fnc_have = {{_x == _cls} count (backpackItems player)};
    private _was = call _fnc_have;
    isNil {
        private _t0 = diag_tickTime;
        [1] call axr_fnc_catSelect;
        axrtest_ms = (diag_tickTime - _t0) * 1000;
    };
    format ["catalog time +: %1 ms", axrtest_ms toFixed 1] call axrtest_log;
    private _have = call _fnc_have;
    [_have == _was + 1 && {count axr_cat > 0} && {ctrlText ((axr_cat get "buttons") select 1) == str _have}, "+ adds one, the window stays", str [_cls, _was, _have]] call axrtest_check;
    sleep 0.8;
    private _tile = [_index] call _fnc_tile;
    [(_tile param [11, false]) && {ctrlText (_tile select 4) == str _have}, "amount on the tile"] call axrtest_check;
    isNil {[-1] call axr_fnc_catSelect};
    _have = call _fnc_have;
    [_have == _was, "- takes one out", str _have] call axrtest_check;
    isNil {axr_cat set ["shift", true]; [1] call axr_fnc_catSelect; axr_cat set ["shift", false]};
    _have = call _fnc_have;
    [_have == _was + 5, "+ with Shift adds five", str _have] call axrtest_check;
    for "_i" from 1 to 600 do {
        if (!ctrlEnabled ((axr_cat get "buttons") select 2)) exitWith {};
        isNil {[1] call axr_fnc_catSelect};
    };
    sleep 0.5;
    [!ctrlEnabled ((axr_cat get "buttons") select 2) && {((axr_cat get "entries") select _index) select 8}, "full: + greyed, tile greyed", str (call _fnc_have)] call axrtest_check;
    "79_ca_full" call axrtest_shot;
    call _fnc_shut;
};

// ----- text in ACE's search bar: ignored in the window, back afterwards, whatever closed it -----
2010 call _fnc_left;
private _bar = _d displayCtrl 18;
private _l = _d displayCtrl 13;
private _rows = lbSize _l;
private _fnc_bar = {
    axrtest_text = _this;
    isNil {_bar ctrlSetText axrtest_text; [_d, _bar, false] call ace_arsenal_fnc_handleSearchbar};
    sleep 0.6;
};
"combat" call _fnc_bar;
private _few = lbSize _l;
if ("left" call _fnc_open) then {
    [count (axr_cat get "entries") >= _rows && {_few < _rows}, "ACE's search does not thin the catalogue", str [_rows, _few, count (axr_cat get "entries")]] call axrtest_check;
    call _fnc_shut;
    [ctrlText _bar == "combat" && {abs (lbSize _l - _few) <= 1}, "text back in ACE's search bar", str [ctrlText _bar, lbSize _l, _few]] call axrtest_check;
};

// a taken item the text does not find: the text goes
if ("left" call _fnc_open) then {
    axrtest_index = (axr_cat get "entries") findIf {(_x select 0) != "" && {!("combat" in toLower ((_x select 0) + (_x select 1)))} && {!(_x select 5)}};
    private _cls = ((axr_cat get "entries") select axrtest_index) select 0;
    private _worn0 = call _fnc_worn;
    isNil {[axrtest_index, true] call axr_fnc_catMark; [1] call axr_fnc_catSelect};
    sleep 0.8;
    private _now0 = call _fnc_worn;
    [(_now0 select [0, 3]) isEqualTo (_worn0 select [0, 3]) && {(_now0 select [4, 6]) isEqualTo (_worn0 select [4, 6])}, "nothing else changed on the unit"] call axrtest_check;
    [count axr_cat == 0 && {uniform player == _cls} && {ctrlText _bar == ""} && {lbSize _l >= _rows - 1}, "taken item not found by ACE's search text: the text goes", str [_cls, uniform player, ctrlText _bar, lbSize _l, _rows]] call axrtest_check;
    [13, _cls] call _fnc_listed;
    // a rifle the text finds: the text stays
    2002 call _fnc_left;
    "mx" call _fnc_bar;
    "left" call _fnc_open;
    axrtest_index = (axr_cat get "entries") findIf {"mx" in toLower (_x select 1) && {(_x select 0) != (axr_cat get "wornCls")}};
    private _rifle = ((axr_cat get "entries") select axrtest_index) select 0;
    isNil {[axrtest_index, true] call axr_fnc_catMark; [1] call axr_fnc_catSelect};
    sleep 0.8;
    [count axr_cat == 0 && {ctrlText _bar == "mx"} && {(primaryWeapon player call ace_arsenal_fnc_baseWeapon) == (_rifle call ace_arsenal_fnc_baseWeapon)}, "rifle found by the search text: the text stays", str [_rifle, primaryWeapon player, ctrlText _bar]] call axrtest_check;
    [13, _rifle] call _fnc_listed;
    2010 call _fnc_left;
    "combat" call _fnc_bar;
};

// ----- something else takes over while it is open -----
if ("left" call _fnc_open) then {
    private _lo = _d createDisplay "ace_arsenal_loadoutsDisplay";
    sleep 1.5;
    [count axr_cat == 0 && {!("cat" in axr_ars)} && {!isNull _lo} && {!ctrlShown _button}, "loadout screen: catalogue gone, buttons hidden"] call axrtest_check;
    "80_ca_loadouts" call axrtest_shot;
    _lo closeDisplay 2;
    sleep 1.5;
    [ctrlShown _button && {ctrlText _bar == "combat"}, "button and search text back after the loadout screen", ctrlText _bar] call axrtest_check;
};
"" call _fnc_bar;
if ("left" call _fnc_open) then {
    2012 call _fnc_left;
    [count axr_cat == 0 && {!("cat" in axr_ars)} && {isNull (findDisplay 9990102)}, "another category closes it"] call axrtest_check;
};
2010 call _fnc_left;
"combat" call _fnc_bar;
private _again = "left" call _fnc_open;
[_again, "opens again"] call axrtest_check;
private _worn = call _fnc_worn;
// the engine keeps a display that has an open child (measured 2026-12-25): it goes when the catalogue is closed
_d closeDisplay 2;
sleep 1;
[!isNull (axr_cat getOrDefault ["display", displayNull]) || {count axr_cat == 0}, "no catalogue left without its window"] call axrtest_check;
isNil {[] call axr_fnc_catClose};
sleep 0.5;
call axrtest_close;
[count axr_cat == 0 && {isNull (findDisplay 9990102)} && {(call _fnc_worn) isEqualTo _worn}, "Arsenal closed under the open catalogue: nothing left, nothing changed"] call axrtest_check;
_again = call axrtest_open && {"left" call _fnc_open};
[_again, "Arsenal and catalogue open again"] call axrtest_check;
call axrtest_close;
