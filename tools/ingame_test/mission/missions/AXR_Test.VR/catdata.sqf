// Phase catdata: the data half of the catalogue (axr_fnc_cat*): entries of every kind of tab, mods, sorts, search,
// what a refill may not change, taking items. No window. Timings are logged as "catdata time".
// Everything runs unscheduled (isNil {}), as from the window.
private _rifle = primaryWeapon player;
player forceAddUniform "U_B_CombatUniform_mcam";
player addVest "V_PlateCarrier1_rgr";
player addBackpack "B_Kitbag_mcamo";
call axrtest_open;
private _d = call axrtest_display;
private _l = _d displayCtrl 13;
private _a = _d displayCtrl 14;
private _t = _d displayCtrl 15;
private _fnc_left = {_this call axrtest_tab; sleep 1};
private _fnc_right = {isNil {[_d, _d displayCtrl _this, false] call ace_arsenal_fnc_fillRightPanel}; sleep 0.6};
axrtest_catRes = nil;
// [name, code] -> result of the code, time in the RPT
private _fnc_time = {
    params ["_name", "_code"];
    axrtest_catRes = nil;
    axrtest_catMs = 0;
    isNil {
        private _t0 = diag_tickTime;
        axrtest_catRes = call _code;
        axrtest_catMs = (diag_tickTime - _t0) * 1000;
    };
    format ["catdata time %1: %2 ms", _name, axrtest_catMs toFixed 1] call axrtest_log;
    axrtest_catRes
};
private _fnc_listed = {   // classes of a list, top to bottom
    params ["_list"];
    if (ctrlIDC _list == 15) exitWith {
        private _r = [];
        for "_i" from 0 to ((lnbSize _list) select 0) - 1 do {_r pushBack (_list lnbData [_i, 0])};
        _r
    };
    private _r = [];
    for "_i" from 0 to (lbSize _list) - 1 do {_r pushBack (_list lbData _i)};
    _r
};
private _fnc_worn = {[getUnitLoadout player, face player, speaker player, player getVariable ["BIS_fnc_setUnitInsignia_class", ""]]};
private _fnc_search = {   // [bar, text] as typed into ACE's bar
    params ["_bar", "_text"];
    isNil {
        (_d displayCtrl _bar) ctrlSetText _text;
        [_d, _d displayCtrl _bar, false] call ace_arsenal_fnc_handleSearchbar;
    };
    sleep 0.6;
};

