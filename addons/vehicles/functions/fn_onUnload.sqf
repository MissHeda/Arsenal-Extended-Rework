/*
 * axr_veh_fnc_onUnload - the window closes: everything back as it was, and the changes onto the vehicle if they are wanted.
 * Arguments: 0: display <DISPLAY>  1: exit code <NUMBER> (1: apply)
 */
params ["", ["_exit", 2]];
if (isNil "axr_veh_s") exitWith {};
private _s = axr_veh_s;
["end"] call axr_veh_fnc_dress;
if ((axr_cat getOrDefault ["side", ""]) == "veh") then {[true] call axr_fnc_catClose};
axr_veh_s = nil;
{axr_ars deleteAt _x} forEach ["veh", "vehL", "vehC"];
removeMissionEventHandler ["Draw3D", _s getOrDefault ["draw", -1]];
["save", _s] call axr_veh_fnc_sorts;
private _preview = _s get "preview";
{if (!isNull _x) then {_preview deleteVehicleCrew _x}} forEach crew _preview;
// the copy is only gone with the next frame. A vehicle that wakes up before that has the copy inside it, which killed who sat there
if ((_s get "mode") == "real" && {!isNull (_s get "target")}) then {
    private _target = _s get "target";
    {[_x] call axr_veh_unsafe} forEach (_s getOrDefault ["safe", []]);
    {if (local _x) then {[_x, 2] call axr_veh_keepSafe}} forEach (crew _target + (_target nearEntities ["CAManBase", 30]) - crew _preview);
};
detach _preview;
_preview enableSimulation false;
deleteVehicle (_s getOrDefault ["anchor", objNull]);
_preview setPosASL [-5000, -5000, 5000];
deleteVehicle _preview;
if ("frozen" in _s) then {
    [{
        params ["_preview", "", "", "_frame"];
        isNull _preview && {diag_frameNo > _frame + 2}
    }, {
        params ["", "_target", "_velocity"];
        // opened again meanwhile: that window wakes it up
        if (isNull _target || {!isNil "axr_veh_s" && {(axr_veh_s get "target") == _target}}) exitWith {};
        _target setVariable ["axr_veh_frozen", nil];
        _target enableSimulation true;
        _target setVelocity _velocity;
    }, [_preview, _s get "target", _s get "frozen", diag_frameNo]] call CBA_fnc_waitUntilAndExecute;
};
{if (!isNull _x) then {_x hideObject false}} forEach (_s getOrDefault ["hide", []]);
deleteVehicle (_s getOrDefault ["light", objNull]);
private _camera = _s getOrDefault ["camera", objNull];
if (is3DEN) then {
    get3DENCamera cameraEffect ["Internal", "BACK"];
    ["ShowInterface", true] call BIS_fnc_3DENInterface;
    (_s getOrDefault ["vision", 0]) call BIS_fnc_3DENVisionMode;
} else {
    if (!isNull curatorCamera) then {
        curatorCamera cameraEffect ["Internal", "BACK"];
        (_s getOrDefault ["curator", []]) params ["_pos", "_dir", "_up"];
        if (!isNil "_pos") then {
            curatorCamera setPosASL _pos;
            curatorCamera setVectorDirAndUp [_dir, _up];
        };
    } else {
        _camera cameraEffect ["Terminate", "BACK"];
    };
    camUseNVG false;
    false setCamUseTI 0;
    (_s get "view") params ["_on", "_view", "_who"];
    // died meanwhile, perhaps back already: to who the player is now, never to the body. Dead: the game has its own view
    if (player != _who || {!alive player}) then {_on = if (alive player) then {vehicle player} else {objNull}};
    if (!isNull _on) then {_on switchCamera _view};
    ["axr_vehicles", []] call ace_common_fnc_showHud;
};
camDestroy _camera;
private _record = _s get "record";
if ("frozen" in _s) then {(_s get "start") set ["speed", _s get "frozen"]};   // it still stands still when it is swapped
["axr_veh_closed", [_exit, _record, _s get "mode"]] call CBA_fnc_localEvent;
if (_exit != 1 || {_record isEqualTo createHashMap}) exitWith {};
switch (_s get "mode") do {
    case "real": {[_s get "target", _s get "start", _record] call axr_veh_fnc_apply};
    case "3den": {[_s get "target", _s get "start", _record] call axr_veh_fnc_apply3DEN};
};
