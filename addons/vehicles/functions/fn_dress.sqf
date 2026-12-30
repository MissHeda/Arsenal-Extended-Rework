/*
 * axr_veh_fnc_dress - somebody of the crew in the ACE Arsenal, and back to the vehicle. ACE does not open for who sits in a vehicle: a double stands in for
 * the unit, at the place of the vehicle, which is not seen meanwhile. ACE's display opens on top of ours; axr_veh_fnc_tick waits until it is gone.
 * Arguments: 0: what <STRING>
 *   "open", seat [class, role, index, turret]
 *   "closing", exit code     ACE's Arsenal closes, its unit still exists (event ace_arsenal_displayClosed)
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
        _arg params ["_class", "_role", "_index", "_path"];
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
        if (isMultiplayer && {!is3DEN}) then {[{["axr_veh_double", _this] call CBA_fnc_globalEvent}, [_double], 0.1] call CBA_fnc_waitAndExecute};
        _s set ["double", _double];
        _s set ["doubleSeat", _seat];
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
    case "closing": {
        // in the editor its button says "Apply", everything else is no; in a mission ACE changes the unit at once
        if !(_s getOrDefault ["away", false]) exitWith {};
        private _unit = missionNamespace getVariable ["ace_arsenal_center", objNull];
        if (isNull _unit || {is3DEN && {_arg != 1}}) exitWith {};
        _s set ["doubleGear", [getUnitLoadout _unit] call ace_arsenal_fnc_replaceUniqueItemsLoadout];
    };
    case "back": {
        call _fnc_clear;
        {_x hideObject false} forEach ([_v] + crew _v + attachedObjects _v);
        _v enableSimulation (_s getOrDefault ["simulated", false]);
        private _anchor = _s getOrDefault ["anchor", objNull];
        if (!isNull _anchor) then {_anchor hideObject true};   // ACE's test mission shows everything again
        private _camera = _s get "camera";
        _camera cameraEffect ["internal", "back"];
        showCinemaBorder false;
        if (is3DEN) then {
            ["ShowInterface", false] spawn BIS_fnc_3DENInterface;
        } else {
            ["axr_vehicles", [false, true, true, true, true, true, true, false, true, true]] call ace_common_fnc_showHud;
        };
        if ((_s get "mode") == "mission") then {[_v] call axr_garageHide};
        private _loadout = _s getOrDefault ["doubleGear", []];
        if (_loadout isNotEqualTo []) then {["pick", ["gear", _s get "doubleSeat", _loadout]] call axr_veh_fnc_later};
        ctrlSetFocus (_s get "display" displayCtrl 14);
    };
    case "end": {
        if (_s getOrDefault ["away", false]) then {call _fnc_clear};
    };
};
