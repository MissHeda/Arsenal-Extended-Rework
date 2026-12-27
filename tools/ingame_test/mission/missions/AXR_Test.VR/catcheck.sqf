// Phase catcheck: Mia's points about the catalogue of 2026-12-26: the checklist's mods taken over, clicked tabs keep their
// words, right categories in the window with the free space, taking without closing.
player forceAddUniform "U_B_CombatUniform_mcam";
player addVest "V_PlateCarrier1_rgr";
player addBackpack "B_Kitbag_mcamo";
call axrtest_open;
private _d = call axrtest_display;
private _fnc_left = {_this call axrtest_tab; sleep 1};
private _fnc_open = {
    axrtest_side = _this;
    isNil {[axrtest_side] call axr_fnc_catOpen};
    sleep 0.5;
    count axr_cat > 0
};
private _fnc_shut = {isNil {[] call axr_fnc_catClose}; sleep 0.8};
private _fnc_goto = {axr_cat set ["goto", _this]; sleep 0.7};
private _fnc_rows = {private _l = _d displayCtrl 13; private _r = []; for "_i" from 0 to (lbSize _l) - 1 do {_r pushBack (_l lbData _i)}; _r sort true; _r};
private _fnc_list = {private _r = (axr_cat get "shown") apply {((axr_cat get "entries") select _x) select 0}; _r sort true; _r};
private _fnc_order = {(axr_cat get "shown") apply {((axr_cat get "entries") select _x) select 0}};
private _fnc_rowsOf = {   // the Arsenal's rows in their order, only those the catalogue shows; "Empty" first
    params ["_idc"];
    private _l = _d displayCtrl _idc;
    private _table = _idc == 15;
    private _r = [];
    for "_i" from 0 to (if (_table) then {(lnbSize _l) select 0} else {lbSize _l}) - 1 do {_r pushBack (if (_table) then {_l lnbData [_i, 0]} else {[_l lbData _i, ""] select ((_l lbValue _i) == -1)})};
    private _in = call _fnc_order;
    _r select {_x in _in}
};
private _fnc_sort = {   // [offered, selected]
    private _b = axr_cat get "sortBox";
    private _ids = [];
    for "_i" from 0 to (lbSize _b) - 1 do {_ids pushBack (_b lbData _i)};
    [_ids findIf {(_x find "axr_sortChecklist") == 0} >= 0, ((_b lbData lbCurSel _b) find "axr_sortChecklist") == 0 && {((axr_cat get "sort") find "axr_sortChecklist") == 0}, _ids]
};
private _fnc_lit = {((axr_cat get "tabPool") select {ctrlShown (_x select 0) && {ctrlShown (_x select 4)}}) apply {(_x select 0) getVariable "axr_mod"}};

// ----- a clicked button lies over everything beside it: the words have to stay -----
2010 call _fnc_left;
"left" call _fnc_open;
private _pool = axr_cat get "tabPool";
ctrlSetFocus ((_pool select 1) select 0);
sleep 0.3;
"85_cc_focus_tab" call axrtest_shot;
ctrlSetFocus (axr_cat get "only");
isNil {axr_cat set ["onlyOptions", true]; (axr_cat get "onlyLine") ctrlShow true; ["top"] call axr_fnc_catList};
sleep 0.3;
"86_cc_focus_only" call axrtest_shot;
[ctrlClassName ((_pool select 1) select 0) == "axr_ui_catHit" && {ctrlClassName (axr_cat get "only") == "axr_ui_catHit"} && {(axr_cat get "nav") findIf {ctrlClassName (_x select 1) != "axr_ui_catHit"} < 0},
    "tabs, filter and categories are pressed through see-through buttons"] call axrtest_check;
