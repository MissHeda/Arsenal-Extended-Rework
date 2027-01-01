/*
 * axr_veh_fnc_apply - the changes onto the real vehicle, for everybody: done by the server, where AI crews and their groups are at home. A server
 * without this mod: done here.
 * Arguments: 0: vehicle <OBJECT>  1: record before <HASHMAP>  2: record now <HASHMAP>
 */
params ["_vehicle", "_start", "_record"];
if (!alive _vehicle) exitWith {["STR_axr_veh_gone"] call axr_veh_tell};
_this set [3, clientOwner];   // who is told when it does not work
if (isServer || {isNil "axr_veh_server"}) then {_this call axr_veh_fnc_applyHere} else {["axr_veh_apply", _this] call CBA_fnc_serverEvent};
