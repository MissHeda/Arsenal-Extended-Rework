// Self-test for the debug console: [] call axr_cl_fnc_selfTest
// Static: vanilla classes (also those ACE / CBA patch or rename) must give "#vanilla", a bwsk class its own mod; the
// two sides' checklists are separate hashmaps (a key set on the left does not appear on the right).
// Live (arsenal open; run it from the debug console of the arsenal): per side the mode, the unchecked count, the
// rows of the visible panel by mod, and rows of mods unchecked on THAT side (allowed only for worn items and
// favourites). A side that filters nothing but shows a single mod is flagged as a hint (ACE shows only the
// attachments / magazines compatible with the selected weapon, so it is not a failure by itself).
// Returns and logs (RPT) [ok <BOOL>, [[class, key, expected], ...], [side report, ...]].
private _cases = [
    ["arifle_MX_F", "#vanilla"], ["arifle_Katiba_F", "#vanilla"], ["hgun_P07_F", "#vanilla"],
    ["launch_NLAW_F", "#vanilla"], ["optic_Hamr", "#vanilla"], ["U_B_CombatUniform_mcam", "#vanilla"],
    ["V_PlateCarrier1_rgr", "#vanilla"], ["H_HelmetB", "#vanilla"], ["B_AssaultPack_mcamo", "#vanilla"],
    ["G_Shades_Black", "#vanilla"], ["NVGoggles", "#vanilla"], ["30Rnd_65x39_caseless_mag", "#vanilla"],
    ["FirstAidKit", "#vanilla"]
];
// one bwsk Gear class: anything but vanilla
private _own = "bwsk_U_Softshell_Fleck_01_A1";
private _rows = [];
private _ok = true;
{
    _x params ["_class", "_want"];
    if (isClass (configFile >> "CfgWeapons" >> _class) || {isClass (configFile >> "CfgVehicles" >> _class)}
        || {isClass (configFile >> "CfgGlasses" >> _class)} || {isClass (configFile >> "CfgMagazines" >> _class)}) then {
        private _key = [_class, ""] call axr_cl_fnc_getModKey;
        _rows pushBack [_class, _key, _want];
        if (_key isNotEqualTo _want) then {_ok = false};
    };
} forEach _cases;
if (isClass (configFile >> "CfgWeapons" >> _own)) then {
    private _key = [_own, ""] call axr_cl_fnc_getModKey;
    _rows pushBack [_own, _key, "not #vanilla"];
    if (!(_key isEqualType "") || {_key in ["", "#vanilla"]}) then {_ok = false};
};
// separate state per side
if (!isNil "axr_cl_unchecked" && {count axr_cl_unchecked == 2}) then {
    private _probe = "#axr_cl_selftest";
    (axr_cl_unchecked select 0) set [_probe, true];
    if (_probe in (axr_cl_unchecked select 1)) then {_ok = false; _rows pushBack ["unchecked", "shared hashmap", "separate"]};
    (axr_cl_unchecked select 0) deleteAt _probe;
};