[(_pool select {ctrlShown (_x select 5)}) isNotEqualTo [], "logos on the tabs", str (_pool apply {ctrlText (_x select 5)})] call axrtest_check;
[ctrlText (axr_cat get "author") != "" && {ctrlText (axr_cat get "modText") != ""}, "author and mod named", str [ctrlText (axr_cat get "author"), ctrlText (axr_cat get "modText")]] call axrtest_check;
private _keys = ((axr_cat get "tabs") apply {_x select 0}) - [""];
// Ctrl: several mods
isNil {axr_cat set ["onlyOptions", false]; ["top"] call axr_fnc_catList};
axrtest_key0 = _keys select 0;
private _whole = count (axr_cat get "entries");
isNil {[axrtest_key0, true] call axr_fnc_catTab};
[!(axrtest_key0 in (call _fnc_lit)) && {count (axr_cat get "shown") < _whole}, "Ctrl takes a mod out", str (call _fnc_lit)] call axrtest_check;
isNil {[axrtest_key0, true] call axr_fnc_catTab};
[(call _fnc_lit) isEqualTo [""] && {count (axr_cat get "shown") == _whole}, "Ctrl again: all", str (call _fnc_lit)] call axrtest_check;
[!((call _fnc_sort) select 0), "Arsenal not sorted by checklist: not in the sort field", str (call _fnc_sort)] call axrtest_check;
call _fnc_shut;

