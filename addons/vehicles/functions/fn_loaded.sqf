/*
 * axr_veh_fnc_loaded - why a vehicle cannot become another one now.
 * Arguments: 0: vehicle <OBJECT>
 * Return: name of the text <STRING>, "" = it can
 */
params ["_vehicle"];
if (is3DEN) exitWith {
    // the editor throws passengers away with the crew: units of other groups and those a player can take
    private _group = group effectiveCommander _vehicle;
    ["", "STR_axr_veh_passengers"] select ((crew _vehicle) findIf {
        group _x != _group || {(_x get3DENAttribute "ControlSP") isEqualTo [true]} || {(_x get3DENAttribute "ControlMP") isEqualTo [true]}
    } >= 0)
};
if ((crew _vehicle) findIf {isPlayer _x} >= 0) exitWith {"STR_axr_veh_players"};
if (getVehicleCargo _vehicle isNotEqualTo [] || {!isNull isVehicleCargo _vehicle}) exitWith {"STR_axr_veh_loaded"};
""
