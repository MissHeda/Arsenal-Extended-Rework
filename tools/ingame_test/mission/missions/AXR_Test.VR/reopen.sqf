// Phase "reopen": second start on the profile of phase "main". The stored layout is back; broken stored values
// give the default without an error; with BWSK loaded: its attachment entries (1.5.7: 419, 1.5.8: 416) are indexed and work.
// run_test.ps1 -Slice a-b: only attachment models a..b-1 (sorted by name), and the layout checks only in the slice
// that starts at 0. Each new weapon loads its models and textures: about 60 in one game ran the test machine out of
// memory (the same with and without the rework, measured by the soak phase), so the 100 models go in slices.
private _slice = uiNamespace getVariable ["axrtest_slice", [0, 1000]];
if ((_slice select 0) == 0) then {
private _expect = profileNamespace getVariable "axrtest_expect";
[!isNil "_expect", "phase main left a layout to compare with"] call axrtest_check;
[call axrtest_open, "arsenal opens"] call axrtest_check;
private _d = call axrtest_display;
if (!isNil "_expect") then {
    [axr_layout isEqualTo _expect, "after a restart the stored layout is back", format ["%1 vs %2", axr_layout, _expect]] call axrtest_check;
    private _gw = pixelW * pixelGridNoUIScale * 0.25;
    private _lim = [] call axr_fnc_layoutLimits;
    [abs (((ctrlPosition (_d displayCtrl 13)) select 2) / _gw - (_lim select 0)) < 0.6, "left list has the stored width", str _lim] call axrtest_check;
};
"21_reopened" call axrtest_shot;
call axrtest_close;

// ----- broken stored values -----
{
    _x params ["_value", "_want", "_name"];
    profileNamespace setVariable ["axr_layout", _value];
    [call axrtest_open, "arsenal opens with stored " + _name] call axrtest_check;
    [axr_layout isEqualTo _want, "stored " + _name + " gives " + str _want, str axr_layout] call axrtest_check;
    if (_forEachIndex == 3) then {"22_broken_values" call axrtest_shot};
    call axrtest_close;
} forEach [
    ["garbage", axrtest_default, "text"],
    [42, axrtest_default, "number"],
    [[], axrtest_default, "empty array"],
    [[1, [1, 2, "o:" + (toString [65, 66, 67])], [0, "x"], [1e30, -7], [-1, 99999]], [1, ["o:abc"], [false, false], [-1, -1], [-1, -1]], "array of wrong parts"],
    [[1, [], [true, true], [5000, 12], [300, 2500]], [1, [], [true, true], [-1, -1], [300, -1]], "out-of-range sizes"]
];
// widths beyond the screen are cut to the room there is
profileNamespace setVariable ["axr_layout", [1, [], [false, false], [-1, -1], [2000, 2000]]];
call axrtest_open;
_d = call axrtest_display;
private _gw = pixelW * pixelGridNoUIScale * 0.25;
private _l = ctrlPosition (_d displayCtrl 13);
private _r = ctrlPosition (_d displayCtrl 5);
format ["huge widths: left %1..%2, right frame %3..%4, safeZone %5..%6", _l select 0, (_l select 0) + (_l select 2), _r select 0, (_r select 0) + (_r select 2), safeZoneX, safeZoneX + safeZoneW] call axrtest_log;
[(_l select 0) + (_l select 2) < (_r select 0) && {(_r select 0) + (_r select 2) <= safeZoneX + safeZoneW + 0.001}, "huge stored widths stay on the screen, lists do not overlap"] call axrtest_check;
"23_huge_widths" call axrtest_shot;
call axrtest_close;
profileNamespace setVariable ["axr_layout", nil];
};

// ----- BWSK: the attachment entries -----
if (!isClass (configFile >> "CfgPatches" >> "bwsk_acex")) exitWith {"no BWSK: attachment checks skipped" call axrtest_log};

