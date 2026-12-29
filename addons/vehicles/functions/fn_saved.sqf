/*
 * axr_veh_fnc_saved - saved vehicles (profile, axr_veh_saved: [[name, [[key, value], ...]], ...]) and their window.
 * Arguments: 0: what <STRING> "open", "closed", "fill", "select", "save", "load", "delete", "take" (1: record <HASHMAP>: onto the vehicle)
 */
params ["_what", "_arg"];
if (isNil "axr_veh_s") exitWith {};
private _s = axr_veh_s;
private _window = _s getOrDefault ["savedDisplay", displayNull];
private _stored = profileNamespace getVariable ["axr_veh_saved", []];
if !(_stored isEqualType []) then {_stored = []};
_stored = _stored select {_x isEqualType [] && {_x isEqualTypeArray ["", []]}};
private _list = _window displayCtrl 1;
private _name = if (isNull _window) then {""} else {trim ctrlText (_window displayCtrl 3)};
private _find = {_stored findIf {(_x select 0) == _name}};
switch (_what) do {
    case "open": {
        _window = (_s get "display") createDisplay "axr_veh_savedDisplay";
        _s set ["savedDisplay", _window];
        ["fill"] call axr_veh_fnc_saved;
        (_window displayCtrl 3) ctrlSetText (([_s get "record" get "class"] call axr_veh_fnc_info) get "name");
        ctrlSetFocus (_window displayCtrl 3);
    };
    case "closed": {_s set ["savedDisplay", displayNull]};
    case "fill": {
        lnbClear _list;
        private _rows = _stored apply {[[_x select 0] call axr_fnc_sortName, _x select 0, _x select 1]};
        _rows sort true;
        {
            _x params ["", "_title", "_data"];
            private _record = [_data] call axr_veh_fnc_check;
            private _ok = _record isNotEqualTo createHashMap;
            private _info = if (_ok) then {[_record get "class"] call axr_veh_fnc_info} else {createHashMapFromArray [["name", localize "STR_axr_veh_missing"], ["picture", ""]]};
            private _i = _list lnbAddRow ["", _title, _info get "name"];
            _list lnbSetPicture [[_i, 0], _info get "picture"];
            _list lnbSetData [[_i, 0], _title];
            if (!_ok) then {{_list lnbSetColor [[_i, _x], [1, 1, 1, 0.5]]} forEach [1, 2]};
        } forEach _rows;
    };
    case "select": {
        private _row = lnbCurSelRow _list;
        if (_row >= 0) then {(_window displayCtrl 3) ctrlSetText (_list lnbData [_row, 0])};
    };
    case "save": {
        if (_name == "") exitWith {};
        private _record = _s get "record";
        private _entry = [_name, ["class", "paint", "textures", "parts", "pylons", "crew", "cargo"] apply {[_x, +(_record get _x)]}];
        private _i = call _find;
        if (_i < 0) then {_stored pushBack _entry} else {_stored set [_i, _entry]};
        profileNamespace setVariable ["axr_veh_saved", _stored];
        saveProfileNamespace;
        ["fill"] call axr_veh_fnc_saved;
    };
    case "delete": {
        private _i = call _find;
        if (_i < 0) exitWith {};
        _stored deleteAt _i;
        profileNamespace setVariable ["axr_veh_saved", _stored];
        saveProfileNamespace;
        ["fill"] call axr_veh_fnc_saved;
    };
    case "load": {
        private _i = call _find;
        if (_i < 0) exitWith {};
        private _record = [_stored select _i select 1] call axr_veh_fnc_check;
        _window closeDisplay 2;
        if (_record isEqualTo createHashMap) exitWith {[localize "STR_axr_veh_missing"] call axr_veh_fnc_message};
        ["take", _record] call axr_veh_fnc_saved;
    };
    case "take": {
        private _class = _arg get "class";
        private _start = (_s get "start") getOrDefault ["class", ""];
        if (_class != _start && {!([_class, _s get "filter"] call axr_veh_fnc_allowed)}) exitWith {[localize "STR_axr_veh_not_allowed"] call axr_veh_fnc_message};
        private _why = if ((_s get "mode") == "mission" || {_class == _start}) then {""} else {[_s get "target"] call axr_veh_fnc_loaded};
        if (_why != "") exitWith {[localize _why] call axr_veh_fnc_message};
        ["pick", ["record", _arg]] call axr_veh_fnc_later;
    };
};
