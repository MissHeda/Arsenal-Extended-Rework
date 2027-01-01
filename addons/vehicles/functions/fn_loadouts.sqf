/*
 * axr_veh_fnc_loadouts - loadouts of vehicles and their window, as ACE's for soldiers: own ones (profile), default ones (mission), public ones (everybody).
 * A loadout is paint, parts, pylons, inventory and the crew with what it wears. Put on, nobody is sent away: who sits there gets the clothes of that seat.
 * Empty seats are manned too, but in multiplayer only for Zeus, who may place units anyway. Loadouts of before 2026-12-30 have no crew.
 * - own: profile, "axr_veh_saved": [[name, [[key, value], ...]], ...]
 * - default: "axr_veh_defaults" on every machine, same form; the editor keeps them in the mission. The editor and Zeus may change them.
 * - public: one variable for each player, "axr_veh_public_<UID>": [player's name, [[name, data], ...]]. Only its player writes it (and Zeus, to withdraw
 *   one), so two players who share at the same time do not undo each other. Who joins later gets them too.
 * Arguments: 0: what <STRING> "open", "closed", "tab" (1: 0 own, 1 default, 2 public), "fill", "select", "save", "rename", "load", "share", "delete",
 *               "wear" (1: record <HASHMAP>: onto the vehicle), "take" (1: record <HASHMAP>: all of it, import)
 */
params ["_what", "_arg"];
if (isNil "axr_veh_s") exitWith {};
private _s = axr_veh_s;
private _window = _s getOrDefault ["loadoutsDisplay", displayNull];
private _tab = _s getOrDefault ["loadoutsTab", 0];
private _mayDefault = is3DEN || {[] call ace_common_fnc_hasZeusAccess};
private _fnc_valid = {
    if (isNil "_this" || {!(_this isEqualType [])}) exitWith {[]};
    _this select {!isNil "_x" && {_x isEqualType []} && {_x isEqualTypeArray ["", []]}}
};
private _fnc_name = {_this apply {_x select 0}};

// ----- where they are -----
private _stored = (profileNamespace getVariable ["axr_veh_saved", []]) call _fnc_valid;
private _defaults = (if (is3DEN) then {"axr_veh_dummy" get3DENMissionAttribute "axr_veh_defaults"} else {missionNamespace getVariable ["axr_veh_defaults", []]}) call _fnc_valid;
private _uid = getPlayerUID player;
private _mine = toLower ("axr_veh_public_" + ([_uid, profileName] select (_uid == "")));
private _fnc_public = {   // of one player: [name, loadouts]
    private _var = missionNamespace getVariable [_this, []];
    if (_var isEqualType [] && {_var isEqualTypeArray ["", []]}) then {[_var select 0, (_var select 1) call _fnc_valid]} else {["", []]}
};
private _fnc_tell = {["axr_veh_public", []] call CBA_fnc_globalEvent};
private _fnc_publish = {   // these names out of the own ones
    params ["_names"];
    missionNamespace setVariable [_mine, [profileName, _stored select {(_x select 0) in _names}], true];
    call _fnc_tell;
};
private _fnc_keep = {
    private _names = ((_mine call _fnc_public) select 1) call _fnc_name;
    profileNamespace setVariable ["axr_veh_saved", _stored];
    saveProfileNamespace;
    // what is public changes with it
    if (_names isNotEqualTo []) then {[_names] call _fnc_publish};
};
private _fnc_keepDefaults = {
    if (is3DEN) then {
        set3DENMissionAttributes [["axr_veh_dummy", "axr_veh_defaults", _defaults]];
    } else {
        axr_veh_defaults = _defaults;
        publicVariable "axr_veh_defaults";
        call _fnc_tell;
    };
};
private _fnc_put = {   // into a list, over the one with that name
    params ["_list", "_title", "_data"];
    private _i = _list findIf {(_x select 0) == _title};
    if (_i < 0) then {_list pushBack [_title, +_data]} else {_list set [_i, [_title, +_data]]};
};
private _fnc_now = {
    private _record = +(_s get "record");
    // who wears what the class comes with: written down too, the loadout may meet somebody else in that seat
    private _gear = _record getOrDefault ["gear", []];
    _record set ["gear", (_record get "crew") apply {
        private _loadout = ["get", _gear, _x select [1, 3]] call axr_veh_fnc_gear;
        [_x select [1, 3], if (_loadout isEqualTo []) then {getUnitLoadout (_x select 0)} else {_loadout}]
    } select {["valid", _x select 1] call axr_veh_fnc_gear}];
    ["class", "paint", "textures", "parts", "pylons", "crew", "gear", "cargo"] apply {[_x, _record getOrDefault [_x, []]]}
};