private _infos = "true" configClasses (configFile >> "XtdGearInfos" >> "CfgWeapons");
private _att = _infos select {(toLowerANSI getText (_x >> "model")) find "bwsk_acex_att_" == 0};
private _models = createHashMap;
{(_models getOrDefault [toLowerANSI getText (_x >> "model"), [], true]) pushBack configName _x} forEach _att;
format ["attachment entries %1 in %2 models", count _att, count _models] call axrtest_log;
[[count _att, count _models] in [[416, 100], [419, 100], [397, 81]], "BWSK has 419 (1.5.7) / 416 (1.5.8) attachment entries in 100 models, or 397 in 81 (since 2026-12-22, models with one variant left out)", format ["%1 / %2", count _att, count _models]] call axrtest_check;

private _wrong = [];
{
    private _cls = configName _x;
    private _got = ["CfgWeapons", _cls] call axr_fnc_modelOf;
    private _name = if (isNil "_got") then {""} else {toLowerANSI ((_got select 0) get "name")};
    if (_name != toLowerANSI getText (_x >> "model")) then {_wrong pushBack [_cls, _name]};
} forEach _att;
[_wrong isEqualTo [], "every attachment entry is grouped under its model", format ["%1 wrong: %2", count _wrong, _wrong select [0, 10]]] call axrtest_check;