// ----- every left tab: entries as ACE's rows, every field, nothing changes on the unit -----
{
    _x params ["_tab", "_name", "_root"];
    _tab call _fnc_left;
    private _was = call _fnc_worn;
    private _e = [format ["read %1 first", _name], {["left"] call axr_fnc_catRead}] call _fnc_time;
    _e = [format ["read %1 again (%2 entries)", _name, count _e], {["left"] call axr_fnc_catRead}] call _fnc_time;
    [_e isNotEqualTo [] && {(_e apply {_x select 0}) isEqualTo ([_l] call _fnc_listed)}, "entries in the order of the rows: " + _name, str [count _e, lbSize _l]] call axrtest_check;
    private _shape = _e select {!(_x isEqualTypeArray ["", "", "", "", "", true, "", "", true, 0])};
    [_shape isEqualTo [], "types of the fields: " + _name, str (_shape select [0, 2])] call axrtest_check;
    private _items = _e select {(_x select 0) != ""};
    private _bad = _items select {(_x select 1) == "" || {(_x select 7) != _root} || {(_x select 6) == ""}};
    [_bad isEqualTo [], "name, sort key, config root: " + _name, str (_bad select [0, 3])] call axrtest_check;
    private _hasEmpty = !(_tab in [2033, 2035]);
    [({(_x select 0) == ""} count _e) == ([0, 1] select _hasEmpty) && {!_hasEmpty || {((_e select 0) select 0) == ""}}, "Empty first, none for faces and voices: " + _name, str (_e select [0, 1])] call axrtest_check;
    [(call _fnc_worn) isEqualTo _was, "reading changes nothing on the unit: " + _name] call axrtest_check;
    format ["catdata %1: %2 without picture, sample %3", _name, {(_x select 2) == ""} count _items, _items param [0, []]] call axrtest_log;

    private _mods = [format ["mods %1", _name], {[_e] call axr_fnc_catMods}] call _fnc_time;
    private _sum = 0;
    {_sum = _sum + (_x select 3)} forEach _mods;
    private _van = _mods findIf {(_x select 0) == "#vanilla"};
    [_sum == {(_x select 3) != ""} count _e && {_van <= 0} && {_mods findIf {(_x select 0) == "" || {(_x select 1) == ""} || {(_x select 3) < 1}} < 0}, "mods: counts, Vanilla first: " + _name, str _mods] call axrtest_check;
    if (_mods isNotEqualTo []) then {
        (_mods select (count _mods - 1)) params ["_key", "", "", "_n"];
        private _hits = [format ["filter %1 by mod", _name], {[_e, _key, "", false, "", false] call axr_fnc_catFilter}] call _fnc_time;
        [count _hits == _n && {_hits findIf {((_e select _x) select 3) != _key} < 0}, "filter by mod: " + _name, str [_key, _n, count _hits]] call axrtest_check;
    };

    // ACE's sorts in both directions
    private _sorts = [];
    isNil {_sorts = ["left"] call axr_fnc_catSorts};
    private _combo = _d displayCtrl 16;
    private _inField = [];
    for "_i" from 0 to (lbSize _combo) - 1 do {if ((_combo lbData _i) find "axr_sortChecklist" != 0) then {_inField pushBack [_combo lbData _i, _combo lbText _i]}};
    [_sorts isEqualTo _inField, "sorts as in ACE's field: " + _name, str [_sorts, _inField]] call axrtest_check;
    if (_sorts isNotEqualTo []) then {
        private _id = (_sorts select 0) select 0;
        private _down = [format ["filter %1 sorted, first", _name], {[_e, "", "", false, _id, false] call axr_fnc_catFilter}] call _fnc_time;
        [format ["filter %1 sorted, again", _name], {[_e, "", "", false, _id, false] call axr_fnc_catFilter}] call _fnc_time;
        [(_down apply {(_e select _x) select 0}) isEqualTo ([_l] call _fnc_listed), "sorted by name = ACE's list: " + _name] call axrtest_check;
        private _up = [_e, "", "", false, _id, true] call axr_fnc_catFilter;
        private _turned = +_up;
        reverse _turned;
        private _want = +_down;
        if (_hasEmpty) then {
            _want = (_want - [_want select 0]) + [_want select 0];
        };
        [_turned isEqualTo _want, "ascending turns the order, Empty stays on top: " + _name] call axrtest_check;
        {
            _x params ["_sid"];
            private _r = [format ["filter %1 sort %2", _name, _sid], {[_e, "", "", false, _sid, false] call axr_fnc_catFilter}] call _fnc_time;
            private _u = +_r;
            _u sort true;
            [count _r == count _e && {(_u param [0, -1]) == 0} && {(_u select (count _u - 1)) == count _e - 1} && {count (_u arrayIntersect _u) == count _e}, format ["sort %1 keeps every entry: %2", _sid, _name]] call axrtest_check;
        } forEach _sorts;
    };

    private _cur = "";
    isNil {_cur = ["left"] call axr_fnc_catCurrent};
    private _sel = _l lbData (lbCurSel _l);
    [_cur == _sel, "current class is the selected row: " + _name, str [_cur, _sel]] call axrtest_check;
} forEach [
    [2002, "rifles", "CfgWeapons"], [2008, "headgear", "CfgWeapons"], [2010, "uniforms", "CfgWeapons"], [2014, "backpacks", "CfgVehicles"],
    [2016, "goggles", "CfgGlasses"], [2022, "maps", "CfgWeapons"], [2033, "faces", "CfgFaces"], [2035, "voices", "CfgVoice"], [2037, "insignia", "CfgUnitInsignia"]
];