// ----- the mods of the checklist, one unticked -----
private _full = call _fnc_rows;
axr_cl_unchecked set [0, createHashMapFromArray [["#vanilla", true]]];
{private _c = _d displayCtrl _x; for "_i" from 0 to (lbSize _c) - 1 do {if ((_c lbText _i) == axr_cl_sortName) then {_c lbSetCurSel _i}}} forEach [16];
sleep 1.5;
private _thin = call _fnc_rows;
[count _thin < count _full && {[0] call axr_cl_fnc_isActive}, "the Arsenal's list is filtered", str [count _full, count _thin]] call axrtest_check;
private _worn = getUnitLoadout player;
"left" call _fnc_open;
[(call _fnc_list) isEqualTo _thin, "the catalogue opens with exactly the Arsenal's rows", str [count _thin, count (call _fnc_list), (call _fnc_list) - _thin, _thin - (call _fnc_list)]] call axrtest_check;
[!("" in (call _fnc_lit)) && {!("#vanilla" in (call _fnc_lit))} && {(call _fnc_lit) isNotEqualTo []}, "the ticked mods are lit, All is not", str (call _fnc_lit)] call axrtest_check;
"87_cc_checklist" call axrtest_shot;
[(call _fnc_sort) select 0 && {(call _fnc_sort) select 1}, "the sort field shows Sort by checklist, selected", str (call _fnc_sort)] call axrtest_check;
[(call _fnc_order) isEqualTo ([13] call _fnc_rowsOf), "same order as the Arsenal"] call axrtest_check;
private _litBefore = call _fnc_lit;
private _orderBefore = call _fnc_order;
private _field = axr_cat getOrDefault ["checkField", []];
[count _field == 3 && {ctrlShown (_field select 2)} && {!ctrlShown (axr_cat get "dirBox")} && {ctrlText (_field select 2) != ""}, "field Mods (x/y) in the place of the direction", str (_field apply {ctrlText _x})] call axrtest_check;
isNil {["toggle"] call axr_fnc_catChecks};
sleep 0.3;
axrtest_list = (axr_cat get "display") getVariable ["axr_cl_list", controlNull];
"87b_cc_checklist_open" call axrtest_shot;
[ctrlShown axrtest_list && {lbSize axrtest_list == count axr_cl_mods + 7}, "the checklist opens in the catalogue", str lbSize axrtest_list] call axrtest_check;
private _fnc_tick = {isNil {axr_cl_dragLock = -1; for "_i" from 0 to (lbSize axrtest_list) - 1 do {if ((axrtest_list lbData _i) == "#vanilla") exitWith {axrtest_list lbSetCurSel _i}}}; sleep 0.3};
call _fnc_tick;
[count (call _fnc_list) > count _thin && {!("#vanilla" in (axr_cl_unchecked select 0))}, "a tick there shows the mod at once", str count (call _fnc_list)] call axrtest_check;
call _fnc_tick;
[(call _fnc_list) isEqualTo _thin && {axr_cl_listSide == 0}, "and takes it away again, the list stays open"] call axrtest_check;
isNil {["close"] call axr_fnc_catChecks};
// search overrides the filter
isNil {(axr_cat get "edit") ctrlSetText "combat"};
sleep 1;
[(call _fnc_list) findIf {!(_x in _thin)} >= 0 && {(call _fnc_lit) isEqualTo [""]}, "a search shows matches of unticked mods", str [count (call _fnc_list), call _fnc_lit]] call axrtest_check;
isNil {(axr_cat get "edit") ctrlSetText ""};
sleep 1;
[(call _fnc_list) isEqualTo _thin && {(call _fnc_lit) isEqualTo _litBefore}, "search empty: the ticked mods again", str (call _fnc_lit)] call axrtest_check;
isNil {(axr_cat get "sortBox") lbSetCurSel 0};
sleep 0.3;
[(call _fnc_lit) isEqualTo _litBefore && {(call _fnc_list) isEqualTo _thin} && {!((call _fnc_sort) select 1)}, "another sorting: the mods stay", str [_litBefore, call _fnc_lit, call _fnc_sort]] call axrtest_check;
[(call _fnc_order) isNotEqualTo _orderBefore, "and the order is another one"] call axrtest_check;
isNil {private _b = axr_cat get "sortBox"; for "_i" from 0 to (lbSize _b) - 1 do {if (((_b lbData _i) find "axr_sortChecklist") == 0) then {_b lbSetCurSel _i}}};
sleep 0.3;
[(call _fnc_order) isEqualTo _orderBefore, "back to the checklist: its order"] call axrtest_check;
2008 call _fnc_goto;
[!("" in (call _fnc_lit)) && {!("#vanilla" in (call _fnc_lit))}, "another category: still the checklist", str (call _fnc_lit)] call axrtest_check;
[(call _fnc_sort) select 1, "another category: the sort field too", str (call _fnc_sort)] call axrtest_check;
2010 call _fnc_goto;
isNil {[""] call axr_fnc_catTab};
[(call _fnc_list) isEqualTo _full, "All shows everything", str [count _full, count (call _fnc_list)]] call axrtest_check;
2008 call _fnc_goto;
[(call _fnc_lit) isEqualTo [""], "another category: All stays", str (call _fnc_lit)] call axrtest_check;
2010 call _fnc_goto;
[(getUnitLoadout player) isEqualTo _worn, "nothing changed on the unit"] call axrtest_check;
// an item of the unticked mod can be taken, twice in a row, the window stays
private _vanilla = (axr_cat get "shown") select {((axr_cat get "entries") select _x) select 3 == "#vanilla" && {!((((axr_cat get "entries") select _x) select 0) in _thin)}};
{
    axrtest_index = _x;
    private _cls = ((axr_cat get "entries") select _x) select 0;
    isNil {[axrtest_index, true] call axr_fnc_catMark; [1] call axr_fnc_catSelect};
    sleep 0.3;
    [uniform player == _cls && {count axr_cat > 0} && {(axr_cat get "wornCls") == _cls} && {!ctrlEnabled ((axr_cat get "buttons") select 0)}, "item of an unticked mod put on, the window stays", str [_cls, uniform player]] call axrtest_check;
} forEach (_vanilla select [0, 2]);
"88_cc_taken" call axrtest_shot;
private _now = uniform player;
call _fnc_shut;
private _after = call _fnc_rows;
[count _after <= count _thin + 1 && {_now in _after} && {uniform player == _now} && {!axr_cl_paused}, "closed: the Arsenal's list is filtered again, the worn item stays", str [count _thin, count _after, uniform player]] call axrtest_check;
axr_cl_unchecked set [0, createHashMap];
{private _c = _d displayCtrl _x; _c lbSetCurSel 0} forEach [16];
sleep 1;
[(count (call _fnc_rows)) >= count _full - 1, "everything ticked: full list"] call axrtest_check;