// may the vehicle become this class? Return: key of a text, "" yes
private _fnc_may = {
    params ["_class"];
    private _start = (_s get "start") getOrDefault ["class", ""];
    switch (true) do {
        case (_class == _start): {""};
        case (!([_class, _s get "filter"] call axr_veh_fnc_allowed)): {"STR_axr_veh_not_allowed"};
        case ((_s get "mode") == "mission"): {""};
        default {[_s get "target", _class] call axr_veh_fnc_loaded};
    }
};

// ----- the window -----
private _list = _window displayCtrl 1;
private _name = if (isNull _window) then {""} else {trim ctrlText (_window displayCtrl 3)};
// the marked one: [name, data, player, variable of the player, public]
private _entry = [];
if (!isNull _window && {lnbCurSelRow _list >= 0}) then {_entry = (_s getOrDefault ["loadoutsRows", []]) param [_list lnbValue [lnbCurSelRow _list, 0], []]};
private _fnc_say = {[format ["%1 %2", localize (_this select 0), _this select 1]] call axr_veh_fnc_message};
private _fnc_fill = {["loadouts", ["fill"]] call axr_veh_fnc_later};
private _fnc_buttons = {
    private _some = _entry isNotEqualTo [];
    private _own = _some && {_tab == 0 || {_tab == 1 && {_mayDefault}} || {_tab == 2 && {_mayDefault || {(_entry select 3) == _mine}}}};
    {
        _x params ["_idc", "_on"];
        (_window displayCtrl _idc) ctrlEnable _on;
    } forEach [
        [4, _tab == 0 || {_tab == 1 && {_mayDefault}} || {_some}],
        [7, _own && {_tab != 2}],
        [5, _some],
        [8, (_s get "sharing") && {_own} && {_tab != 1}],
        [6, _own && {_tab != 2}]
    ];
    (_window displayCtrl 8) ctrlSetText localize (["STR_ace_arsenal_buttonSharePrivateText", "STR_ace_arsenal_buttonSharePublicText"] select (_some && {_entry select 4}));
    // not the one in the picture but the marked one, into the own ones
    private _copies = _tab == 2 || {_tab == 1 && {!_mayDefault}};
    (_window displayCtrl 4) ctrlSetTooltip localize (["STR_axr_veh_loadout_save_tip", "STR_axr_veh_loadout_copy_tip"] select _copies);
};

