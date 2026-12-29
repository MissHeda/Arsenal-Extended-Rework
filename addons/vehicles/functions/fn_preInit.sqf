/*
 * XEH preInit, in missions and in the editor.
 */
axr_veh_s = nil;
if (!isNil "axr_veh_events") exitWith {};
axr_veh_events = true;
["axr_veh_write", {_this call axr_veh_fnc_write}] call CBA_fnc_addEventHandler;
["axr_veh_apply", {_this call axr_veh_fnc_applyHere}] call CBA_fnc_addEventHandler;
["axr_veh_out", {moveOut (_this select 0)}] call CBA_fnc_addEventHandler;
["axr_veh_in", {(_this select 0) moveInCargo (_this select 1)}] call CBA_fnc_addEventHandler;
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
if (is3DEN) then {
    axr_veh_edited = [];
    axr_veh_undone = [];
    {add3DENEventHandler [_x, {0 spawn {uiSleep 0.05; isNil {call axr_veh_fnc_undo3DEN}}}]} forEach ["OnUndo", "OnRedo"];
};
