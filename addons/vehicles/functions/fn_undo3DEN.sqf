/*
 * axr_veh_fnc_undo3DEN - Undo and Redo in the editor bring the attribute with paint and parts back, but not the look of the vehicle: puts it on again
 * (only vehicles that were changed here, axr_veh_edited, IDs). And crew that was made here stays in its seat when it is undone, unknown to
 * the editor (ID -1): out of sight, and back into the seat if Redo makes it known again.
 */
if (isNil "axr_veh_edited") exitWith {};
{
    private _vehicle = _x;
    {
        _x params ["_unit", "_role", "_index", "_path"];
        if (get3DENEntityID _unit < 0) then {
            axr_veh_undone pushBack [_unit, _vehicle, [typeOf _unit, toLowerANSI _role, _index, _path]];
            moveOut _unit;
            _unit setPosATL [0, 0, 0];
            _unit hideObject true;
        };
    } forEach fullCrew _vehicle;
} forEach ((all3DENEntities select 0) select {!(_x isKindOf "CAManBase")});
axr_veh_undone = axr_veh_undone select {
    _x params ["_unit", "_vehicle", "_seat"];
    if (isNull _unit || {isNull _vehicle}) then {false} else {
        if (get3DENEntityID _unit < 0) then {true} else {
            _unit hideObject false;
            [_unit, _vehicle, _seat] call axr_veh_fnc_crew;
            false
        }
    }
};
["load"] call axr_veh_fnc_seat3DEN;   // deleted crew that came back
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