// the right side: contents
axr_cl_unchecked set [1, createHashMapFromArray [["#vanilla", true]]];
2014 call _fnc_left;
isNil {[_d, _d displayCtrl 32, false] call ace_arsenal_fnc_fillRightPanel};
{private _c = _d displayCtrl 17; for "_i" from 0 to (lbSize _c) - 1 do {if ((_c lbText _i) == axr_cl_sortName) then {_c lbSetCurSel _i}}} forEach [0];
sleep 1.5;
private _thinRight = (lnbSize (_d displayCtrl 15)) select 0;
"right" call _fnc_open;
[count (axr_cat get "shown") == _thinRight && {_thinRight < count (axr_cat get "entries")}, "contents open with the Arsenal's rows", str [_thinRight, count (axr_cat get "shown"), count (axr_cat get "entries")]] call axrtest_check;
[(call _fnc_sort) select 1 && {!("#vanilla" in (call _fnc_lit))}, "contents: Sort by checklist selected, its mods lit", str [call _fnc_sort, call _fnc_lit]] call axrtest_check;
[(call _fnc_order) isEqualTo ([15] call _fnc_rowsOf), "contents: same order as the Arsenal"] call axrtest_check;
isNil {["left"] call axr_fnc_catSwitch};
sleep 0.7;
[!((call _fnc_sort) select 0), "only the right side is sorted by checklist: not in the field of the left", str (call _fnc_sort)] call axrtest_check;
isNil {["right"] call axr_fnc_catSwitch};
sleep 0.7;
[(call _fnc_sort) select 1, "and back on the right"] call axrtest_check;
isNil {[""] call axr_fnc_catTab};

// ----- every right category in the same window, nothing changes -----
_worn = getUnitLoadout player;
private _window = axr_cat get "display";
private _bad = [];
{
    private _idc = _x;
    _idc call _fnc_goto;
    private _on = (axr_cat get "nav") select {ctrlShown (_x select 4)};
    if !(ace_arsenal_currentRightPanel == _idc && {(axr_cat get "side") == "right"} && {(axr_cat get "display") isEqualTo _window} && {count _on == 1} && {((_on select 0) select 0) == _idc}) then {_bad pushBack _idc};
    format ["catcheck right %1: %2 entries", _idc, count (axr_cat get "entries")] call axrtest_log;
    if (_idc in [30, 34]) then {(format ["89_cc_right_%1", _idc]) call axrtest_shot};
} forEach (((axr_cat get "nav") select {ctrlEnabled (_x select 1)}) apply {_x select 0});
[_bad isEqualTo [], "every category of the contents in the same window", str _bad] call axrtest_check;
[(getUnitLoadout player) isEqualTo _worn, "contents: nothing changed on the unit"] call axrtest_check;
private _ends = {
    private _row = axr_cat get "nav";
    private _a = ctrlPosition ((_row select 0) select 5);
    private _b = ctrlPosition ((_row select (count _row - 1)) select 5);
    (axr_cat get "tabPos") params ["_x0", "", "_w"];
    abs ((_a select 0) - _x0) < 1.5 * pixelW && {abs ((_b select 0) + (_b select 2) - _x0 - _w) < 2.5 * pixelW}
};
[call _ends, "the row of the contents is as wide as the window"] call axrtest_check;
34 call _fnc_goto;
2012 call _fnc_goto;
[(axr_cat get "side") == "right" && {ace_arsenal_currentLeftPanel == 2012} && {ace_arsenal_currentRightPanel == 34}, "from the backpack to the vest: the same category", str [axr_cat get "side", ace_arsenal_currentRightPanel]] call axrtest_check;
2014 call _fnc_goto;
// free space
private _fnc_space = {
    private _load = axr_cat get "load";
    [ctrlText (_load select 0), ctrlText (_load select 1), (ctrlPosition (_load select 3)) select 2, (ctrlPosition (_load select 2)) select 2]
};
private _before = call _fnc_space;
axrtest_index = (axr_cat get "entries") findIf {!(_x select 8)};
isNil {[axrtest_index, true] call axr_fnc_catMark; axr_cat set ["shift", true]; [1] call axr_fnc_catSelect; axr_cat set ["shift", false]};
sleep 0.3;
private _then = call _fnc_space;
[(_then select 1) != (_before select 1) && {(_then select 2) > (_before select 2)} && {abs ((_then select 2) / (_then select 3) - loadBackpack player) < 0.01}, "free space after +", str [_before, _then, loadBackpack player]] call axrtest_check;
"90_cc_space" call axrtest_shot;
isNil {axr_cat set ["shift", true]; [-1] call axr_fnc_catSelect; axr_cat set ["shift", false]};
[(call _fnc_space) isEqualTo _before, "and after -", str (call _fnc_space)] call axrtest_check;
isNil {["left"] call axr_fnc_catSwitch};
sleep 0.7;
[call _ends, "the row of the left side too"] call axrtest_check;
2008 call _fnc_goto;
[(axr_cat get "side") == "left" && {!ctrlEnabled (((axr_cat get "switch") select 1) select 0)}, "helmets: nothing to switch to"] call axrtest_check;
call _fnc_shut;
[(lnbSize (_d displayCtrl 15)) select 0 >= 0 && {!axr_cl_paused}, "filter runs again"] call axrtest_check;
2014 call _fnc_left;
[axr_cl_thin select 1, "contents filtered again", str ((lnbSize (_d displayCtrl 15)) select 0)] call axrtest_check;
axr_cl_unchecked set [1, createHashMap];

