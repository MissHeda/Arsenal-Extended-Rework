/*
 * axr_fnc_searchVariants - ACE's search only looks at the rows of a list, and grouping leaves one row per model: a
 * search for another variant ("Flecktarn", or its class name) found nothing. After ACE has searched, every model
 * without a matching row gets one for its first variant that matches (same rules as fnc_handleSearchbar: name or
 * class, words in order). With "Search overrides filter" the list is first filled again with the mods unticked in the
 * checklist: ACE only takes rows out of what is there. Called every frame by axr_fnc_tick, works only after a search or refill.
 */
private _ars = axr_ars;
private _display = _ars getOrDefault ["display", displayNull];
if (isNull _display || {_ars getOrDefault ["loadouts", false]}) exitWith {};
{
    _x params ["_side", "_idc", "_combo", "_var", "_panel"];
    private _text = missionNamespace getVariable [_var, ""];
    // the contents of a uniform, vest or backpack stand in another list, with the amounts in a third column
    private _table = _side == 1 && {((_ars get "right") get "mode") == "cargo"};
    private _list = _display displayCtrl ([_idc, 15] select _table);
    private _fnc_size = {if (_table) then {(lnbSize _list) select 0} else {lbSize _list}};
    private _fnc_data = {if (_table) then {_list lnbData [_this, 0]} else {_list lbData _this}};
    private _sig = [_text, missionNamespace getVariable [_panel, -1], call _fnc_size, 0 call _fnc_data];
    if (_sig isEqualTo (_ars getOrDefault ["searchSig" + str _side, []])) then {continue};
    _ars set ["searchSig" + str _side, _sig];
    if !(_text isEqualType "" && {_text != ""} && {ctrlShown _list}) then {continue};
    if (_text isNotEqualTo ctrlText (_display displayCtrl ([18, 19] select _side))) then {continue};   // not searched for yet
    if (axr_searchAll && {!isNil "axr_cl_thin"} && {axr_cl_thin select _side}) then {
        _ars set ["searchSig" + str _side, []];   // the variants in the next frame
        [_display, _side] call axr_cl_fnc_refreshSide;
        continue;
    };
    // ACE looks for the weapons of a magazine (left only)
    if (_side == 0 && {isClass (configFile >> "CfgMagazines" >> _text)}) then {continue};

    // the models of this list: [classes, ...]
    private _root = "CfgWeapons";
    private _models = [];
    if (_side == 0) then {
        private _tab = _ars get ("tab" + str (missionNamespace getVariable [_panel, -1]));
        if (isNil "_tab") exitWith {};
        _root = _tab select 0;
        private _source = _tab select 2;
        {
            private _m = [_root, _y, false] call axr_fnc_modelOf;
            if (!isNil "_m") then {
                private _rec = _m select 0;
                _models pushBack ((values (_rec get "byTuple")) select {_x in _source});
            };
        } forEach (_tab select 5);
    } else {
        if !(((_ars get "right") get "mode") in ["att", "cargo"]) exitWith {};
        _root = (_ars get "right") getOrDefault ["root", "CfgWeapons"];
        {_models pushBack (_y select 1)} forEach ((_ars get "right") getOrDefault ["attAllowed", createHashMap]);
    };
    if (_models isEqualTo []) then {continue};

    private _shown = createHashMap;
    for "_i" from 0 to (call _fnc_size) - 1 do {_shown set [_i call _fnc_data, true]};
    private _names = uiNamespace getVariable "axr_nameCache";
    if (isNil "_names") then {
        _names = createHashMap;
        uiNamespace setVariable ["axr_nameCache", _names];
    };
    forceUnicode 0;
    private _pattern = ".*?" + (((_text call ace_common_fnc_escapeRegex) splitString " ") joinString ".*?") + ".*?/io";
    private _add = [];
    {
        private _classes = _x;
        if (_classes findIf {_x in _shown} != -1) then {continue};
        private _hit = _classes findIf {
            private _cls = _x;
            private _name = _names getOrDefaultCall [_root + _cls, {getText (configFile >> _root >> _cls >> "displayName")}, true];
            _name != "" && {_name regexMatch _pattern || {_cls regexMatch _pattern}}
        };
        if (_hit != -1) then {_add pushBack (_classes select _hit)};
    } forEach _models;
    forceUnicode -1;
    if (_add isEqualTo []) then {continue};

    if (_table) then {
        {
            private _cfg = configFile >> _root >> _x;
            private _name = getText (_cfg >> "displayName");
            private _row = _list lnbAddRow ["", _name, "0"];
            _list lnbSetValue [[_row, 2], parseNumber !(_x in ace_arsenal_virtualItemsFlat)];   // 1: carried, not offered: no +
            _list lnbSetData [[_row, 0], _x];
            _list lnbSetPicture [[_row, 0], getText (_cfg >> "picture")];
            _list lnbSetTooltip [[_row, 0], format ["%1\n%2", _name, _x]];
        } forEach _add;
        [_list] call axr_fnc_cargoGrey;
    } else {
        {[_root, _x, _list] call ace_arsenal_fnc_addListBoxItem} forEach _add;
    };
    if (!isNil "axr_cl_fnc_filterPanel" && {!isNil "axr_cl_unchecked"}) then {[_display, _side] call axr_cl_fnc_filterPanel};
    [_side] call axr_fnc_sortNow;
    _sig set [2, call _fnc_size];
    _sig set [3, 0 call _fnc_data];
    _ars set ["decorate", true];
} forEach [
    [0, 13, 16, "ace_arsenal_lastSearchTextLeft", "ace_arsenal_currentLeftPanel"],
    [1, 14, 17, "ace_arsenal_lastSearchTextRight", "ace_arsenal_currentRightPanel"]
];
