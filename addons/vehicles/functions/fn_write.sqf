/*
 * axr_veh_fnc_write - puts paint, parts, pylons and cargo of a record onto a vehicle that is local here. What is as it should be stays untouched:
 * weapons in the cargo keep their attachments, containers their contents, pylons their rounds.
 * Arguments: 0: vehicle <OBJECT>  1: record <HASHMAP>  2: what <ARRAY> of "paint", "parts", "pylons", "cargo" (default all)
 *            3: record before <HASHMAP> (default empty): the cargo gets the difference, what somebody else put in or took out meanwhile stays so
 */
params [["_vehicle", objNull, [objNull]], "_record", ["_what", ["paint", "parts", "pylons", "cargo"]], ["_start", createHashMap]];
if (isNull _vehicle || {!local _vehicle}) exitWith {};
private _now = [_vehicle] call axr_veh_fnc_read;
if ("parts" in _what) then {
    private _flat = [false];   // false: parts that are not named here stay as they are
    {
        private _class = _x select 0;
        private _state = _x select 1;
        if ((_now get "parts") findIf {(_x select 0) == _class && {(_x select 1) != _state}} >= 0) then {_flat append _x};
    } forEach (_record get "parts");
    if (count _flat > 1) then {[_vehicle, false, _flat, false] call BIS_fnc_initVehicle};
};
if ("paint" in _what) then {
    private _paint = _record get "paint";
    if (_paint != "") then {
        if (_paint != (_now get "paint")) then {[_vehicle, [_paint, 1], false, false] call BIS_fnc_initVehicle};
    } else {
        // a paint of the mission or of a script: the pictures themselves
        {if (_x != ((_now get "textures") param [_forEachIndex, ""])) then {_vehicle setObjectTextureGlobal [_forEachIndex, _x]}} forEach (_record get "textures");
    };
};
if ("pylons" in _what) then {
    {
        _x params ["_magazine", "_turret", "_rounds"];
        private _is = (_now get "pylons") param [_forEachIndex, []];
        if (_is isNotEqualTo [] && {(_is select 0) != _magazine || {(_is select 1) isNotEqualTo _turret}}) then {[_vehicle, _forEachIndex + 1, _magazine, _turret, _rounds] call axr_veh_fnc_pylon};
    } forEach (_record get "pylons");
};
if ("cargo" in _what) then {
    {
        _x params ["_classes", "_amounts"];
        ((_now get "cargo") select _forEachIndex) params ["_oldClasses", "_oldAmounts"];
        private _kind = _forEachIndex;
        private _want = createHashMap;
        {_want set [toLowerANSI _x, (_want getOrDefault [toLowerANSI _x, 0]) + (_amounts select _forEachIndex)]} forEach _classes;
        if (_start isNotEqualTo createHashMap) then {
            ((_start get "cargo") select _kind) params ["_wasClasses", "_wasAmounts"];
            {_want set [toLowerANSI _x, (_want getOrDefault [toLowerANSI _x, 0]) - (_wasAmounts select _forEachIndex)]} forEach _wasClasses;
            {_want set [toLowerANSI _x, (_want getOrDefault [toLowerANSI _x, 0]) + (_oldAmounts select _forEachIndex)]} forEach _oldClasses;
        };
        {
            private _is = _oldAmounts select _forEachIndex;
            private _more = (_want getOrDefault [toLowerANSI _x, 0]) - _is;
            if (_more < 0) then {
                switch (_kind) do {
                    case 0: {[_vehicle, _x, -_more] call CBA_fnc_removeWeaponCargo};
                    case 1: {[_vehicle, _x, -_more] call CBA_fnc_removeMagazineCargo};
                    case 2: {[_vehicle, _x, -_more] call CBA_fnc_removeItemCargo};
                    case 3: {[_vehicle, _x, -_more] call CBA_fnc_removeBackpackCargo};
                };
            };
            _want set [toLowerANSI _x, _more max 0];
        } forEach _oldClasses;
        {
            private _more = _want getOrDefault [toLowerANSI _x, 0];
            _want set [toLowerANSI _x, 0];
            if (_more > 0) then {
                switch (_kind) do {
                    case 0: {_vehicle addWeaponCargoGlobal [_x, _more]};
                    case 1: {_vehicle addMagazineCargoGlobal [_x, _more]};
                    case 2: {_vehicle addItemCargoGlobal [_x, _more]};
                    case 3: {_vehicle addBackpackCargoGlobal [_x, _more]};
                };
            };
        } forEach _classes;
    } forEach (_record get "cargo");
};
