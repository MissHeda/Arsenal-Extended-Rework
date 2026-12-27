// Phase audit: the findings of the code audit 2026-12-22, also run against the build before (-Build) as counter-check.
// 1 the checklist's row filter keeps the mounted attachment, 2 a model without options does not swallow its classes,
// 3 a machine without interface answers a name from the config, and builds the lookup index only for a lookup that needs it.
private _optic = call axrtest_optic;
private _rifle = ["bwsk_mcc_HK416A8_556_11_BLK_HK", "arifle_MX_F"] select {isClass (configFile >> "CfgWeapons" >> _x)} select 0;
removeAllWeapons player;
removeHeadgear player;
player addHeadgear "H_HelmetB";
player addWeapon _rifle;
player addPrimaryWeaponItem _optic;
call axrtest_open;
private _d = call axrtest_display;
private _l14 = _d displayCtrl 14;
private _fnc_fill = {
    params ["_idc"];
    isNil {[_d, _d displayCtrl _idc] call ace_arsenal_fnc_fillRightPanel};
    sleep 0.7;
};
[22] call _fnc_fill;

// 1: the optic's own mod unchecked on the right; every row but the mounted one of that mod goes
private _before = primaryWeaponItems player;
private _rows = lbSize _l14;
axrtest_changes = [];
// the checklist keeps ACE's own reselects (the mounted class, or "" on an empty tab), nothing foreign may be mounted
private _eh = ["ace_arsenal_weaponItemChanged", {axrtest_changes pushBack (_this select [1, 2])}] call CBA_fnc_addEventHandler;
private _sort = ace_arsenal_lastSortRight;
private _unchecked = axr_cl_unchecked select 1;
axr_cl_unchecked set [1, createHashMapFromArray [[[_optic, ""] call axr_cl_fnc_getModKey, true]]];
{
    ace_arsenal_lastSortRight = axr_cl_sortName;
    [_x] call _fnc_fill;
    if (_x == 22) then {
        format ["audit checklist: active %1, rows %2 -> %3, selected '%4', items %5, changes %6", [1] call axr_cl_fnc_isActive, _rows, lbSize _l14,
            _l14 lbData (lbCurSel _l14), primaryWeaponItems player, axrtest_changes] call axrtest_log;
    };
} forEach [22, 24, 22, 26, 22];
[lbSize _l14 < _rows, "checklist: rows of the unchecked mod are gone", format ["%1 -> %2", _rows, lbSize _l14]] call axrtest_check;
[(primaryWeaponItems player) isEqualTo _before, "checklist: attachments unchanged", str [_before, primaryWeaponItems player]] call axrtest_check;
[axrtest_changes findIf {!((_x select 0) in _before) || {(_x select 0) == "" && {(_x select 1) == 2}}} == -1, "checklist: no foreign attachment mounted, the optic never taken off", str axrtest_changes] call axrtest_check;
["ace_arsenal_weaponItemChanged", _eh] call CBA_fnc_removeEventHandler;
axr_cl_unchecked set [1, _unchecked];
ace_arsenal_lastSortRight = _sort;

// 2: right, then left
[22] call _fnc_fill;
private _recO = (["CfgWeapons", _optic] call axr_fnc_modelOf) select 0;
private _opts = _recO get "options";
_rows = lbSize _l14;
_recO set ["options", []];
[22] call _fnc_fill;
[lbSize _l14 > _rows, "attachments of a model without options keep their rows", format ["%1 -> %2", _rows, lbSize _l14]] call axrtest_check;
_recO set ["options", _opts];
[22] call _fnc_fill;
[lbSize _l14 == _rows, "with options they are one row again", str lbSize _l14] call axrtest_check;
call axrtest_close;

private _recH = (["CfgWeapons", "H_HelmetB"] call axr_fnc_modelOf) select 0;
private _key = _recH get "key";
private _stamp = axr_cacheStamp;
private _helmets = {
    private _n = 0;
    private _list = (call axrtest_display) displayCtrl 13;
    isNil {[call axrtest_display, (call axrtest_display) displayCtrl 2008] call ace_arsenal_fnc_fillLeftPanel};
    sleep 0.7;
    for "_i" from 0 to (lbSize _list) - 1 do {
        private _m = ["CfgWeapons", _list lbData _i] call axr_fnc_modelOf;
        if (!isNil "_m" && {((_m select 0) get "key") == _key}) then {_n = _n + 1};
    };
    _n
};
call axrtest_open;
private _one = call _helmets;
call axrtest_close;
_opts = _recH get "options";
_recH set ["options", []];
axr_cacheStamp = "audit";
call axrtest_open;
private _all = call _helmets;
call axrtest_close;
_recH set ["options", _opts];
axr_cacheStamp = _stamp;
[_one == 1 && {_all > 1}, "helmets of a model without options keep their rows", format ["%1 -> %2", _one, _all]] call axrtest_check;

// 3: as on a dedicated server: empty maps, then a lookup of another mod
private _name = ["CfgWeapons", "H_HelmetB"] call aceax_gearinfo_fnc_getConfigModel;
if (!isNil "axr_indexLazy") then {
    axr_models = createHashMap;
    axr_classSeq = createHashMap;
    axr_seqRec = [];
    axr_seqKey = [];
    axr_indexLazy = true;
    private _again = ["CfgWeapons", "H_HelmetB"] call aceax_gearinfo_fnc_getConfigModel;
    [_again == _name && {_name != ""} && {count axr_models == 0} && {axr_indexLazy}, "without interface: a model's name comes without an index", format ["%1, %2 models", _again, count axr_models]] call axrtest_check;
    private _m = ["CfgWeapons", "H_HelmetB"] call axr_fnc_modelOf;
    [!isNil "_m" && {((_m select 0) get "name") == _name} && {count axr_models > 0} && {!axr_indexLazy}, "without interface: a lookup that needs the index loads it", str count axr_models] call axrtest_check;
};
