/*
 * axr_veh_fnc_initBox - gives a vehicle the entry "Vehicle Arsenal" in ACE's interaction menu; counterpart of ace_arsenal_fnc_initBox.
 * Arguments: 0: vehicle <OBJECT>
 *            1: what can be chosen <BOOL> true everything (default) or <ARRAY> [[class name or part of one, ...], blacklist <BOOL>];
 *               a plain list of class names is a whitelist
 *            2: for everybody, also those who join later <BOOL> (default true)
 * Example: [_vehicle, ["B_MRAP_01_F", "B_LSV"]] call axr_veh_fnc_initBox
 */
params [["_vehicle", objNull, [objNull]], ["_filter", true, [true, []]], ["_global", true, [true]]];
if (isNull _vehicle) exitWith {};
if (_filter isEqualType [] && {!((_filter param [0, ""]) isEqualType [])}) then {_filter = [_filter, false]};
if (_filter isEqualTo false) then {_filter = true};
if (_global && {isMultiplayer}) exitWith {
    if (!isNil {_vehicle getVariable "axr_veh_boxJIP"}) then {[_vehicle getVariable "axr_veh_boxJIP"] call CBA_fnc_removeGlobalEventJIP};
    private _id = ["axr_veh_initBox", [_vehicle, _filter, false]] call CBA_fnc_globalEventJIP;
    [_id, _vehicle] call CBA_fnc_removeGlobalEventJIP;
    _vehicle setVariable ["axr_veh_boxJIP", _id, true];
};
_vehicle setVariable ["axr_veh_filter", _filter];
if (!hasInterface || {_vehicle getVariable ["axr_veh_action", false]}) exitWith {};
_vehicle setVariable ["axr_veh_action", true];
private _action = [
    "axr_veh_open", localize "STR_axr_veh_title", "\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\spaceGarage_ca.paa",
    {[_target] call axr_veh_fnc_open},
    {alive _target && {[_player, _target] call ace_common_fnc_canInteractWith}}
] call ace_interact_menu_fnc_createAction;
[_vehicle, 0, ["ACE_MainActions"], _action] call ace_interact_menu_fnc_addActionToObject;
