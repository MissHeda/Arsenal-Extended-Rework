/*
 * axr_fnc_searchVariants - ACE's search only looks at the rows of a list, and grouping leaves one row per model: a
 * search for another variant ("Flecktarn", or its class name) found nothing. After ACE has searched, every model
 * without a matching row gets one for its first variant that matches (same rules as fnc_handleSearchbar: name or
 * class, words in order). Called every frame by axr_fnc_tick, works only after a search or refill.
 */
private _ars = axr_ars;
private _display = _ars getOrDefault ["display", displayNull];
if (isNull _display || {!axr_enableArsenal} || {_ars getOrDefault ["loadouts", false]}) exitWith {};
{
    _x params ["_side", "_idc", "_combo", "_var", "_panel"];
    private _text = missionNamespace getVariable [_var, ""];
    private _list = _display displayCtrl _idc;
    private _sig = [_text, missionNamespace getVariable [_panel, -1], lbSize _list, _list lbData 0];
    if (_sig isEqualTo (_ars getOrDefault ["searchSig" + str _side, []])) then {continue};
    _ars set ["searchSig" + str _side, _sig];
    if !(_text isEqualType "" && {_text != ""} && {ctrlShown _list}) then {continue};
    // the text in the bar was not searched for yet, or ACE looks for the weapons of a magazine
    if (_text isNotEqualTo ctrlText (_display displayCtrl ([18, 19] select _side)) || {isClass (configFile >> "CfgMagazines" >> _text)}) then {continue};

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
        if (((_ars get "right") get "mode") != "att") exitWith {};
        {_models pushBack (_y select 1)} forEach ((_ars get "right") getOrDefault ["attAllowed", createHashMap]);
    };
    if (_models isEqualTo []) then {continue};

    private _shown = createHashMap;
    for "_i" from 0 to (lbSize _list) - 1 do {_shown set [_list lbData _i, true]};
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

    {[_root, _x, _list] call ace_arsenal_fnc_addListBoxItem} forEach _add;
    if (!isNil "axr_cl_fnc_filterPanel" && {!isNil "axr_cl_unchecked"}) then {[_display, _side] call axr_cl_fnc_filterPanel};
    [_display displayCtrl _combo] call ace_arsenal_fnc_sortPanel;
    _sig set [2, lbSize _list];
    _sig set [3, _list lbData 0];
    _ars set ["decorate", true];
} forEach [
    [0, 13, 16, "ace_arsenal_lastSearchTextLeft", "ace_arsenal_currentLeftPanel"],
    [1, 14, 17, "ace_arsenal_lastSearchTextRight", "ace_arsenal_currentRightPanel"]
];
