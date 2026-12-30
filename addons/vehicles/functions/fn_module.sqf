/*
 * axr_veh_fnc_module - the Zeus modules: open the Vehicle Arsenal on a vehicle, give it the entry in the interaction menu, take it away.
 * Arguments: 0: module <OBJECT>
 */
params [["_logic", objNull, [objNull]]];
if (isNull _logic || {!local _logic}) exitWith {};
private _vehicle = attachedTo _logic;
if (isNull _vehicle) then {_vehicle = _logic getVariable ["bis_fnc_curatorAttachObject_object", objNull]};
private _what = typeOf _logic;
deleteVehicle _logic;
if (!isNull objectParent _vehicle) then {_vehicle = objectParent _vehicle};   // dropped onto somebody of the crew
private _error = switch (true) do {
    case (isNull _vehicle || {!((toLowerANSI typeOf _vehicle) in ((call axr_veh_fnc_index) get "row"))}): {"STR_axr_veh_no_vehicle"};
    case (!alive _vehicle): {"STR_axr_veh_no_wreck"};
    default {""};
};
if (_error != "") exitWith {[objNull, localize _error] call BIS_fnc_showCuratorFeedbackMessage};
switch (_what) do {
    case "axr_veh_moduleOpen": {[_vehicle, createHashMapFromArray [["filter", true]]] call axr_veh_fnc_open};
    case "axr_veh_moduleAdd": {
        [_vehicle, true] call axr_veh_fnc_initBox;
        [objNull, localize "STR_axr_veh_added"] call BIS_fnc_showCuratorFeedbackMessage;
    };
    case "axr_veh_moduleRemove": {
        [_vehicle] call axr_veh_fnc_removeBox;
        [objNull, localize "STR_axr_veh_removed"] call BIS_fnc_showCuratorFeedbackMessage;
    };
};
