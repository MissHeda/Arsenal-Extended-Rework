/*
 * axr_veh_fnc_tick - every frame while the window is open: what is waiting (axr_veh_fnc_later), the camera, the message. Draw3D, because
 * CBA's frame handlers stand still in the editor.
 */
if (isNil "axr_veh_s") exitWith {};
private _s = axr_veh_s;
private _display = _s get "display";
// Zeus came over the window: the game drops the display without its unload event
if (isNull _display) exitWith {[displayNull, 4] call axr_veh_fnc_onUnload};
private _queue = _s get "queue";
if (_queue isNotEqualTo []) then {
    _s set ["queue", []];
    {
        _x params ["_name", "_args"];
        if (!isNil "axr_veh_s") then {_args call (missionNamespace getVariable ("axr_veh_fnc_" + _name))};
    } forEach _queue;
};
if (isNil "axr_veh_s") exitWith {};
private _table = _s get "table";
private _seen = ctrlShown (_display displayCtrl 15);
if (_seen) then {[_table] call axr_fnc_tableFit};
[_seen, _table, {[1] call axr_veh_fnc_amount}] call axr_fnc_rowEnds;
// the vehicle was destroyed or removed by somebody else
if ((_s get "mode") == "real" && {!alive (_s get "target")}) exitWith {_display closeDisplay 2};
// axr_fnc_garageOpen made it black until the vehicle stands there
private _black = _s getOrDefault ["black", -1];
if (_black >= 0) then {
    _s set ["black", _black - 1];
    if (_black == 0) then {"axr_veh" cutText ["", "BLACK IN", 0.25]};
};
private _until = _s getOrDefault ["messageUntil", -1];
if (_until > 0 && {diag_tickTime > _until}) then {
    _s set ["messageUntil", -1];
    private _ctrl = _display displayCtrl 9;
    _ctrl ctrlSetFade 1;
    _ctrl ctrlCommit 0.5;
};
private _preview = _s get "preview";
if (isNull _preview) exitWith {};
// it has a place: back there if it slides or falls, and after two more tries it stays frozen
if ("stand" in _s) then {
    private _stand = _s get "stand";
    _stand params ["_place", "_dir", "_up", "_wait", "_tries"];
    if (_wait > 0) exitWith {
        _stand set [3, _wait - 1];
        if (_wait == 1) then {
            _preview setVelocity [0, 0, 0];
            _preview enableSimulation true;
        };
    };
    if ((getPosASL _preview) vectorDistance _place > 0.6 || {vectorUp _preview vectorDotProduct _up < 0.97}) then {
        _preview enableSimulation false;
        _preview setPosASL _place;
        _preview setVectorDirAndUp [_dir, _up];
        if (_tries > 0) exitWith {_stand set [3, 3]; _stand set [4, _tries - 1]};
        _s deleteAt "stand";
        // nobody stays in the middle of sitting down
        {
            private _move = animationState _x;
            private _n = count _move - 9;
            if ((_move select [_n]) == "_settlein") then {_x switchMove (_move select [0, _n])};
        } forEach crew _preview;
    };
};
(_s get "cam") params ["_distance", "_yaw", "_pitch", "_aim"];
private _around = _yaw + getDirVisual _preview;
private _away = [sin _around * cos _pitch, cos _around * cos _pitch, sin _pitch];
private _aimed = _preview modelToWorldVisualWorld _aim;
private _pos = _aimed vectorAdd (_away vectorMultiply _distance);
// never below the ground or the water
_pos set [2, (_pos select 2) max (0.1 + ((getTerrainHeightASL _pos) max 0))];
private _look = vectorNormalized (_aimed vectorDiff _pos);
private _side = [-(cos _around), sin _around, 0];
private _camera = _s get "camera";
// another script can take the view away, as in axr_fnc_cameraBack
if (is3DEN || {(AGLToASL positionCameraToWorld [0, 0, 0]) distance (getPosASL _camera) < 0.2}) then {_s deleteAt "camLost"} else {
    if (diag_tickTime - (_s getOrDefault ["camLost", diag_tickTime, true]) > 0.1) then {
        _camera cameraEffect ["internal", "back"];
        _s set ["camLost", diag_tickTime];
    };
};
_camera setPosASL _pos;
_camera setVectorDirAndUp [_look, _side vectorCrossProduct _look];
