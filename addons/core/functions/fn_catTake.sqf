/*
 * axr_fnc_catTake - takes an item of the catalogue.
 *  - left list, attachments and magazines of a weapon: selects the class through ACE, as a click on its row. A variant
 *    without a row of its own takes over the row of its model first, as in axr_fnc_uiPick. What is worn already stays
 *    untouched, an attachment in a hidden switch state (CBA accessory switching) too.
 *  - contents of a uniform, vest or backpack: ACE's + and - button, one piece, five from an amount of 5 on. "Greyed"
 *    and "amount" of its entry in the array axr_fnc_catRead returned last are brought up to date at once, "greyed" of the
 *    others by axr_fnc_catGrey in the next frame. A variant without a row gets one: read the entries again then.
 * Arguments: 0: side <STRING> "left" / "right"  1: class <STRING> ("" = take off)  2: amount <NUMBER> (contents only)
 * Return: whether it is on / the amount changed <BOOL>
 */
params [["_side", "left", [""]], ["_class", "", [""]], ["_amount", 1, [0]]];
private _ars = axr_ars;
private _display = _ars getOrDefault ["display", displayNull];
private _unit = missionNamespace getVariable ["ace_arsenal_center", objNull];
if (isNull _display || {isNull _unit}) exitWith {false};
private _isRight = _side == "right";
private _left = missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1];
private _table = _isRight && {_left in [2010, 2012, 2014]};
private _st = _ars get (["left", "right"] select _isRight);
if (isNil "_st") exitWith {false};
([_side, _class] call axr_fnc_catRow) params ["_row", "_exact"];
if (_row < 0) exitWith {false};
private _list = _display displayCtrl (if (_table) then {15} else {[13, 14] select _isRight});

// a variant: its record, its name and picture; only what this Arsenal offers
private _rec = createHashMap;
private _root = "";
private _name = "";
private _picture = "";
private _offered = true;
if (!_exact) then {
    private _tab = _ars getOrDefault ["tab" + str _left, []];
    _root = if (_isRight) then {_st getOrDefault ["root", "CfgWeapons"]} else {_tab select 0};
    private _cfg = configFile >> _root >> _class;
    _offered = isClass _cfg;
    if (!_offered) exitWith {};
    _class = configName _cfg;
    _name = getText (_cfg >> "displayName");
    _picture = getText (_cfg >> "picture");
    _rec = ([_root, _class] call axr_fnc_modelOf) select 0;
    _offered = if (_isRight) then {
        _class in (((_st getOrDefault ["attAllowed", axr_emptyMap]) getOrDefault [_rec get "key", [axr_emptyMap]]) select 0)
    } else {
        !(_class in (_tab select 3)) || {_class in (_tab select 2)}   // same rule as axr_fnc_find
    };
};
if (!_offered) exitWith {false};
private _fnc_variant = {
    _st set ["sig", ""];
    _ars set ["decorate", true];
    ["axr_variantChanged", [_unit, _root, _rec get "name", _class, _this]] call CBA_fnc_localEvent;
};
private _fnc_rewrite = {
    _list lbSetData [_row, _class];
    _list lbSetText [_row, _name];
    _list lbSetTooltip [_row, format ["%1\n%2", _name, _class]];
    _list lbSetPicture [_row, _picture];
};