switch (_what) do {
    case "open": {
        if (!isNull _window) exitWith {};
        _window = (_s get "display") createDisplay "axr_veh_loadoutsDisplay";
        if (isNull _window) exitWith {};
        _s set ["loadoutsDisplay", _window];
        _s set ["sharing", isMultiplayer && {missionNamespace getVariable ["ace_arsenal_allowSharedLoadouts", true]}];
        (_window displayCtrl 1) ctrlSetFontHeight ((missionNamespace getVariable ["ace_arsenal_fontHeight", 4.5]) * pixelH * pixelGridNoUIScale * 0.25);
        // the vehicle is seen beside it
        _s set ["loadoutsHid", !(_s get "hidden")];
        if !(_s get "hidden") then {call axr_veh_fnc_hide};
        ["tab", 0] call axr_veh_fnc_loadouts;
        (_window displayCtrl 3) ctrlSetText (([_s get "record" get "class"] call axr_veh_fnc_info) get "name");
        ctrlSetFocus (_window displayCtrl 3);
    };
    case "closed": {
        _s set ["loadoutsDisplay", displayNull];
        if ((_s getOrDefault ["loadoutsHid", false]) && {_s get "hidden"}) then {call axr_veh_fnc_hide};
    };
    case "tab": {
        _s set ["loadoutsTab", _arg];
        _s deleteAt "loadoutsNamed";
        {
            _x params ["_text", "_can"];
            private _on = _arg == _forEachIndex;
            private _button = _window displayCtrl (20 + _forEachIndex);
            _button ctrlEnable _can;
            _button ctrlSetTextColor ([[1, 1, 1, 1], [0, 0, 0, 1]] select _on);
            (_window displayCtrl (30 + _forEachIndex)) ctrlSetBackgroundColor ([[0, 0, 0, 0.7], [1, 1, 1, 0.7]] select _on);
            if (_on) then {(_window displayCtrl 10) ctrlSetText localize _text};
        } forEach [
            ["STR_ace_arsenal_tabMyLoadoutsText", true],
            ["STR_ace_arsenal_tabDefaultLoadoutsText", missionNamespace getVariable ["ace_arsenal_allowDefaultLoadouts", true]],
            ["STR_ace_arsenal_tabSharedLoadoutsText", _s get "sharing"]
        ];
        // as ACE: nothing can be public here, the names begin at the edge. Who shares it stands only in the public list
        private _mark = [0, 0.05] select (_arg == 0 && {_s get "sharing"});
        _list lnbSetColumnsPos [0, _mark, 0.4, 0.52, [1, 0.78] select (_arg == 2)];
        _list lnbSetCurSelRow -1;
        ["fill"] call axr_veh_fnc_loadouts;
    };
    case "fill": {
        if (isNull _window) exitWith {};
        private _shared = ((_mine call _fnc_public) select 1) call _fnc_name;
        private _all = switch (_tab) do {
            case 0: {_stored apply {[_x select 0, _x select 1, "", "", (_x select 0) in _shared]}};
            case 1: {_defaults apply {[_x select 0, _x select 1, "", "", false]}};
            default {
                private _found = [];
                {
                    private _var = toLower _x;
                    if (_var select [0, 15] == "axr_veh_public_") then {
                        (_var call _fnc_public) params ["_player", "_loadouts"];
                        {_found pushBack [_x select 0, _x select 1, _player, _var, true]} forEach _loadouts;
                    };
                } forEach allVariables missionNamespace;
                _found
            };
        };
        private _index = (call axr_veh_fnc_index) get "row";
        private _families = (call axr_veh_fnc_index) get "familyOf";
        private _row = _families get ((_index getOrDefault [toLowerANSI (_s get "record" get "class"), [""]]) select 0);
        private _search = toLower trim ctrlText (_window displayCtrl 12);
        private _rows = [];
        {
            _x params ["_title", "_data", "_player"];
            private _record = [_data] call axr_veh_fnc_check;
            private _class = _record getOrDefault ["class", ""];
            private _info = if (_class == "") then {createHashMapFromArray [["name", localize "STR_axr_veh_missing"], ["picture", ""]]} else {[_class] call axr_veh_fnc_info};
            // those of this vehicle first
            private _fits = _class != "" && {(_families get ((_index get toLowerANSI _class) select 0)) isEqualTo _row};
            if (_search == "" || {_search in toLower _title} || {_search in toLower (_info get "name")} || {_search in toLower _player}) then {
                _rows pushBack [[1, 0] select _fits, [_title] call axr_fnc_sortName, toLower _player, _forEachIndex, _info get "name", _info get "picture", _class == ""];
            };
        } forEach _all;
        _rows sort true;
        _s set ["loadoutsRows", _all];
        lnbClear _list;
        // the marked one stays marked, a loadout just saved or renamed gets it
        (_s getOrDefault ["loadoutsMark", _entry select [0, 1]]) params [["_marked", ""]];
        _s deleteAt "loadoutsMark";
        private _markedOf = _entry param [3, ""];
        private _mark = -1;
        {
            _x params ["_other", "", "", "_n", "_vehicle", "_picture", "_missing"];
            (_all select _n) params ["_title", "", "_player", "_var", "_public"];
            private _i = _list lnbAddRow ["", _title, "", _vehicle, _player];
            _list lnbSetValue [[_i, 0], _n];
            _list lnbSetPicture [[_i, 0], ["\z\ace\addons\arsenal\data\iconPublicBlank.paa", "\z\ace\addons\arsenal\data\iconPublic.paa"] select _public];
            _list lnbSetPicture [[_i, 2], _picture];
            if (_missing || {_other == 1}) then {{_list lnbSetColor [[_i, _x], [1, 1, 1, [0.7, 0.35] select _missing]]} forEach [1, 3, 4]};
            if (_title == _marked && {_tab != 2 || {_var == _markedOf}}) then {_mark = _i};
        } forEach _rows;
        _list lnbSetCurSelRow _mark;
        if (_mark < 0) then {
            _entry = [];
            call _fnc_buttons;
        };
    };
    case "select": {
        // only when another one is marked: a refill marks the same one again and must not overwrite a name that is being typed
        private _which = [_tab] + (_entry select [0, 1]) + (_entry select [3, 1]);
        if (_entry isNotEqualTo [] && {_which isNotEqualTo (_s getOrDefault ["loadoutsNamed", []])}) then {(_window displayCtrl 3) ctrlSetText (_entry select 0)};
        if (_entry isNotEqualTo []) then {_s set ["loadoutsNamed", _which]};
        call _fnc_buttons;
    };
    case "save": {
        if (_name == "") exitWith {[localize "STR_ace_arsenal_saveEmptyNameBox"] call axr_veh_fnc_message};
        switch (true) do {
            case (_tab == 0): {
                [_stored, _name, call _fnc_now] call _fnc_put;
                call _fnc_keep;
            };
            case (_tab == 1 && {_mayDefault}): {
                [_defaults, _name, call _fnc_now] call _fnc_put;
                call _fnc_keepDefaults;
            };
            case (_entry isNotEqualTo []): {
                [_stored, _name, _entry select 1] call _fnc_put;
                call _fnc_keep;
            };
        };
        if (_tab == 0 || {_tab == 1 && {_mayDefault}}) then {_s set ["loadoutsMark", [_name]]};
        ["STR_ace_arsenal_loadoutSaved", _name] call _fnc_say;
        call _fnc_fill;
    };
    case "rename": {
        if (_entry isEqualTo [] || {_name == ""} || {_name isEqualTo (_entry select 0)} || {_tab == 2}) exitWith {};
        private _from = _entry select 0;
        private _in = [_stored, _defaults] select _tab;
        // another one has the name
        if (_in findIf {(_x select 0) == _name && {(_x select 0) != _from}} >= 0) exitWith {[localize "STR_axr_veh_loadout_name_used"] call axr_veh_fnc_message};
        private _i = _in findIf {(_x select 0) == _from};
        if (_i < 0) exitWith {};
        _in set [_i, [_name, _in select _i select 1]];
        if (_tab == 0) then {
            call _fnc_keep;
            if (_entry select 4) then {[(((_mine call _fnc_public) select 1) call _fnc_name) + [_name]] call _fnc_publish};
        } else {
            call _fnc_keepDefaults;
        };
        _s set ["loadoutsMark", [_name]];
        [format ["%1 %2 %3", _from, localize "STR_ace_arsenal_loadoutRenamed", _name]] call axr_veh_fnc_message;
        call _fnc_fill;
    };
    case "delete": {
        if (_entry isEqualTo [] || {_tab == 2} || {_tab == 1 && {!_mayDefault}}) exitWith {};
        private _in = [_stored, _defaults] select _tab;
        private _i = _in findIf {(_x select 0) == (_entry select 0)};
        if (_i < 0) exitWith {};
        _in deleteAt _i;
        if (_tab == 0) then {call _fnc_keep} else {call _fnc_keepDefaults};
        ["STR_ace_arsenal_loadoutDeleted", _entry select 0] call _fnc_say;
        call _fnc_fill;
    };
    case "share": {
        if (_entry isEqualTo [] || {!(_s get "sharing")} || {_tab == 1}) exitWith {};
        _entry params ["_title", "", "", "_var", "_public"];
        if (_tab == 0) then {
            private _names = ((_mine call _fnc_public) select 1) call _fnc_name;
            [[_names + [_title], _names - [_title]] select _public] call _fnc_publish;
        } else {
            // withdrawn from the list of all: its player, or Zeus
            if (_var != _mine && {!_mayDefault}) exitWith {};
            (_var call _fnc_public) params ["_player", "_loadouts"];
            missionNamespace setVariable [_var, [_player, _loadouts select {(_x select 0) != _title}], true];
            call _fnc_tell;
        };
        if (_public) then {["STR_ace_arsenal_loadoutUnshared", _title] call _fnc_say} else {["STR_axr_veh_loadout_shared", _title] call _fnc_say};
        call _fnc_fill;
    };
    case "load": {
        if (_entry isEqualTo []) exitWith {};
        private _record = [_entry select 1] call axr_veh_fnc_check;
        if (_record isEqualTo createHashMap) exitWith {[localize "STR_axr_veh_missing"] call axr_veh_fnc_message};
        ["loadouts", ["wear", _record, _entry select 0]] call axr_veh_fnc_later;
    };
    case "wear": {
        private _class = _arg get "class";
        private _is = _s get "record" get "class";
        private _other = false;
        // for a vehicle that is the same but for its paint: the own one stays
        if (_class != _is && {!([_class, _is] call axr_veh_fnc_onlyPaint)}) then {
            private _why = [_class] call _fnc_may;
            if (_why != "") exitWith {[localize _why] call axr_veh_fnc_message; _class = ""};
            ["class", _class] call axr_veh_fnc_pick;
            _other = true;
        };
        if (_class == "") exitWith {};
        private _record = +(_s get "record");
        {_record set [_x, +(_arg get _x)]} forEach ["textures", "parts", "pylons", "cargo"];
        // the crew: whose seat the vehicle has. Another vehicle gets its crew anew anyway, there it is the one of the loadout
        private _crew = _arg getOrDefault ["crew", []];
        if (_crew isNotEqualTo []) then {
            private _seats = ([_s get "preview"] call axr_veh_fnc_seats) apply {_x select [0, 3]};
            _seats = _seats - ((["players", _s get "target", _record get "class"] call axr_veh_fnc_gear) apply {_x select 0});
            _crew = _crew select {(_x select [1, 3]) in _seats};
            private _have = +(_record get "crew");
            if (is3DEN || {!isMultiplayer} || {_mayDefault} || {(_s get "mode") == "mission"}) then {
                if (_other) then {_have = _crew} else {
                    private _taken = _have apply {_x select [1, 3]};
                    _have append (_crew select {!((_x select [1, 3]) in _taken)});
                };
            };
            private _manned = _have apply {_x select [1, 3]};
            private _gear = (_arg getOrDefault ["gear", []]) select {(_x select 0) in _manned};
            private _new = _gear apply {_x select 0};
            _record set ["crew", +_have];
            _record set ["gear", +(((_record getOrDefault ["gear", []]) select {!((_x select 0) in _new)}) + _gear)];
        };
        private _paint = _arg get "paint";
        private _paints = ([_record get "class"] call axr_veh_fnc_info) get "paints";
        _record set ["paint", ["", _paint] select (_paints findIf {(_x select 0) == _paint} >= 0)];
        ["record", _record] call axr_veh_fnc_pick;
        ["STR_ace_arsenal_loadoutLoaded", _this param [2, ""]] call _fnc_say;
        ["fill"] call axr_veh_fnc_loadouts;
    };
    case "take": {
        private _why = [_arg get "class"] call _fnc_may;
        if (_why != "") exitWith {[localize _why] call axr_veh_fnc_message};
        ["pick", ["record", _arg]] call axr_veh_fnc_later;
    };
};
