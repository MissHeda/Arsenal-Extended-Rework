/*
 * axr_veh_fnc_gear - what the crew wears. A record keeps it apart from the seats: "gear" [[[role, index, turret], loadout], ...], loadout as getUnitLoadout
 * gives it. A seat that is not in there: as the class of the unit comes.
 * Arguments: 0: what <STRING>  others:
 *   "read", vehicle             gear of everybody in it but players
 *   "get", gear, seat           loadout of a seat [role, index, turret], [] = none of its own
 *   "wear", unit, loadout       puts it on, [] = as the class comes; the unit has to be local
 *   "players", vehicle, class   players in it: [[seat, name], ...], [] when the class is another one
 *   "needed", vehicle, seat [role, index, turret]   <BOOL> drives, commands or shoots, no passenger
 *   "valid", loadout            <BOOL> has the form of a loadout (from outside, never trusted)
 */
params ["_what", "_a", "_b"];
switch (_what) do {
    case "read": {
        (fullCrew _a) select {!isPlayer (_x select 0) && {alive (_x select 0)} && {getNumber (configOf (_x select 0) >> "isUAV") == 0}} apply {
            // unique radios and the like as what they are made from
            [[toLowerANSI (_x select 1), _x select 2, _x select 3], [getUnitLoadout (_x select 0)] call ace_arsenal_fnc_replaceUniqueItemsLoadout]
        } select {(_x select 1) isNotEqualTo []}
    };
    case "get": {
        private _i = _a findIf {(_x select 0) isEqualTo _b};
        if (_i < 0) then {[]} else {_a select _i select 1}
    };
    case "wear": {
        // never a player, whoever took the seat meanwhile
        if (isNull _a || {!local _a} || {isPlayer _a}) exitWith {};
        _a setUnitLoadout (if (_b isEqualTo []) then {configFile >> "CfgVehicles" >> typeOf _a} else {+_b});
    };
    case "players": {
        if (isNull _a || {typeOf _a != _b}) exitWith {[]};
        (fullCrew _a) select {isPlayer (_x select 0)} apply {[[toLowerANSI (_x select 1), _x select 2, _x select 3], name (_x select 0)]}
    };
    case "needed": {
        _b params ["_role", "", "_path"];
        _role != "cargo" && {_role != "turret" || {getNumber ([_a, _path] call BIS_fnc_turretConfig >> "isPersonTurret") <= 0}}
    };
    case "valid": {
        if (isNil "_a" || {!(_a isEqualType [])} || {count _a != 10} || {_a findIf {isNil "_x"} >= 0}) exitWith {false};
        private _fnc_magazine = {_this isEqualTo [] || {_this isEqualTypeArray ["", 0]}};
        private _fnc_weapon = {
            _this isEqualTo [] || {_this isEqualTypeArray ["", "", "", "", [], [], ""] && {(_this select 4) call _fnc_magazine} && {(_this select 5) call _fnc_magazine}}
        };
        private _fnc_items = {
            _this findIf {
                isNil "_x" || {!(_x isEqualType [])} || {!(
                    _x isEqualTypeArray ["", 0]                                        // items
                    || {_x isEqualTypeArray ["", 0, 0]}                                // magazines
                    || {_x isEqualTypeArray ["", true]}                                // a container in a container
                    || {_x isEqualTypeArray [[], 0] && {(_x select 0) call _fnc_weapon}}
                )}
            } < 0
        };
        private _fnc_container = {_this isEqualTo [] || {_this isEqualTypeArray ["", []] && {(_this select 1) call _fnc_items}}};
        [0, 1, 2, 8] findIf {!((_a select _x) isEqualType []) || {!((_a select _x) call _fnc_weapon)}} < 0
        && {[3, 4, 5] findIf {!((_a select _x) isEqualType []) || {!((_a select _x) call _fnc_container)}} < 0}
        && {(_a select 6) isEqualType ""} && {(_a select 7) isEqualType ""}
        && {(_a select 9) isEqualType []} && {(_a select 9) isEqualTypeArray ["", "", "", "", "", ""]}
    };
}
