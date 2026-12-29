/*
 * axr_veh_fnc_undo3DEN - Undo and Redo in the editor bring the attribute with paint and parts back, but not the look of the vehicle: puts it on again.
 * Only vehicles that were changed here (axr_veh_edited, IDs).
 */
{
    private _object = get3DENEntity _x;
    if (_object isEqualType objNull && {!isNull _object}) then {
        ((_object get3DENAttribute "VehicleCustomization") param [0, [[], []]]) params [["_paint", []], ["_parts", []]];
        {
            private _init = getNumber (configOf _object >> "AnimationSources" >> (configName _x) >> "initPhase");
            if (_parts isEqualTo []) then {[_object, false, [false, configName _x, _init], false] call BIS_fnc_initVehicle};
        } forEach configProperties [configOf _object >> "AnimationSources", "isClass _x && {getText (_x >> 'displayName') != ''}", true];
        if (_parts isNotEqualTo []) then {[_object, false, [false] + _parts, false] call BIS_fnc_initVehicle};
        if (_paint isEqualTo []) then {
            {_object setObjectTexture [_forEachIndex, _x]} forEach getArray (configOf _object >> "hiddenSelectionsTextures");
        } else {
            [_object, _paint, false, false] call BIS_fnc_initVehicle;
        };
    };
} forEach axr_veh_edited;