// ----- contents -----
if (_table) exitWith {
    if (_amount == 0) exitWith {false};
    private _add = _amount > 0;
    private _fnc_count = {
        private _items = switch (_left) do {
            case 2010: {uniformItems _unit};
            case 2012: {vestItems _unit};
            default {backpackItems _unit};
        };
        {_x == _class} count _items
    };
    private _before = call _fnc_count;
    if (!_add && {_before == 0}) exitWith {false};
    private _container = switch (_left) do {
        case 2010: {uniformContainer _unit};
        case 2012: {vestContainer _unit};
        default {backpackContainer _unit};
    };
    if (_add && {!(_container canAdd _class)}) exitWith {false};
    private _fnc_load = {
        switch (_left) do {
            case 2010: {loadUniform _unit};
            case 2012: {loadVest _unit};
            default {loadBackpack _unit};
        }
    };
    private _load = call _fnc_load;
    if (!_exact) then {
        // a row with an amount keeps its class, the variant gets one of its own
        if (parseNumber (_list lnbText [_row, 2]) > 0) then {
            _row = _list lnbAddRow ["", _name, "0"];
        };
        _list lnbSetText [[_row, 1], _name];
        _list lnbSetData [[_row, 0], _class];
        // 1: carried, but not offered by this Arsenal; ACE adds none of it. Goes with the class, not with the row
        _list lnbSetValue [[_row, 2], parseNumber !(_class in ace_arsenal_virtualItemsFlat)];
        _list lnbSetPicture [[_row, 0], _picture];
        _list lnbSetTooltip [[_row, 0], format ["%1\n%2", _name, _class]];
    };
    if (lnbCurSelRow _list != _row) then {_list lnbSetCurSelRow _row};
    // Shift is noted by the Arsenal's own display, which gets no keys below the catalogue
    private _shift = missionNamespace getVariable ["ace_arsenal_shiftState", false];
    ace_arsenal_shiftState = abs _amount >= 5;
    [_display, [-1, 1] select _add] call ace_arsenal_fnc_buttonCargo;
    ace_arsenal_shiftState = _shift;
    if (!_exact) then {"container" call _fnc_variant};

    private _data = _ars get "catDataright";
    if (!isNil "_data") then {
        private _places = _data get "places";   // class -> index
        if (isNil "_places") then {
            _places = createHashMap;
            {_places set [_x select 0, _forEachIndex]} forEach (_data get "entries");
            _data set ["places", _places];
        };
        private _at = _places getOrDefault [_class, -1];
        if (_at >= 0) then {
            private _entry = (_data get "entries") select _at;
            _entry set [8, !(_container canAdd _class)];
            _entry set [9, parseNumber (_list lnbText [_row, 2])];
        };
        if ((call _fnc_load) != _load) then {_data set ["grey", true]};
    };
    private _after = call _fnc_count;
    [_after < _before, _after > _before] select _add
};

// ----- attachments and magazines of a weapon -----
if (_isRight) exitWith {
    private _weapon = [2002, 2006, 2004, 2020] find _left;
    private _slot = [26, 24, 22, 28, 3002, 3004] find (missionNamespace getVariable ["ace_arsenal_currentRightPanel", -1]);
    if (_weapon < 0 || {_slot < 0}) exitWith {false};
    // from the unit: ACE's own note can hold the base class
    private _fnc_mounted = {
        private _entry = (getUnitLoadout _unit) select ([0, 1, 2, 8] select _weapon);
        private _item = _entry param [[1, 2, 3, 6, 4, 5] select _slot, ""];
        if (_item isEqualType []) then {_item param [0, ""]} else {_item}
    };
    private _mounted = call _fnc_mounted;
    if (_mounted == _class) exitWith {true};
    private _same = false;
    if (_class != "" && {_mounted != ""} && {_slot < 4} && {(_mounted call ace_arsenal_fnc_baseWeapon) == _class}) then {
        // the base class of what is mounted: a hidden state of it stays, a variant ACE lists itself is another item
        private _m = ["CfgWeapons", _mounted] call axr_fnc_modelOf;
        private _set = if (isNil "_m") then {axr_emptyMap} else {
            ((_st getOrDefault ["attAllowed", axr_emptyMap]) getOrDefault [(_m select 0) get "key", [axr_emptyMap]]) select 0
        };
        _same = !(_mounted in _set) && {!((["right", _mounted] call axr_fnc_catRow) select 1)};
    };
    if (_same) exitWith {true};
    // ACE takes off what it has noted, and does nothing for a class it has noted already: what is really mounted
    if (_slot < 4) then {(ace_arsenal_currentItems select (18 + _weapon)) set [_slot, _mounted]};
    if (!_exact) then {call _fnc_rewrite};
    if (lbCurSel _list != _row) then {_list lbSetCurSel _row};
    // the row was selected before: no event
    if ((call _fnc_mounted) != _class) then {[_list, _row] call ace_arsenal_fnc_onSelChangedRight};
    if (!_exact) then {"attachment" call _fnc_variant};
    (call _fnc_mounted) == _class
};

// ----- left list -----
// weapons and binoculars: ACE's note as it is. axr_fnc_catCurrent gives the base class there, a variant would never match
private _fnc_on = {
    if (_left in [2002, 2004, 2006, 2020]) then {
        ace_arsenal_currentItems param [ace_arsenal_idxMap getOrDefault [_left, -1], ""]
    } else {["left", true] call axr_fnc_catCurrent}
};
if ((call _fnc_on) == _class) exitWith {true};
if (!_exact) then {
    private _previous = _list lbData _row;
    private _tab = _ars get ("tab" + str _left);
    (_tab select 4) deleteAt _previous;
    (_tab select 4) set [_class, nil];
    (_tab select 5) set [_rec get "key", _class];
    call _fnc_rewrite;
};
if (lbCurSel _list != _row) then {_list lbSetCurSel _row};
if ((call _fnc_on) != _class) then {[_list, _row] call ace_arsenal_fnc_onSelChangedLeft};
if (!_exact) then {"left" call _fnc_variant};
(call _fnc_on) == _class
