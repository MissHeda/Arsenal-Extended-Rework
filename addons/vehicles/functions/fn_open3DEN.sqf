/*
 * axr_veh_fnc_open3DEN - context menu of the editor, on the vehicle under the mouse; from there the change goes to all marked ones of its class.
 */
private _entity = (uiNamespace getVariable ["BIS_fnc_3DENEntityMenu_data", []]) param [1, objNull];
if !(_entity isEqualType objNull) then {_entity = objNull};
if (!isNull objectParent _entity) then {_entity = objectParent _entity};
[_entity, createHashMapFromArray [["mode", "3den"], ["filter", true]]] call axr_veh_fnc_open;