// live: both panels
private _report = [];
private _display = uiNamespace getVariable ["axr_cl_display", displayNull];
if (!isNull _display) then {
    private _leftIDC = missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1];
    private _kind = switch (_leftIDC) do {case 2033: {"face"}; case 2035: {"voice"}; case 2037: {"insignia"}; default {""}};
    private _rightCtrl = if (_leftIDC in [2010, 2012, 2014]) then {_display displayCtrl 15} else {_display displayCtrl 14};
    // independence: filtering one side must not change the other panel; an inactive side must not delete anything
    // (filterPanel only deletes rows, so running it again on the filled panels is safe)
    private _fnc_rows = {
        params ["_c"];
        if !(ctrlShown _c) exitWith {-1};
        if (ctrlType _c == 102) then {(lnbSize _c) select 0} else {lbSize _c}
    };
    private _left = _display displayCtrl 13;
    private _before = [[_left] call _fnc_rows, [_rightCtrl] call _fnc_rows];
    [_display, 0] call axr_cl_fnc_filterPanel;
    private _after0 = [[_left] call _fnc_rows, [_rightCtrl] call _fnc_rows];
    if ((_after0 select 1) != (_before select 1)) then {
        _ok = false; _rows pushBack ["filterPanel 0", format ["right rows %1 -> %2", _before select 1, _after0 select 1], "unchanged"];
    };
    [_display, 1] call axr_cl_fnc_filterPanel;
    private _after1 = [[_left] call _fnc_rows, [_rightCtrl] call _fnc_rows];
    if ((_after1 select 0) != (_after0 select 0)) then {
        _ok = false; _rows pushBack ["filterPanel 1", format ["left rows %1 -> %2", _after0 select 0, _after1 select 0], "unchanged"];
    };
    if (!([1] call axr_cl_fnc_isActive) && {(_after1 select 1) != (_after0 select 1)}) then {
        _ok = false; _rows pushBack ["filterPanel 1 inactive", format ["right rows %1 -> %2", _after0 select 1, _after1 select 1], "unchanged"];
    };
    if (!([0] call axr_cl_fnc_isActive) && {(_after0 select 0) != (_before select 0)}) then {
        _ok = false; _rows pushBack ["filterPanel 0 inactive", format ["left rows %1 -> %2", _before select 0, _after0 select 0], "unchanged"];
    };
    // the right sort combo must agree with the mode the filter uses
    private _combo = _display displayCtrl 17;
    if (ctrlShown _combo && {lbCurSel _combo >= 0}) then {
        private _isOwn = (_combo lbText (lbCurSel _combo)) == axr_cl_sortName;
        if (_isOwn != ([1] call axr_cl_fnc_isActive)) then {
            _ok = false; _rows pushBack ["right mode", format ["combo '%1' vs isActive %2", _combo lbText (lbCurSel _combo), [1] call axr_cl_fnc_isActive], "same"];
        };
    };
    {
        private _side = _forEachIndex;
        private _ctrl = _x;
        private _classes = [];
        if (ctrlShown _ctrl) then {
            if (ctrlType _ctrl == 102) then {
                for "_i" from 0 to ((lnbSize _ctrl) select 0) - 1 do {_classes pushBack (_ctrl lnbData [_i, 0])};
            } else {
                for "_i" from 0 to (lbSize _ctrl) - 1 do {
                    if ((_ctrl lbValue _i) != -1) then {_classes pushBack (_ctrl lbData _i)};
                };
            };
        };
        _classes = _classes select {_x != ""};
        private _k = ["", _kind] select (_side == 0);
        private _keys = _classes apply {[_x, _k] call axr_cl_fnc_getModKey};
        private _active = [_side] call axr_cl_fnc_isActive;
        private _mine = axr_cl_unchecked select _side;
        private _other = axr_cl_unchecked select (1 - _side);
        private _shownUnchecked = {_x in _mine} count _keys;
        private _byMod = createHashMap;
        {_byMod set [_x, (_byMod getOrDefault [_x, 0]) + 1]} forEach _keys;
        // hint only: a side that filters nothing but shows a single mod while the other side unchecks mods.
        // Can be right (ACE lists only compatible attachments / magazines of the selected weapon), so no failure.
        private _hint = !(_active && {count _mine > 0}) && {count _other > 0} && {count _byMod == 1};
        if (_active && {_shownUnchecked > 0}) then {
            // worn items and favourites are kept on purpose: only a hint
            _report pushBack format ["side %1: %2 row(s) of unchecked mods shown (worn / favourite?)", _side, _shownUnchecked];
        };
        _report pushBack format ["side %1: %2, %3 unchecked, %4 rows, mods %5%6", _side,
            ["sort not checklist", "checklist"] select _active, count _mine, count _keys, _byMod toArray false,
            ["", " - only one mod although this side filters nothing: check the left item / right tab (compatibility?)"] select _hint];
    } forEach [_display displayCtrl 13, _rightCtrl];
};

diag_log text format ["[axr_cl] selfTest %1: %2; panels: %3", ["FAILED", "ok"] select _ok, _rows, _report];
systemChat format ["[axr_cl] selfTest %1; %2", ["FAILED", "ok"] select _ok, _report];
[_ok, _rows, _report]
