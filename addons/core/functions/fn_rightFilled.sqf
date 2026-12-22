/*
 * ace_arsenal_rightPanelFilled (ACE raises it after creating the rows, before amounts, sorting, selecting).
 * Groups the rows of one family into one row:
 *  - weapon attachments (optic, rail, muzzle, bipod of a weapon or binoculars), list 14. The mounted
 *    variant's row always stays: ACE takes an attachment off when its row is missing.
 *  - items in a container (uniform, vest, backpack), list 15: every class with an amount keeps its row.
 * Only classes ACE listed are offered by the buttons (compatibility, whitelist, favourites are ACE's).
 * Arguments: 0: display <DISPLAY>  1: left tab IDC <NUMBER>  2: right tab IDC <NUMBER>
 */
params [["_display", displayNull, [displayNull]], ["_leftIDC", -1, [0]], ["_rightIDC", -1, [0]]];
if (!axr_active) exitWith {};
private _ars = axr_ars;
private _st = _ars get "right";
if (isNil "_st") exitWith {};
private _unit = missionNamespace getVariable ["ace_arsenal_center", objNull];
if (!isNull _unit) then {[_unit] call aceax_gearinfo_fnc_applyTextureOptions};

private _mode = "";
if (_leftIDC in [2002, 2004, 2006, 2020] && {_rightIDC in [22, 24, 26, 28]} && {axr_enableRightPanel}) then {_mode = "att"};
if (_leftIDC in [2010, 2012, 2014] && {_rightIDC in [22, 24, 26, 28, 38]} && {axr_enableContainerGroups}) then {_mode = "cargo"};
private _previousClass = _st getOrDefault ["cls", ""];
if (_mode isNotEqualTo (_st get "mode")) then {["right"] call axr_fnc_uiShow};
_st set ["mode", _mode];
_st set ["gen", (_st get "gen") + 1];
axr_ars deleteAt "firstA2";   // the weak-match cache of the old list (fn_find)
_st set ["attAllowed", createHashMap];
if (_mode == "" || {isNull _unit}) exitWith {};

private _isAtt = _mode == "att";
private _list = _st get (["list15", "list14"] select _isAtt);
if (!isNil {_st get "rec"} && {!((_st get "list") isEqualTo _list)}) then {["right"] call axr_fnc_uiShow};
_st set ["list", _list];
_st set ["orig", _st get (["orig15", "orig14"] select _isAtt)];

private _groups = createHashMap;   // model key -> [record, [[row, class, order], ...]]
private _count = if (_isAtt) then {lbSize _list} else {(lnbSize _list) select 0};
for "_i" from 0 to _count - 1 do {
    private _cls = if (_isAtt) then {_list lbData _i} else {_list lnbData [_i, 0]};
    if (_cls != "") then {
        private _m = ["CfgWeapons", _cls, false] call axr_fnc_modelOf;
        if (!isNil "_m" && {((_m select 0) get "options") isNotEqualTo []}) then {
            ((_groups getOrDefault [(_m select 0) get "key", [_m select 0, []], true]) select 1) pushBack [_i, _cls, _m select 1];
        };
    };
};
if (count _groups == 0) exitWith {};

private _mounted = "";
private _mountedRaw = "";
private _amounts = createHashMap;
if (_isAtt) then {
    private _items = (missionNamespace getVariable ["ace_arsenal_currentItems", []]) param [[18, 20, 19, 21] select ([2002, 2004, 2006, 2020] find _leftIDC), []];
    _mounted = _items param [[26, 24, 22, 28] find _rightIDC, ""];
    if (_mounted isEqualType "" && {_mounted != ""}) then {
        _mountedRaw = _mounted;
        _mounted = _mounted call ace_arsenal_fnc_baseWeapon;
    } else {_mounted = ""};
} else {
    {
        private _lc = toLowerANSI _x;
        _amounts set [_lc, (_amounts getOrDefault [_lc, 0]) + 1];
    } forEach (switch (_leftIDC) do {
        case 2010: {uniformItems _unit};
        case 2012: {vestItems _unit};
        default {backpackItems _unit};
    });
};
private _last = profileNamespace getVariable ["axr_lastVariant", createHashMap];
if !(_last isEqualType createHashMap) then {_last = createHashMap};

private _allowed = createHashMap;
private _delete = [];
{
    _y params ["_rec", "_rows"];
    private _classes = _rows apply {_x select 1};
    private _set = createHashMap;
    {_set set [_x, true]} forEach _classes;
    _allowed set [_x, [_set, _classes]];
    if (count _rows < 2) then {continue};
    private _keep = [];
    if (_isAtt) then {
        if (_mounted != "") then {_keep = _rows select {(_x select 1) == _mounted}};
    } else {
        _keep = _rows select {(toLowerANSI (_x select 1)) in _amounts || {(_x select 1) == _previousClass}};
    };
    if (_keep isEqualTo []) then {
        private _remembered = _last getOrDefault [_x, ""];
        if (axr_rememberVariant && {_remembered isEqualType ""} && {_remembered != ""}) then {
            _keep = _rows select {(_x select 1) == _remembered};
        };
    };
    if (_keep isEqualTo []) then {
        private _best = _rows select 0;
        {if ((_x select 2) < (_best select 2)) then {_best = _x}} forEach _rows;
        _keep = [_best];
    };
    private _keepRows = _keep apply {_x select 0};
    {if !((_x select 0) in _keepRows) then {_delete pushBack (_x select 0)}} forEach _rows;
} forEach _groups;
_delete sort false;
if (_isAtt) then {
    // After a tab switch the list still carries the row index of the last tab (the engine keeps it across ACE's
    // lbClear). After the deletes that index points at another row, ACE's sorting selects it again and the attachment
    // is taken off and put back, or a stray item goes on and off (in-game test 2026-12-19). Then the selection is put
    // on the mounted item's own row (selecting it changes nothing), else on the row ACE selects at the end (its
    // baseWeapon), else ACE's "Empty". On a fresh list (no index, e.g. when the Arsenal opens) nothing is selected:
    // a hidden switch state (CBA accessory switching, scope 1) would be replaced by its baseWeapon class.
    private _stale = lbCurSel _list;
    {_list lbDelete _x} forEach _delete;
    if (_stale >= 0 && {lbSize _list > 0}) then {
        private _target = -1;
        {
            private _want = _x;
            if (_want != "" || {_forEachIndex == 2}) then {
                for "_r" from 0 to (lbSize _list) - 1 do {
                    if ((_list lbData _r) == _want) exitWith {_target = _r};
                };
            };
            if (_target >= 0) exitWith {};
        } forEach [_mountedRaw, _mounted, ""];
        _list lbSetCurSel (_target max 0);
    } else {
        // No selection before the deletes (fresh list): deleting rows leaves a stray index behind (measured: 154 on
        // 25 rows), which ACE's sorting would select ("Empty", then the baseWeapon: the hidden state is lost).
        _list lbSetCurSel -1;
    };
} else {
    {_list lnbDeleteRow _x} forEach _delete;
};
_st set ["attAllowed", _allowed];
