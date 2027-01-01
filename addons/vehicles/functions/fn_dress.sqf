/*
 * axr_veh_fnc_dress - somebody of the crew in the ACE Arsenal, and back to the vehicle. ACE does not open for who sits in a vehicle: a double stands in for
 * the unit, at the place of the vehicle, which is not seen meanwhile. ACE's display opens on top of ours; axr_veh_fnc_tick waits until it is gone.
 * Arguments: 0: what <STRING>
 *   "open", seat [class, role, index, turret, for everybody <BOOL> (default false)]
 *   "label"                  the button that leads back
 *   "closing", exit code     ACE's Arsenal closes, its unit still exists (event ace_arsenal_displayClosed)
 *   "view"                   its display is gone: our camera at once
 *   "back"                   it is gone
 *   "end"                    our window closes
 */
params ["_what", "_arg"];
if (isNil "axr_veh_s") exitWith {};
private _s = axr_veh_s;
private _double = _s getOrDefault ["double", objNull];
private _v = _s get "preview";
private _fnc_clear = {
    _s set ["away", false];
    deleteVehicle _double;
    if (is3DEN) then {set3DENSelected (_s getOrDefault ["selected", []])};
};
switch (_what) do {
    case "open": {
        if (_s getOrDefault ["away", false] || {!isNil "ace_arsenal_camera"} || {isNull _v}) exitWith {};
        _arg params ["_class", "_role", "_index", "_path", ["_all", false]];
        private _seat = [_role, _index, _path];
        private _pos = _s get "pos";
        _double = createAgent [_class, [0, 0, 0], [], 0, "NONE"];
        if (isNull _double) exitWith {};
        _double allowDamage false;
        _double setBehaviour "CARELESS";
        _double setVariable ["bis_fnc_arsenal_isGarageCenter", true];
        private _loadout = ["get", _s get "record" getOrDefault ["gear", []], _seat] call axr_veh_fnc_gear;
        if (_loadout isNotEqualTo []) then {["wear", _double, _loadout] call axr_veh_fnc_gear};
        _double setDir (_s get "dir");
        _double setPosASL _pos;
        // in the air or on the water it would fall
        if (is3DEN || {(ASLToAGL _pos) select 2 > 1} || {surfaceIsWater _pos}) then {_double enableSimulation false};
        // createAgent makes it for everybody: out of sight for the others
        if (isMultiplayer && {!is3DEN}) then {
            [{
                params ["_double"];
                if (isNull _double) exitWith {};
                // also for who joins meanwhile; goes with the double
                private _id = ["axr_veh_double", [_double]] call CBA_fnc_globalEventJIP;
                [_id, _double] call CBA_fnc_removeGlobalEventJIP;
            }, [_double], 0.1] call CBA_fnc_waitAndExecute;
        };
        _s set ["double", _double];
        _s set ["doubleSeat", _seat];
        _s set ["doubleAll", _all];
        _s deleteAt "doubleGear";
        _s set ["simulated", simulationEnabled _v];
        _v enableSimulation false;
        {_x hideObject true} forEach ([_v] + crew _v + attachedObjects _v);
        _s set ["away", true];
        if (is3DEN) then {
            // on OK ACE gives the loadout to everything that is marked
            _s set ["selected", get3DENSelected "object"];
            set3DENSelected [];
        };
        // as ace_arsenal_fnc_openBox with everything the game has, but on our display
        ace_arsenal_center = _double;
        ace_arsenal_currentBox = _double;
        ace_arsenal_virtualItems = +(uiNamespace getVariable "ace_arsenal_configItems");
        ace_arsenal_virtualItemsFlat = +(uiNamespace getVariable "ace_arsenal_configItemsFlat");
        ace_arsenal_ignoredVirtualItems = true;
        private _display = (_s get "display") createDisplay "ace_arsenal_display";
        if (isNull _display) exitWith {["back"] call axr_veh_fnc_dress};
        if (is3DEN) then {aceax_arsenal_edenEntity = objNull};   // nor the texture options to the vehicle (axr_fnc_arsenalClosed)
        // face, voice and insignia are not part of a loadout
        {
            private _ctrl = _display displayCtrl _x;
            _ctrl ctrlEnable false;
            _ctrl ctrlSetFade 0.6;
            _ctrl ctrlCommit 0;
        } forEach [2033, 2035, 2037];
    };
    // every frame (axr_veh_fnc_tick): ACE's test mission writes "Try" onto the button a frame after the display is there. It leads back to the vehicle
    case "label": {
        private _apply = (findDisplay 1127001) displayCtrl 1001;
        private _all = _s getOrDefault ["doubleAll", false];
        private _text = toUpper localize (["STR_axr_veh_equip_apply", "STR_axr_veh_equip_apply_all"] select _all);
        if (isNull _apply || {ctrlText _apply == _text}) exitWith {};
        private _size = pixelH * pixelGridNoUIScale * 1.25;
        _apply ctrlSetText _text;
        _apply ctrlSetTooltip localize (["STR_axr_veh_equip_apply_tip", "STR_axr_veh_equip_apply_all_tip"] select _all);
        private _wide = ctrlTextWidth _apply;
        private _room = (ctrlPosition _apply) select 2;
        if (_wide > _room) then {_apply ctrlSetFontHeight (_size * ((_room / _wide) max 0.6))};
    };
    case "closing": {
        // in the editor its button says "Apply", everything else is no; in a mission ACE changes the unit at once. For everybody only its button counts
        if !(_s getOrDefault ["away", false]) exitWith {};
        private _unit = missionNamespace getVariable ["ace_arsenal_center", objNull];
        if (isNull _unit || {(is3DEN || {_s getOrDefault ["doubleAll", false]}) && {_arg != 1}}) exitWith {};
        _s set ["doubleGear", [getUnitLoadout _unit] call ace_arsenal_fnc_replaceUniqueItemsLoadout];
    };
    // the player's own view must not be seen between ACE's camera and ours, not for a single picture: a flash (Mia 2027-01-01). CBA's scopes start their
    // camera anew with the next frame (event cba_optics_arsenalClosed from ACE) and take the view away once more: ours comes right after them
    case "view": {
        if (!(_s getOrDefault ["away", false]) || {!isNil "ace_arsenal_camera"}) exitWith {};
        private _fnc_view = {if (!isNull _this) then {_this cameraEffect ["internal", "back"]}};
        private _camera = _s get "camera";
        _camera call _fnc_view;
        if (!is3DEN) then {[_fnc_view, _camera] call CBA_fnc_execNextFrame};
    };
    case "back": {
        if !(_s getOrDefault ["away", false]) exitWith {};
        call _fnc_clear;
        {_x hideObject false} forEach ([_v] + crew _v + attachedObjects _v);
        _v enableSimulation (_s getOrDefault ["simulated", false]);
        private _anchor = _s getOrDefault ["anchor", objNull];
        if (!isNull _anchor) then {_anchor hideObject true};   // ACE's test mission shows everything again
        private _camera = _s get "camera";
        // it is on since "view": started again it would be gone for a picture
        if (is3DEN || {(AGLToASL positionCameraToWorld [0, 0, 0]) distance (getPosASL _camera) > 0.2}) then {_camera cameraEffect ["internal", "back"]};
        showCinemaBorder false;
        if (is3DEN) then {
            ["ShowInterface", false] spawn BIS_fnc_3DENInterface;
        } else {
            ["axr_vehicles", [false, true, true, true, true, true, true, false, true, true]] call ace_common_fnc_showHud;
        };
        if ((_s get "mode") == "mission") then {[_v] call axr_garageHide};
        private _loadout = _s getOrDefault ["doubleGear", []];
        if (_loadout isNotEqualTo []) then {[["gear", "gearAll"] select (_s getOrDefault ["doubleAll", false]), _s get "doubleSeat", _loadout] call axr_veh_fnc_pick};
        ctrlSetFocus (_s get "display" displayCtrl 14);
    };
    case "end": {
        if (_s getOrDefault ["away", false]) then {call _fnc_clear};
    };
};
