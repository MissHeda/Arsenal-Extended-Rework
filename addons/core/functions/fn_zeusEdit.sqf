/*
 * axr_fnc_zeusEdit - what stands in ACE's test mission (targets, cover, the vehicle of the garage) is not shown in Zeus: no marks, no entries in
 * its list (Mia 2026-12-27). With the setting axr_zeusObjects it is, and Zeus can move and delete it: a target Zeus moved stands up again at its new place, one Zeus deleted does not come back, nor does the vehicle before the next visit to the garage. Every second (axr_fnc_targetWatch).
 */
private _logic = getAssignedCuratorLogic player;
if (isNull _logic) exitWith {};
if !(_logic getVariable ["axr_edit", false]) then {
    _logic setVariable ["axr_edit", true];
    _logic addEventHandler ["CuratorObjectDeleted", {
        params ["", "_object"];
        axr_targets = axr_targets select {(_x get "object") != _object};
        if (_object == (missionNamespace getVariable ["BIS_fnc_garage_center", objNull])) then {axr_garageCar = createHashMap};
    }];
    _logic addEventHandler ["CuratorObjectEdited", {
        params ["", "_object"];
        private _i = axr_targets findIf {(_x get "object") == _object};
        if (_i < 0) exitWith {};
        private _t = axr_targets select _i;
        _t set ["pos", getPosATL _object];
        _t set ["dir", getDir _object];
        if ((_t get "kind") == "man") then {
            _object setVariable ["origin", getPosATL _object];   // ACE's place for the next one
            if !(_t get "patrol") then {
                (group _object) setFormDir getDir _object;
                _object doWatch (_object getRelPos [100, 0]);
            };
        };
    }];
};
private _can = curatorEditableObjects _logic;
private _own = (axr_missionObjects + (axr_targets apply {_x get "object"}) + [missionNamespace getVariable ["BIS_fnc_garage_center", objNull]]) select {!isNull _x};
if (axr_zeusObjects) then {
    _own = _own select {!(_x in _can)};
    if (_own isNotEqualTo []) then {_logic addCuratorEditableObjects [_own, true]};
} else {
    _own = _own arrayIntersect _can;
    if (_own isNotEqualTo []) then {_logic removeCuratorEditableObjects [_own, true]};
};