// ----- faces, voices, insignia: another one and back -----
{
    _x params ["_tab", "_name", "_var"];
    _tab call _fnc_left;
    private _e = [];
    private _old = missionNamespace getVariable [_var, ""];
    private _ok = false;
    private _new = "";
    isNil {
        _e = ["left"] call axr_fnc_catRead;
        private _i = _e findIf {(_x select 0) != "" && {(_x select 0) != _old}};
        if (_i >= 0) then {
            _new = (_e select _i) select 0;
            _ok = ["left", _new] call axr_fnc_catTake;
        };
    };
    if (_new == "") then {format ["catdata, taking another one: %1: there is only one", _name] call axrtest_skip} else {
        [_ok && {(missionNamespace getVariable [_var, ""]) == _new}, "taken: " + _name, str [_old, _new]] call axrtest_check;
        isNil {_ok = ["left", _old] call axr_fnc_catTake};
        [_ok || {_old == ""}, "and back: " + _name, _old] call axrtest_check;
    };
    if (_tab != 2037) then {
        private _was = call _fnc_worn;
        isNil {_ok = ["left", ""] call axr_fnc_catTake};
        [!_ok && {(call _fnc_worn) isEqualTo _was}, "no Empty to take: " + _name] call axrtest_check;
    };
} forEach [[2033, "face", "ace_arsenal_currentFace"], [2035, "voice", "ace_arsenal_currentVoice"], [2037, "insignia", "ace_arsenal_currentInsignia"]];

