/*
 * axr_fnc_targetBlink - a target goes: its hit parts blink for 1.5 s, then it is deleted; axr_fnc_targetWatch puts up the new one.
 * Without coloured parts the whole object blinks, as the game does it with dead soldiers. Scheduled.
 * Arguments: 0: target <HASHMAP>
 */
params ["_t"];
private _object = _t get "object";
private _grey = "\A3\Structures_F_Mark\VR\Targets\Data\VR_Target_MBT_01_cannon_destroy.rvmat";
private _materials = getObjectMaterials _object;
private _places = switch (_t get "kind") do {
    case "man": {_object getVariable ["axr_hit", []]};
    case "prop": {
        private _damage = _object getVariable ["bis_fnc_VRHitParts_hitdamage", []];
        private _hit = [];
        {if (_x >= 0 && {(_damage param [_forEachIndex, 0]) > 0}) then {_hit pushBackUnique _x}} forEach (_object getVariable ["bis_fnc_VRHitParts_hitselections", []]);
        _hit
    };
    default {[]};
};
for "_i" from 1 to 15 do {
    if (isNull _object) exitWith {};
    if (_places isEqualTo []) then {_object hideObject true} else {{_object setObjectMaterial [_x, _grey]} forEach _places};
    sleep 0.05;
    if (_places isEqualTo []) then {_object hideObject false} else {{_object setObjectMaterial [_x, _materials param [_x, _grey]]} forEach _places};
    sleep 0.05;
};
if (!isNull _object) then {
    if ((_t get "kind") == "man") then {removeBackpack _object} else {
        {if (isPlayer _x) then {moveOut _x} else {_object deleteVehicleCrew _x}} forEach crew _object;
    };
    deleteVehicle _object;
};
_t set ["busy", false];