// one weapon each: the BWSK weapons in XtdGearInfos (scope 2)
private _weapons = (_infos select {
    private _c = configFile >> "CfgWeapons" >> configName _x;
    getNumber (_c >> "scope") == 2 && {getNumber (_c >> "type") == 1}
}) apply {configName _x};
_weapons = _weapons select {_x call axrtest_linksOk};
format ["%1 BWSK rifles to mount on", count _weapons] call axrtest_log;
private _slots = [["CowsSlot", 22], ["PointerSlot", 24], ["MuzzleSlot", 26], ["UnderBarrelSlot", 28]];
private _worked = 0;
private _noWeapon = [];
private _failed = [];
private _single = 0;
private _shots = 0;
private _keys = keys _models;
_keys sort true;
_keys = _keys select [_slice select 0, (_slice select 1) - (_slice select 0)];
format ["attachment slice %1: %2 models", _slice, count _keys] call axrtest_log;
{
    private _model = _x;
    private _members = _models get _x;
    private _all = _members apply {toLowerANSI _x};
    private _classes = _members select {getNumber (configFile >> "CfgWeapons" >> _x >> "scope") == 2};
    if (_classes isEqualTo []) then {_classes = _members};
    private _first = _classes select 0;
    private _pick = [];
    {
        private _w = _x;
        {
            _x params ["_slot", "_tab"];
            if ((toLowerANSI _first) in ((compatibleItems [_w, _slot]) apply {toLowerANSI _x})) exitWith {_pick = [_w, _slot, _tab]};
        } forEach _slots;
        if (_pick isNotEqualTo []) exitWith {};
    } forEach _weapons;
    if (_pick isEqualTo []) then {_noWeapon pushBack _model; continue};
    _pick params ["_w", "_slot", "_tab"];
    removeAllWeapons player;
    player addWeapon _w;
    player addPrimaryWeaponItem _first;
    call axrtest_open;
    _d = call axrtest_display;
    // the right tab buttons do not answer ctrlActivate (measured: ACE stayed on the optic tab): run what they run
    isNil {[_d, _d displayCtrl _tab] call ace_arsenal_fnc_fillRightPanel};
    sleep 0.8;
    private _right = axr_ars get "right";
    private _rec = _right get "rec";
    private _shown = if (isNil "_rec") then {""} else {toLowerANSI (_rec get "name")};
    private _members14 = ((_right getOrDefault ["attAllowed", createHashMap]) getOrDefault ["CfgWeapons/" + _model, [createHashMap, []]]) select 1;
    if (_shown == "" && {count _members14 < 2}) then {
        // one class of the model for this weapon: the panel stays hidden on purpose (nothing to choose)
        _single = _single + 1;
        _worked = _worked + 1;
        format ["attachment single %1 on %2: %3 class(es) for this weapon", _model, _w, count _members14] call axrtest_log;
    } else {
    if (_shown != _model) then {
        private _lb = _d displayCtrl 14;   // attachments: ACE's list 14
        private _sel = lbCurSel _lb;
        private _rows = [];
        for "_i" from 0 to (lbSize _lb) - 1 do {_rows pushBack toLowerANSI (_lb lbData _i)};
        _failed pushBack [_model, "panel shows " + _shown, _w];
        format ["attachment diag %1: mounted %2, ACE right panel %3, list 14 shown %4 sel %5 data %6 rows %7, first %8 at row %9, mode %10 current items %11",
            _model, primaryWeaponItems player, missionNamespace getVariable ["ace_arsenal_currentRightPanel", -1], ctrlShown _lb, _sel,
            _lb lbData _sel, count _rows, _first, _rows find toLowerANSI _first, _right get "mode", (missionNamespace getVariable ["ace_arsenal_currentItems", []]) param [18, []]] call axrtest_log;
    } else {
        // a value that is not chosen yet and not greyed out; clicking it must mount another class of the model
        private _cells = (_right get "cells") select {
            // the panel greys a value out on its check box (a combination the model does not have), not on the button
            !isNull (_x select 6) && {ctrlShown (_x select 6)} && {!isNull (_x select 5)} && {ctrlEnabled (_x select 5)} && {!cbChecked (_x select 5)}
        };
        if (_cells isEqualTo []) then {
            _single = _single + 1;
            _worked = _worked + 1;
        } else {
            // ctrlActivate does not run handlers added with ctrlAddEventHandler: call the click handler unscheduled
            private _button = (_cells select 0) select 6;
            // compare with what is mounted right before the click: ACE itself may swap a switchable pair (CBA accessory
            // switching, its baseWeapon names the twin) when the tab is filled, so _first is not always still on
            private _before = ((primaryWeaponItems player) select {(toLowerANSI _x) in _all}) apply {toLowerANSI _x};
            isNil {[_button] call axr_fnc_uiClick};
            sleep 0.8;
            private _items = (primaryWeaponItems player) select {_x != ""};
            private _now = _items select {(toLowerANSI _x) in _all};
            if (_now isNotEqualTo [] && {(_now apply {toLowerANSI _x}) isNotEqualTo _before}) then {
                _worked = _worked + 1;
                if (_shots < 3) then {_shots = _shots + 1; format ["24_attachment_%1", _shots] call axrtest_shot};
            } else {
                _failed pushBack [_model, format ["click on %1 left %2", (_cells select 0) select 4, primaryWeaponItems player], _w];
                private _cell = _cells select 0;
                private _lb = _d displayCtrl 14;
                private _rows = [];
                for "_i" from 0 to (lbSize _lb) - 1 do {_rows pushBack (_lb lbData _i)};
                private _rec2 = _right get "rec";
                private _find = if (isNil "_rec2") then {"no rec"} else {
                    [_rec2, _right get "ids", _cell select 2, _cell select 4, 2, _right get "allowed"] call axr_fnc_find
                };
                format ["click diag %1: option %2 value %3, find %4, cls %5, values %6, sel row %7 data %8, model rows %9, allowed %10",
                    _model, _cell select 2, _cell select 4, _find, _right get "cls", _right get "values", lbCurSel _lb,
                    _lb lbData (lbCurSel _lb), _rows select {(toLowerANSI _x) in _all}, _right get "allowed"] call axrtest_log;
            };
        };
    };
    };
    format ["attachment model %1 on %2: %3", _model, _w, ["ok", "FAIL"] select (_failed findIf {(_x select 0) == _model} >= 0)] call axrtest_log;
    call axrtest_close;
} forEach _keys;
format ["attachments: %1 models work (%2 have one class or no free value), %3 failed, %4 without a BWSK rifle that takes them", _worked, _single, count _failed, count _noWeapon] call axrtest_log;
{format ["attachment fail %1", _x] call axrtest_log} forEach _failed;
if (_noWeapon isNotEqualTo []) then {format ["attachment no rifle: %1", _noWeapon] call axrtest_log};
[_failed isEqualTo [], "every BWSK attachment model shows in the right panel and a click mounts another variant", format ["%1 of %2", _worked, count _keys - count _noWeapon]] call axrtest_check;