// ----- search: words, empty, special characters -----
2008 call _fnc_left;
private _e = [];
isNil {_e = ["left"] call axr_fnc_catRead};
private _all = count _e;
private _fnc_hits = {params ["_text", ["_from", _e]]; private _r = []; isNil {_r = [_from, "", _text, false, "", false] call axr_fnc_catFilter}; _r};
[count ([""] call _fnc_hits) == _all && {count (["   "] call _fnc_hits) == _all}, "empty search and blanks show everything"] call axrtest_check;
[["zzqqxx_nothing"] call _fnc_hits isEqualTo [], "search without a hit"] call axrtest_check;
["search headgear, first text", {[_e, "", "helmet", false, "", false] call axr_fnc_catFilter}] call _fnc_time;
["search headgear, second text", {[_e, "", "beret black", false, "", false] call axr_fnc_catFilter}] call _fnc_time;
["search headgear, no hit", {[_e, "", "zzqq", false, "", false] call axr_fnc_catFilter}] call _fnc_time;
private _plain = _e select (_e findIf {(_x select 0) != ""});
[(["  " + toUpper (_plain select 0) + "  "] call _fnc_hits) isNotEqualTo [], "class in capitals with blanks is found", _plain select 0] call axrtest_check;
private _names = [
    "Mütze (Flecktarn)", "MÜTZE 100% [Baumwolle]", "Helm ""Kobra"" 5.56", "a.b*c+d?e\f{2}^$|", "Straße 'Süd' & <Nord>", "Ohne alles"
];
private _own = _names apply {["axr_no_such_" + str (_names find _x), _x, "", "#vanilla", "Arma 3", false, [_x] call axr_fnc_sortName, "CfgWeapons", false, 0]};
{
    _x params ["_text", "_want"];
    private _got = [_text, _own] call _fnc_hits;
    [_got isEqualTo _want, format ["search as plain text: %1", _text], str _got] call axrtest_check;
} forEach [
    ["mütze", [0, 1]], ["MÜTZE", [0, 1]], ["ütz", [0, 1]], ["(flecktarn)", [0]], ["(", [0]], ["100%", [1]], ["%", [1]], ["%1", []], ["[baum", [1]], ["]", [1]],
    ["""kobra""", [2]], ["""", [2]], ["5.56", [2]], ["5x56", []], [".*", []], ["b*c+d?e\f{2}^$|", [3]], ["straße süd", [4]], ["süd' straße", [4]],
    ["<nord>", [4]], ["&", [4]], ["arma ohne", [5]], ["axr_no_such_3", [3]], ["mütze kobra", []]
];
[([[], "", "x", true, "", false] call axr_fnc_catFilter) isEqualTo [] && {([[]] call axr_fnc_catMods) isEqualTo []}, "no entries at all"] call axrtest_check;
[([_own, "", "", false, "no_such_sort", true] call axr_fnc_catFilter) isEqualTo [0, 1, 2, 3, 4, 5], "unknown sort: order of the list"] call axrtest_check;

// ----- only with options; variants grouped into an entry; taking one that has no row -----
private _tab = axr_ars get "tab2008";
private _opt = [_e, "", "", true, "", false] call axr_fnc_catFilter;
[_opt findIf {!((_e select _x) select 5)} < 0 && {count _opt == {_x select 5} count _e}, "only with options", str [count _opt, _all]] call axrtest_check;
private _rowOf = [];
{
    private _entry = _e select _x;
    private _cls = _entry select 0;
    private _rec = (["CfgWeapons", _cls] call axr_fnc_modelOf) select 0;
    private _others = (values (_rec get "byTuple")) select {
        private _o = _x;
        _o in (_tab select 2) && {_o != _cls} && {_e findIf {(_x select 0) == _o} < 0}
    };
    if (_others isNotEqualTo []) exitWith {_rowOf = [_x, _cls, _others select (count _others - 1)]};
} forEach _opt;
if (_rowOf isEqualTo []) then {"catdata, search for and taking of a variant without a row: no headgear with variants" call axrtest_skip} else {
    _rowOf params ["_at", "_shown", "_variant"];
    [_at in ([_variant] call _fnc_hits), "search finds the entry of a grouped variant by class", _variant] call axrtest_check;
    private _vName = getText (configFile >> "CfgWeapons" >> _variant >> "displayName");
    [_at in ([_vName] call _fnc_hits), "and by the variant's name", _vName] call axrtest_check;
    private _ok = false;
    isNil {_ok = ["left", _variant] call axr_fnc_catTake};
    sleep 0.5;
    [_ok && {headgear player == _variant}, "variant without a row is taken", str [_shown, _variant, headgear player]] call axrtest_check;
    private _rows = ([_l] call _fnc_listed) select {private _m = ["CfgWeapons", _x] call axr_fnc_modelOf; _x != "" && {!isNil "_m"} && {((_m select 0) get "key") == (((["CfgWeapons", _variant] call axr_fnc_modelOf) select 0) get "key")}};
    [_rows isEqualTo [_variant], "its model still has one row, now this variant", str _rows] call axrtest_check;
    private _cur = "";
    isNil {_cur = ["left"] call axr_fnc_catCurrent};
    [_cur == _variant, "current is the variant", _cur] call axrtest_check;
};
private _ok = true;
private _was = call _fnc_worn;
isNil {_ok = ["left", "axr_no_such_class"] call axr_fnc_catTake};
[!_ok && {(call _fnc_worn) isEqualTo _was}, "a class that is not there: false, nothing changes"] call axrtest_check;
isNil {_ok = ["left", ""] call axr_fnc_catTake};
[_ok && {headgear player == ""}, "Empty takes the headgear off"] call axrtest_check;
isNil {_ok = ["left", ""] call axr_fnc_catTake};
[_ok, "Empty again: fine"] call axrtest_check;

// ----- ACE's search bar thins the list, not the catalogue; the text comes back -----
{
    _x params ["_t", "_name"];
    _t call _fnc_left;
    private _full = count ([_l] call _fnc_listed);
    private _before = call _fnc_worn;
    [18, "zzqqxx"] call _fnc_search;
    private _thin = count ([_l] call _fnc_listed);
    private _r = [];
    isNil {_r = ["left"] call axr_fnc_catRead};
    [_thin < _full && {count _r == _full}, "ACE's search is ignored: " + _name, str [_full, _thin, count _r]] call axrtest_check;
    [(call _fnc_worn) isEqualTo _before, "the refill takes nothing off: " + _name, str [_before, call _fnc_worn]] call axrtest_check;
    sleep 0.3;
    isNil {["left", true] call axr_fnc_catSearch};
    sleep 0.3;
    [ctrlText (_d displayCtrl 18) == "zzqqxx" && {count ([_l] call _fnc_listed) == _thin}, "the text is back and searched: " + _name, str [ctrlText (_d displayCtrl 18), count ([_l] call _fnc_listed)]] call axrtest_check;
    [(call _fnc_worn) isEqualTo _before, "putting it back takes nothing off: " + _name] call axrtest_check;
    [18, ""] call _fnc_search;
} forEach [[2002, "rifle"], [2010, "uniform"], [2033, "face"]];
// the text deleted without Enter: the bar is empty, the list still thin
2010 call _fnc_left;
private _full = count ([_l] call _fnc_listed);
[18, "zzqqxx"] call _fnc_search;
isNil {(_d displayCtrl 18) ctrlSetText ""};
sleep 0.3;
private _thin = count ([_l] call _fnc_listed);
private _r = [];
isNil {_r = ["left"] call axr_fnc_catRead};
[_thin < _full && {count _r == _full}, "empty bar, list still searched: all entries", str [_full, _thin, count _r]] call axrtest_check;

// ----- attachments: hidden switch state -----
2002 call _fnc_left;
private _hidden = [];
{
    private _cls = configName _x;
    private _base = _cls call ace_arsenal_fnc_baseWeapon;
    private _type = getNumber (_x >> "ItemInfo" >> "type");
    private _slotTab = [101, 301, 201] find _type;
    if (_base != _cls && {_slotTab >= 0} && {getNumber (configFile >> "CfgWeapons" >> _base >> "scope") == 2} && {_cls in compatibleItems primaryWeapon player}) exitWith {
        _hidden = [_cls, _base, [26, 24, 22] select _slotTab];
    };
} forEach ("getNumber (_x >> 'scope') == 1 && {isText (_x >> 'baseWeapon') || {isText (_x >> 'MRT_SwitchItemNextClass')}}" configClasses (configFile >> "CfgWeapons"));
format ["catdata hidden switch state: %1", _hidden] call axrtest_log;
if (_hidden isEqualTo []) then {"catdata, hidden switch state: no such attachment for this rifle" call axrtest_skip} else {
    _hidden params ["_raw", "_base", "_rt"];
    _rt call _fnc_right;
    private _fnc_put = {isNil {player addWeaponItem [primaryWeapon player, _raw, true]}; sleep 0.3};
    call _fnc_put;
    [_raw in primaryWeaponItems player, "hidden state mounted", str primaryWeaponItems player] call axrtest_check;
    private _r = [];
    private _cur = "";
    private _ok = false;
    isNil {_r = ["right"] call axr_fnc_catRead; _cur = ["right"] call axr_fnc_catCurrent};
    [_r findIf {(_x select 0) == _cur} >= 0 && {_raw in primaryWeaponItems player}, "read: state stays, an entry is marked", str [_cur, primaryWeaponItems player]] call axrtest_check;
    if (_r findIf {(_x select 0) == _base} >= 0) then {
        // ACE notes the raw class after it filled the tab
        (ace_arsenal_currentItems select 18) set [[26, 24, 22] find _rt, _raw];
        isNil {_cur = ["right"] call axr_fnc_catCurrent; _ok = ["right", _base] call axr_fnc_catTake};
        [_cur == _base && {_ok} && {_raw in primaryWeaponItems player}, "taking the marked entry again keeps the state", str [_cur, primaryWeaponItems player]] call axrtest_check;
    };
    {
        _x params ["_bar", "_side"];
        (ace_arsenal_currentItems select 18) set [[26, 24, 22] find _rt, _raw];
        isNil {
            // the typed text itself (ACE's search) may already replace the state: put it on after the search
            (_d displayCtrl _bar) ctrlSetText "zzqqxx";
            [_d, _d displayCtrl _bar, false] call ace_arsenal_fnc_handleSearchbar;
        };
        call _fnc_put;
        (ace_arsenal_currentItems select 18) set [[26, 24, 22] find _rt, _raw];
        isNil {[_side] call axr_fnc_catRead};
        sleep 0.4;
        [_raw in primaryWeaponItems player, format ["refill %1 without the search text keeps the state", _side], str primaryWeaponItems player] call axrtest_check;
        isNil {[_side, true] call axr_fnc_catSearch};
        sleep 0.4;
        [_raw in primaryWeaponItems player, format ["putting the text back %1 keeps the state", _side], str primaryWeaponItems player] call axrtest_check;
        [_bar, ""] call _fnc_search;
        call _fnc_put;
    } forEach [[19, "right"], [18, "left"]];
    (ace_arsenal_currentItems select 18) set [[26, 24, 22] find _rt, _base];   // ACE's note when the Arsenal opens
    isNil {_ok = ["right", ""] call axr_fnc_catTake};
    [_ok && {!(_raw in primaryWeaponItems player)}, "a hidden state is taken off by Empty", str primaryWeaponItems player] call axrtest_check;
};

// ----- attachments and magazines: another one, a variant without a row, off, contents of the list -----
{
    _x params ["_rt", "_name", "_at"];
    _rt call _fnc_right;
    private _r = [format ["read %1", _name], {["right"] call axr_fnc_catRead}] call _fnc_time;
    private _fnc_on = {private _i = ((getUnitLoadout player) select 0) param [_at, ""]; if (_i isEqualType []) then {_i param [0, ""]} else {_i}};
    [(_r apply {_x select 0}) isEqualTo ([_a] call _fnc_listed), "entries as ACE's rows: " + _name, str count _r] call axrtest_check;
    private _now = call _fnc_on;
    private _i = _r findIf {(_x select 0) != "" && {(_x select 0) != (_now call ace_arsenal_fnc_baseWeapon)}};
    if (_i < 0) then {format ["catdata, taking attachments: %1: nothing else to take", _name] call axrtest_skip; continue};
    private _cls = (_r select _i) select 0;
    private _ok = false;
    isNil {_ok = ["right", _cls] call axr_fnc_catTake};
    sleep 0.3;
    [_ok && {(call _fnc_on) == _cls}, "taken: " + _name, str [_now, _cls, call _fnc_on]] call axrtest_check;
    private _pair = [];
    {
        _y params ["_set", "_classes"];
        private _rows = [_a] call _fnc_listed;
        private _free = _classes select {!(_x in _rows)};
        if (_free isNotEqualTo []) exitWith {_pair = _free};
    } forEach ((axr_ars get "right") getOrDefault ["attAllowed", createHashMap]);
    if (_pair isNotEqualTo []) then {
        private _v = _pair select 0;
        isNil {_ok = ["right", _v] call axr_fnc_catTake};
        sleep 0.3;
        [_ok && {(call _fnc_on) == _v}, "variant without a row: " + _name, str [_v, call _fnc_on]] call axrtest_check;
    };
    isNil {_ok = ["right", ""] call axr_fnc_catTake};
    sleep 0.3;
    [_ok && {(call _fnc_on) == ""}, "taken off: " + _name, call _fnc_on] call axrtest_check;
} forEach [[22, "optics", 3], [24, "rails", 2], [3002, "magazine", 4]];
[primaryWeapon player == _rifle, "the rifle is still there", primaryWeapon player] call axrtest_check;

// ----- contents: +, -, five, grey, variants, big lists -----
2014 call _fnc_left;
{
    _x params ["_rt", "_name"];
    _rt call _fnc_right;
    private _was = getUnitLoadout player;
    private _r = [format ["read contents %1 first", _name], {["right"] call axr_fnc_catRead}] call _fnc_time;
    _r = [format ["read contents %1 again (%2)", _name, count _r], {["right"] call axr_fnc_catRead}] call _fnc_time;
    [(_r apply {_x select 0}) isEqualTo ([_t] call _fnc_listed) && {getUnitLoadout player isEqualTo _was}, "contents as ACE's rows, nothing changed: " + _name, str count _r] call axrtest_check;
    private _noRoot = _r select {(_x select 7) == "" || {!isClass (configFile >> (_x select 7) >> (_x select 0))}};
    [_noRoot isEqualTo [], "config root of every row: " + _name, str (_noRoot select [0, 3])] call axrtest_check;
    private _bad = _r select {(_x select 8) isEqualTo (backpackContainer player canAdd (_x select 0))};
    [_bad isEqualTo [], "grey is what does not fit: " + _name, str (_bad select [0, 3])] call axrtest_check;
    isNil {axrtest_catSorts = ["right"] call axr_fnc_catSorts};
    private _combo = _d displayCtrl 17;
    private _inField = [];
    for "_i" from 0 to (lbSize _combo) - 1 do {if ((_combo lbData _i) find "axr_sortChecklist" != 0) then {_inField pushBack [_combo lbData _i, _combo lbText _i]}};
    [axrtest_catSorts isEqualTo _inField, "sorts as in ACE's field: contents " + _name, str [axrtest_catSorts, _inField]] call axrtest_check;
} forEach [[38, "misc"], [32, "magazines"], [34, "grenades"], [36, "explosives"], [22, "optics"], [61, "tools"]];

38 call _fnc_right;
private _c = [];
isNil {_c = ["right"] call axr_fnc_catRead};
// not a first aid kit: ACE medical swaps those for its own items
private _k = _c findIf {
    (_x select 9) == 0 && {!(_x select 8)} && {(_x select 7) == "CfgWeapons"} && {!((_x select 0) in ["FirstAidKit", "Medikit"])}
        && {private _mass = [_x select 0] call axr_fnc_itemMass; _mass >= 5 && {_mass <= 30}}
};
if (_k < 0) then {[false, "an item for + and - is listed"] call axrtest_check} else {
    private _entry = _c select _k;
    private _item = _entry select 0;
    format ["catdata + and - with %1", _item] call axrtest_log;
    private _start = _entry select 9;
    private _fnc_have = {{_x == _item} count backpackItems player};
    [_start == call _fnc_have, "amount of a row", str [_start, call _fnc_have]] call axrtest_check;
    private _ok = false;
    ace_arsenal_shiftState = true;   // stuck Shift of the Arsenal's display
    _ok = ["+1", {["right", _item, 1] call axr_fnc_catTake}] call _fnc_time;
    [_ok && {call _fnc_have == _start + 1} && {(_entry select 9) == _start + 1}, "+1 adds one, entry updated in place", str [call _fnc_have, _entry]] call axrtest_check;
    [ace_arsenal_shiftState, "Shift state of ACE untouched"] call axrtest_check;
    ace_arsenal_shiftState = false;
    isNil {_ok = ["right", _item, 5] call axr_fnc_catTake};
    [_ok && {call _fnc_have == _start + 6}, "+5 adds five", str call _fnc_have] call axrtest_check;
    isNil {_ok = ["right", _item, -5] call axr_fnc_catTake; _ok = _ok && {["right", _item, -1] call axr_fnc_catTake}};
    [_ok && {call _fnc_have == _start}, "-5 and -1 take them out", str call _fnc_have] call axrtest_check;
    for "_i" from 1 to 200 do {isNil {["right", _item, 5] call axr_fnc_catTake}; if (!(backpackContainer player canAdd _item)) exitWith {}};
    private _n = call _fnc_have;
    isNil {_ok = ["right", _item, 1] call axr_fnc_catTake};
    [!_ok && {call _fnc_have == _n} && {_entry select 8}, "full: false, nothing added, greyed", str [_n, _entry]] call axrtest_check;
    isNil {call axr_fnc_catGrey};
    private _wrong = _c select {(_x select 8) isEqualTo (backpackContainer player canAdd (_x select 0))};
    [_wrong isEqualTo [], "full: every other entry greyed as well", str (_wrong select [0, 3])] call axrtest_check;
    for "_i" from 1 to 200 do {isNil {["right", _item, -5] call axr_fnc_catTake}; if (call _fnc_have == 0) exitWith {}};
    isNil {_ok = ["right", _item, -1] call axr_fnc_catTake};
    [!_ok && {!(_entry select 8)} && {(_entry select 9) == 0}, "none left: false, no longer greyed", str _entry] call axrtest_check;
};
// a variant without a row
{
    _x call _fnc_right;
    private _pair = [];
    private _rows = [_t] call _fnc_listed;
    {
        _y params ["_set", "_classes"];
        private _free = _classes select {!(_x in _rows) && {backpackContainer player canAdd _x}};
        if (_free isNotEqualTo []) exitWith {_pair = _free};
    } forEach ((axr_ars get "right") getOrDefault ["attAllowed", createHashMap]);
    if (_pair isEqualTo []) then {format ["catdata, variant without a row into the backpack: tab %1: no grouped variant", _x] call axrtest_skip; continue};
    private _v = _pair select 0;
    private _ok = false;
    isNil {["right"] call axr_fnc_catRead; _ok = ["right", _v, 1] call axr_fnc_catTake};
    [_ok && {_v in ([_t] call _fnc_listed)} && {(getUnitLoadout player select 5 select 1) findIf {(_x select 0) isEqualTo _v} >= 0}, format ["variant without a row goes in: %1", _x], str [_v, backpackItems player]] call axrtest_check;
    isNil {["right", _v, -1] call axr_fnc_catTake};
} forEach [38, 32, 34];

// thousands of rows: real classes added to ACE's table (gone with the next fill)
32 call _fnc_right;
isNil {
    private _n = (lnbSize _t) select 0;
    {
        if (_n >= 3000) exitWith {};
        private _row = _t lnbAddRow ["", getText (_x >> "displayName") + " x", "0"];
        _t lnbSetData [[_row, 0], configName _x];
        _n = _n + 1;
    } forEach (("isText (_x >> 'displayName')" configClasses (configFile >> "CfgMagazines")) + ("isText (_x >> 'displayName')" configClasses (configFile >> "CfgWeapons")));
};
private _big = ["read 3000, new classes", {["right"] call axr_fnc_catRead}] call _fnc_time;
_big = [format ["read 3000 again (%1)", count _big], {["right"] call axr_fnc_catRead}] call _fnc_time;
[axrtest_catMs < 200, "3000 entries read in under 200 ms", axrtest_catMs toFixed 1] call axrtest_check;
private _sid = (axrtest_catSorts param [0, [""]]) select 0;
isNil {_sid = ((["right"] call axr_fnc_catSorts) select 0) select 0};
["filter 3000: sort, first", {[_big, "", "", false, _sid, false] call axr_fnc_catFilter}] call _fnc_time;
["filter 3000: search, first", {[_big, "", "a", false, _sid, false] call axr_fnc_catFilter}] call _fnc_time;
{
    _x params ["_text", "_mod", "_only"];
    private _r = [format ["filter 3000: '%1' mod '%2' options %3", _text, _mod, _only], {[_big, _mod, _text, _only, _sid, false] call axr_fnc_catFilter}] call _fnc_time;
    [axrtest_catMs < 30, format ["filter pass under 30 ms: '%1' '%2' %3", _text, _mod, _only], str [axrtest_catMs toFixed 1, count _r]] call axrtest_check;
} forEach [["", "", false], ["5.56 mag", "", false], ["zzqq", "", false], ["rnd", "#vanilla", false], ["", "", true]];
["mods of 3000", {[_big] call axr_fnc_catMods}] call _fnc_time;

// ----- weapons: a class and its base class are two items -----
2002 call _fnc_left;
private _rows = [_l] call _fnc_listed;
private _two = [];    // [variant, base class with a row]
private _model = [];  // the same, variant of the row's model: can be picked as an option
{
    private _v = configName _x;
    private _b = _v call ace_arsenal_fnc_baseWeapon;
    if (_b == _v || {!(_b in _rows)}) then {continue};
    if (_two isEqualTo []) then {_two = [_v, _b]};
    private _row = [-1, false];
    axrtest_class = _v;
    isNil {_row = ["left", axrtest_class] call axr_fnc_catRow};
    if ((_row select 0) >= 0) exitWith {_model = [_v, _b]};
} forEach ("getNumber (_x >> 'type') == 1 && {getNumber (_x >> 'scope') > 0}" configClasses (configFile >> "CfgWeapons"));
format ["catdata weapon and base class: %1, of one model: %2", _two, _model] call axrtest_log;
if (_two isEqualTo []) then {"catdata, base class while a variant is worn: no such rifle" call axrtest_skip} else {
    _two params ["_v", "_b"];
    private _ok = false;
    isNil {
        player addWeapon _v;
        ace_arsenal_currentItems set [0, _v];
        _ok = ["left", _b] call axr_fnc_catTake;
    };
    sleep 0.5;
    [_ok && {primaryWeapon player == _b}, "base class while a variant is worn: put on", str [_v, _b, _ok, primaryWeapon player]] call axrtest_check;
};
if (_model isEqualTo []) then {"catdata, variant while the base class is worn: no such rifle in a model" call axrtest_skip} else {
    _model params ["_v", "_b"];
    private _ok = false;
    isNil {["left", _b] call axr_fnc_catTake; _ok = ["left", _v] call axr_fnc_catTake};
    sleep 0.5;
    [_ok && {primaryWeapon player == _v}, "variant with another base class: put on, returns true", str [_v, _b, _ok, primaryWeapon player]] call axrtest_check;
};

// ----- no right list: nothing worn there -----
2008 call _fnc_left;
private _none = [0];
isNil {_none = ["right"] call axr_fnc_catRead};
[_none isEqualTo [], "right side of a tab without one is empty"] call axrtest_check;
call axrtest_close;
isNil {_none = [["left"] call axr_fnc_catRead, ["left"] call axr_fnc_catCurrent, ["left", "H_HelmetB"] call axr_fnc_catTake]};
[_none isEqualTo [[], "", false], "Arsenal closed: empty, no error", str _none] call axrtest_check;
