/*
 * axr_fnc_zeusGuard - Zeus can neither edit nor delete what belongs to ACE's test mission: targets, marks on the ground, the player, the
 * vehicle of the garage. They are not editable by themselves, but ACE and other mods have settings that make everything editable.
 * Marks on the map that were deleted come back. What Zeus places is Zeus's own.
 * Arguments: 0: remember what is there now <BOOL> (default false: check, every second, axr_fnc_targetWatch)
 */
params [["_note", false, [false]]];
if (_note) exitWith {
    axr_missionObjects = allMissionObjects "" + allUnits;
    axr_missionMarkers = allMapMarkers apply {[_x, _x call BIS_fnc_markerToString]};
};
private _logic = getAssignedCuratorLogic player;
if (isNull _logic) exitWith {};
private _can = curatorEditableObjects _logic;
if (_can isNotEqualTo []) then {
    private _car = missionNamespace getVariable ["BIS_fnc_garage_center", objNull];
    private _own = axr_missionObjects + (axr_targets apply {_x get "object"}) + [player, _car] + crew _car;
    private _not = _can arrayIntersect _own;
    if (_not isNotEqualTo []) then {_logic removeCuratorEditableObjects [_not, false]};
};
private _marks = allMapMarkers;
{
    _x params ["_name", "_text"];
    if !(_name in _marks) then {_text call BIS_fnc_stringToMarkerLocal};
} forEach axr_missionMarkers;