// ----- weapon: its attachments and magazines -----
2002 call _fnc_left;
"left" call _fnc_open;
private _rifle = (axr_cat get "entries") findIf {(_x select 0) != "" && {_x select 5}};
axrtest_index = _rifle max 1;
isNil {[axrtest_index, true] call axr_fnc_catMark; [1] call axr_fnc_catSelect};
sleep 0.5;
"91_cc_rifle" call axrtest_shot;
[primaryWeapon player != "" && {ctrlEnabled (((axr_cat get "switch") select 1) select 0)}, "a weapon put on: the switch to its attachments is open", primaryWeapon player] call axrtest_check;
isNil {["right"] call axr_fnc_catSwitch};
sleep 0.7;
[(axr_cat get "side") == "right" && {(axr_cat get "nav") findIf {(_x select 0) > 2000 && {(_x select 0) < 2100}} < 0}, "switch: attachments, only their tabs in the row", str ((axr_cat get "nav") apply {_x select 0})] call axrtest_check;
_worn = getUnitLoadout player;
{
    _x call _fnc_goto;
    [(axr_cat get "side") == "right" && {ace_arsenal_currentRightPanel == _x}, format ["weapon: right category %1 (%2 entries)", _x, count (axr_cat get "entries")]] call axrtest_check;
} forEach [22, 26, 3002];
[(getUnitLoadout player) isEqualTo _worn, "weapon: looking changes nothing"] call axrtest_check;
22 call _fnc_goto;
axrtest_index = (axr_cat get "entries") findIf {(_x select 0) != "" && {(_x select 0) != (axr_cat get "wornCls")}};
if (axrtest_index >= 0) then {
    isNil {[axrtest_index, true] call axr_fnc_catMark; [1] call axr_fnc_catSelect};
    sleep 0.4;
    [count axr_cat > 0 && {(axr_cat get "wornCls") == (axr_cat get "cls")} && {((primaryWeaponItems player) select 2) != ""}, "optic put on, the window stays", str primaryWeaponItems player] call axrtest_check;
};
"92_cc_optics" call axrtest_shot;
isNil {["left"] call axr_fnc_catSwitch};
sleep 0.7;
[(axr_cat get "side") == "left" && {count (axr_cat get "nav") == 18}, "switch: back to the weapons"] call axrtest_check;
[ctrlShown (axr_cat get "back") && {ctrlEnabled (axr_cat get "back")}, "Back is there"] call axrtest_check;   // scripts cannot press it: ctrlActivate raises no ButtonClick here
call _fnc_shut;
[count axr_cat == 0 && {!isNull (call axrtest_display)}, "closed, the Arsenal stays"] call axrtest_check;
call axrtest_close;
