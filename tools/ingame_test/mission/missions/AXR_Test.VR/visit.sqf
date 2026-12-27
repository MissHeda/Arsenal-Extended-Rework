// Phases empty, german, english, mp: walks through everything the Arsenal shows; script errors, cut words, rows. What a box offers changes.
axrtest_errors = [];
addMissionEventHandler ["ScriptError", {
    params ["_text", "_file", "_line"];
    axrtest_errors pushBack format ["%1:%2 %3", _file, _line, _text];
}];
private _phase = uiNamespace getVariable ["axrtest_phase", ""];
if (isMultiplayer) then {_phase = "mp"};
private _cut = createHashMap;
// words of ours that do not fit their control
private _fnc_cut = {
    params ["_display", "_where"];
    {
        private _class = ctrlClassName _x;
        if ((_class select [0, 4] == "axr_" || {_class select [0, 6] == "aceax_"}) && {ctrlShown _x} && {ctrlType _x in [0, 1, 16]} && {ctrlText _x != ""} && {!(".paa" in ctrlText _x)}) then {
            private _w = (ctrlPosition _x) select 2;
            if (_w > 0 && {ctrlTextWidth _x > _w + 2 * pixelW} && {ctrlTextHeight _x < 2 * ctrlFontHeight _x}) then {_cut set [ctrlText _x, [_where, _class, round (ctrlTextWidth _x / pixelW), round (_w / pixelW)]]};
        };
    } forEach allControls _display;
};
private _fnc_new = {private _n = _this select 0; axrtest_errors select [_n]};
private _fnc_visit = {
    params ["_label", ["_deep", true]];
    private _d = call axrtest_display;
    private _from = count axrtest_errors;
    if (isNull _d) exitWith {[false, _label + ": the Arsenal is open"] call axrtest_check};
    private _rows = [];
    {
        _x params ["_idc", "_name"];
        _idc call axrtest_tab;
        sleep 0.35;
        private _list = _d displayCtrl 13;
        _rows pushBack [_name, lbSize _list];
        private _n = lbSize _list;
        {if (_x >= 0 && {_x < _n}) then {_list lbSetCurSel _x; sleep 0.25}} forEach ([[0], [0, 1, floor (_n / 2), _n - 1, 1]] select _deep);
        [_d, _label + " " + _name] call _fnc_cut;
        private _right = [22, 24, 26, 28, 3002, 3004, 30, 32, 34, 36, 38, 61, 63, 65, 67, 69, 71] select {private _c = _d displayCtrl _x; !isNull _c && {ctrlShown _c} && {ctrlEnabled _c} && {ctrlFade _c < 1}};
        {
            isNil {[_d, _d displayCtrl _x] call ace_arsenal_fnc_fillRightPanel};
            sleep 0.2;
            private _r = _d displayCtrl 14;
            private _t = _d displayCtrl 15;
            if (ctrlShown _r && {lbSize _r > 0}) then {{_r lbSetCurSel _x; sleep 0.1} forEach [0, lbSize _r - 1]};
            if (ctrlShown _t && {((lnbSize _t) select 0) > 0}) then {_t lnbSetCurSelRow 0; isNil {[_d, 1] call ace_arsenal_fnc_buttonCargo}; sleep 0.1; isNil {[_d, -1] call ace_arsenal_fnc_buttonCargo}; sleep 0.1};
        } forEach _right;
        [_d, _label + " " + _name] call _fnc_cut;
        if (_idc in [2002, 2010, 2014]) then {
            private _shown = "cat" in axr_ars;
            isNil {["left"] call axr_fnc_catOpen};
            sleep 0.8;
            private _cat = axr_cat getOrDefault ["display", displayNull];
            if (!isNull _cat) then {
                [_cat, _label + " catalogue " + _name] call _fnc_cut;
                if (_idc == 2010) then {("120_" + _phase + "_" + (_label splitString " " joinString "_") + "_cat") call axrtest_shot};
                _cat closeDisplay 2;
                sleep 0.4;
            } else {format ["%1 %2: no catalogue", _label, _name] call axrtest_log};
        };
        if (_idc == 2010) then {("121_" + _phase + "_" + (_label splitString " " joinString "_") + "_list") call axrtest_shot};
    } forEach [[2002, "primary"], [2004, "handgun"], [2006, "launcher"], [2008, "headgear"], [2010, "uniform"], [2012, "vest"], [2014, "backpack"], [2016, "goggles"], [2018, "nvg"], [2020, "binocular"], [2022, "map"], [2024, "gps"], [2026, "radio"], [2029, "compass"], [2031, "watch"], [2033, "face"], [2035, "voice"], [2037, "insignia"]];
    format ["%1 rows %2", _label, _rows] call axrtest_log;
    // search, settings, loadouts
    2010 call axrtest_tab;
    sleep 0.3;
    isNil {call axr_fnc_setOpen};
    sleep 1;
    private _set = axr_ars getOrDefault ["settings", displayNull];
    [!isNull _set, _label + ": the settings window opens"] call axrtest_check;
    if (!isNull _set) then {
        {
            isNil {[_set, _x select 0] call axr_fnc_setPreview};
            sleep 0.05;
            [_set, _label + " settings"] call _fnc_cut;
        } forEach (_set getVariable ["axr_rows", []]);
        if (_deep) then {("122_" + _phase + "_settings") call axrtest_shot};
        _set closeDisplay 2;
        sleep 0.4;
    };
    createDialog "ace_arsenal_loadoutsDisplay";
    sleep 1;
    private _lo = findDisplay 1127002;
    [!isNull _lo && {axr_lo isNotEqualTo createHashMap}, _label + ": the loadout screen opens"] call axrtest_check;
    if (!isNull _lo) then {
        [_lo, _label + " loadouts"] call _fnc_cut;
        if (_deep) then {("123_" + _phase + "_loadouts") call axrtest_shot};
        _lo closeDisplay 2;
        sleep 0.6;
    };
    private _errors = [_from] call _fnc_new;
    [_errors isEqualTo [], _label + ": no script error", str (_errors select [0, 4])] call axrtest_check;
};
private _fnc_open = {
    params ["_box", "_who", ["_all", false]];
    call axrtest_close;
    if (_all) then {[_box, _who, true] call ace_arsenal_fnc_openBox} else {[_box, _who] call ace_arsenal_fnc_openBox};
    private _t0 = diag_tickTime;
    waitUntil {!isNull (call axrtest_display) || {diag_tickTime - _t0 > 25}};
    sleep 1.5;
    !isNull (call axrtest_display)
};
private _fnc_naked = {
    removeAllWeapons player; removeAllItems player; removeAllAssignedItems player; removeUniform player; removeVest player; removeBackpack player; removeHeadgear player; removeGoggles player;
};
if (_phase in ["german", "english"]) then {
    format ["language %1", language] call axrtest_log;
    [(toLower language) == _phase, "the game speaks " + _phase, language] call axrtest_check;
    player forceAddUniform "U_B_CombatUniform_mcam"; player addVest "V_PlateCarrier1_rgr"; player addBackpack "B_Kitbag_mcamo"; player addWeapon "arifle_MX_F";
    [player, player, true] call _fnc_open;
    ["full"] call _fnc_visit;
};
if (_phase == "empty") then {
    private _box = "Box_NATO_Ammo_F" createVehicle (getPosATL player vectorAdd [3, 0, 0]);
    {
        _x params ["_label", "_offers", "_dressed"];
        call _fnc_naked;
        if (_dressed) then {player forceAddUniform "U_B_CombatUniform_mcam"; player addVest "V_PlateCarrier1_rgr"; player addBackpack "B_Kitbag_mcamo"; player addWeapon "arifle_MX_F"; player addItemToUniform "FirstAidKit"};
        [_box, true] call ace_arsenal_fnc_removeBox;
        [_box, _offers] call ace_arsenal_fnc_initBox;
        private _before = getUnitLoadout player;
        private _open = [_box, player] call _fnc_open;
        format ["%1: open %2, offers %3", _label, _open, count (_box getVariable ["ace_arsenal_virtualItems", createHashMap])] call axrtest_log;
        if (_open) then {[_label, false] call _fnc_visit} else {(_label + ": ACE does not open it") call axrtest_log};
    } forEach [
        ["nothing offered, naked", [], false], ["nothing offered, dressed", [], true],
        ["one uniform", ["U_B_CombatUniform_mcam"], false], ["one uniform of a family, another worn", ["U_B_CombatUniform_mcam_tshirt"], true],
        ["only magazines", ["30Rnd_65x39_caseless_mag", "30Rnd_65x39_caseless_mag_Tracer"], true], ["only a face item", ["G_Combat", "ItemMap"], true]
    ];
};
if (_phase == "mp") then {
    [!isServer && {isMultiplayer} && {hasInterface}, "a client on a dedicated server"] call axrtest_check;
    [!axr_garage, "no switch to the vehicles"] call axrtest_check;
    waitUntil {!isNil "axrtest_box"};
    [player, player, true] call _fnc_open;
    ["full"] call _fnc_visit;
    // loadouts shared through ACE
    private _old = profileNamespace getVariable ["ace_arsenal_saved_loadouts", []];
    private _data = player call CBA_fnc_getLoadout;
    profileNamespace setVariable ["ace_arsenal_saved_loadouts", [["Mine", +_data], ["Shared one", +_data]]];
    createDialog "ace_arsenal_loadoutsDisplay";
    sleep 1.2;
    private _o = findDisplay 1127002;
    private _list = _o displayCtrl 302;
    private _fnc_pick = {
        private _r = -1;
        for "_i" from 0 to ((lnbSize _list) select 0) - 1 do {if ((_list lnbText [_i, 1]) == _this) exitWith {_r = _i}};
        _list lnbSetCurSelRow _r;
        isNil {[_o, _list, _r] call ace_arsenal_fnc_onSelChangedLoadouts; [] call axr_fnc_loSync};
        _r
    };
    "Shared one" call _fnc_pick;
    [ctrlEnabled (_o displayCtrl 306), "sharing is offered"] call axrtest_check;
    isNil {[_o, _o displayCtrl 306] call ace_arsenal_fnc_buttonLoadoutsShare};
    sleep 1;
    "124_mp_shared_mine" call axrtest_shot;
    isNil {[_o, _o displayCtrl 406] call ace_arsenal_fnc_loadoutsChangeTab};
    sleep 1;
    [((lnbSize _list) select 0) == 1 && {{ctrlShown _x} count (axr_lo get "column") == 0}, "the shared one stands in its tab, no categories there", str lnbSize _list] call axrtest_check;
    "125_mp_shared_tab" call axrtest_shot;
    removeHeadgear player; removeVest player;
    private _r = "Shared one" call _fnc_pick;
    isNil {[_o, _o displayCtrl 305] call ace_arsenal_fnc_buttonLoadoutsLoad};
    sleep 0.5;
    [_r == 0 && {vest player == ((_data select 0) select 4) param [0, ""]}, "a shared loadout loads"] call axrtest_check;
    _o closeDisplay 2;
    sleep 0.8;
    profileNamespace setVariable ["ace_arsenal_saved_loadouts", _old];
    // the server's box, and an AI soldier instead of the player
    [([axrtest_box, player] call _fnc_open), "the server's box opens"] call axrtest_check;
    ["box of the server", false] call _fnc_visit;
    private _ai = (createGroup west) createUnit ["B_Soldier_F", player getPos [4, 90], [], 0, "NONE"];
    private _mine = getUnitLoadout player;
    [([_ai, _ai, true] call _fnc_open), "for an AI soldier"] call axrtest_check;
    ["AI soldier", false] call _fnc_visit;
    call axrtest_close;
    [(getUnitLoadout player) isEqualTo _mine, "the player keeps his own gear meanwhile"] call axrtest_check;
};
call axrtest_close;
{format ["CUT %1 %2", _x, _y] call axrtest_log} forEach _cut;
[count _cut == 0, "no word of ours is cut", str count _cut] call axrtest_check;
[axrtest_errors isEqualTo [], "no script error at all", str (axrtest_errors select [0, 5])] call axrtest_check;
[axr_lo isEqualTo createHashMap && {axr_cat isEqualTo createHashMap || {isNull (axr_cat getOrDefault ["display", displayNull])}}, "nothing of ours stays open"] call axrtest_check;
