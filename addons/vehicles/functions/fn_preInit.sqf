/*
 * XEH preInit, in missions and in the editor.
 */
axr_veh_s = nil;
if (!isNil "axr_veh_events") exitWith {};
axr_veh_events = true;
// for CBA and every mod that asks it: a camera is on. Without that CBA's scopes start their own camera anew when the ACE Arsenal of a crew member
// closes, which takes the view away for some frames: a flash (Mia 2027-01-01)
["axr_veh", {!isNil "axr_veh_s"}] call CBA_fnc_registerFeatureCamera;
["axr_veh_write", {_this call axr_veh_fnc_write}] call CBA_fnc_addEventHandler;
// a line for who pressed "Apply", wherever it was done
axr_veh_tell = {
    params ["_key"];
    if (!hasInterface) exitWith {};
    systemChat localize _key;
    if (isNull findDisplay 312) then {hintSilent localize _key} else {[objNull, localize _key] call BIS_fnc_showCuratorFeedbackMessage};
};
["axr_veh_say", {_this call axr_veh_tell}] call CBA_fnc_addEventHandler;
axr_veh_flies = {
    params ["_vehicle"];
    _vehicle isKindOf "Air" && {!isTouchingGround _vehicle} && {((ASLToAGL getPosASL _vehicle) select 2) > 3}
};
["axr_veh_apply", {_this call axr_veh_fnc_applyHere}] call CBA_fnc_addEventHandler;
// passengers of a vehicle that is swapped. Outside they stand where the new vehicle comes, and it killed them: no damage until they sit
axr_veh_unsafe = {
    params ["_unit", ["_id", -1]];   // with an ID: only if no newer protection has begun
    private _now = _unit getVariable ["axr_veh_safe", -1];
    if (_now >= 0 && {_id < 0 || {_id == _now}}) then {
        _unit setVariable ["axr_veh_safe", nil];
        _unit allowDamage true;
    };
};
axr_veh_safeID = 0;
axr_veh_keepSafe = {
    params ["_unit", "_time"];
    if (isDamageAllowed _unit) then {
        axr_veh_safeID = axr_veh_safeID + 1;
        _unit setVariable ["axr_veh_safe", axr_veh_safeID];
        _unit allowDamage false;
        [axr_veh_unsafe, [_unit, axr_veh_safeID], _time] call CBA_fnc_waitAndExecute;
    };
};
["axr_veh_out", {
    params ["_unit"];
    // safe already because the window has just closed: that ends too early for the swap, so anew
    [_unit] call axr_veh_unsafe;
    [_unit, 20] call axr_veh_keepSafe;   // 20 s: whatever happens to the swap
    moveOut _unit;
}] call CBA_fnc_addEventHandler;
// who only just got out is sometimes not taken in by the game: again until the unit sits, 5 s at most
["axr_veh_in", {
    private _fnc_end = {
        // no room: beside the vehicle, not inside it. A little later, the game itself still puts down who got out
        [{
            params ["_unit", "_vehicle"];
            if (alive _unit && {isNull objectParent _unit} && {alive _vehicle}) then {
                private _beside = (getPosATL _vehicle) findEmptyPosition [4, 40, typeOf _unit];
                if (_beside isNotEqualTo []) then {_unit setPosATL _beside};
            };
            [axr_veh_unsafe, [_unit], 1] call CBA_fnc_waitAndExecute;
        }, _this, 0.5] call CBA_fnc_waitAndExecute;
    };
    [{
        params ["_unit", "_vehicle", ["_seat", []]];
        if (!alive _unit || {!alive _vehicle} || {!isNull objectParent _unit}) exitWith {true};
        // the seat of before if there is one and it is free, else any
        if (_seat isNotEqualTo [] && {[_vehicle, [""] + _seat] call axr_veh_seatFree}) exitWith {
            [_unit, _vehicle, [""] + _seat] call axr_veh_fnc_crew;
            false
        };
        if ((_vehicle emptyPositions "cargo") == 0) exitWith {true};
        _unit moveInCargo _vehicle;
        false
    }, _fnc_end, _this, 5, _fnc_end] call CBA_fnc_waitUntilAndExecute;
}] call CBA_fnc_addEventHandler;
// somebody of the crew gets another loadout
["axr_veh_wear", {(["wear"] + _this) call axr_veh_fnc_gear}] call CBA_fnc_addEventHandler;
// the double of a crew member that another player has in the Arsenal (axr_veh_fnc_dress)
["axr_veh_double", {
    params ["_unit"];
    if (!isNull _unit && {!local _unit}) then {_unit hideObject true};
}] call CBA_fnc_addEventHandler;
["ace_arsenal_displayClosed", {["closing", _this param [0, 0]] call axr_veh_fnc_dress}] call CBA_fnc_addEventHandler;
["axr_veh_initBox", {_this call axr_veh_fnc_initBox}] call CBA_fnc_addEventHandler;
["axr_veh_removeBox", {_this call axr_veh_fnc_removeBox}] call CBA_fnc_addEventHandler;
["axr_veh_name", {
    params ["_vehicle", "_name"];
    if (isNull _vehicle) exitWith {};
    _vehicle setVehicleVarName _name;
    missionNamespace setVariable [_name, _vehicle];
}] call CBA_fnc_addEventHandler;
if (isServer) then {
    axr_veh_server = true;
    publicVariable "axr_veh_server";
    // Zeus can edit what took the place of something
    ["axr_veh_editable", {
        params ["_vehicle", "_crew"];
        {_x addCuratorEditableObjects [[_vehicle] + _crew, true]} forEach allCurators;
    }] call CBA_fnc_addEventHandler;
};
// is this seat [class, role, index, turret] of a vehicle there and free
axr_veh_seatFree = {
    params ["_vehicle", "_seat"];
    (fullCrew [_vehicle, "", true]) findIf {
        !alive (_x select 0) && {toLowerANSI (_x select 1) == (_seat select 1)} && {(_x select 2) == (_seat select 2)} && {(_x select 3) isEqualTo (_seat select 3)}
    } >= 0
};
["axr_veh_seat", {_this call axr_veh_fnc_crew}] call CBA_fnc_addEventHandler;
if (is3DEN) then {
    axr_veh_edited = [];
    axr_veh_undone = [];
};
// somebody shares a loadout or takes it back, Zeus changes the default ones: an open window shows it
["axr_veh_public", {
    if (!isNil "axr_veh_s" && {!isNull (axr_veh_s getOrDefault ["loadoutsDisplay", displayNull])}) then {["loadouts", ["fill"]] call axr_veh_fnc_later};
}] call CBA_fnc_addEventHandler;
