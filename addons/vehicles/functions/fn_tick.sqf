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
// somebody of the crew is in the ACE Arsenal (axr_veh_fnc_dress): its camera and its lists
if (_s getOrDefault ["away", false]) exitWith {
    private _double = _s get "double";
    if (isNil "ace_arsenal_camera" && {isNull findDisplay 1127001}) then {["back"] call axr_veh_fnc_dress} else {
        ["label"] call axr_veh_fnc_dress;
        // ACE's test mission freezes every object, cameras too, and a frozen one shows the player's view: ours has to be ready when ACE's ends
        private _camera = _s get "camera";
        if (!simulationEnabled _camera) then {_camera enableSimulation true};
        // ACE's test mission hides all but the player. In the editor ACE shows a copy of its own and hides the double itself
        if (!is3DEN && {isObjectHidden _double}) then {
            _double hideObject false;
            _double enableSimulation true;
            player hideObject true;
        };
    };
};
if ((axr_cat getOrDefault ["side", ""]) == "veh") then {call axr_fnc_catTick};
private _table = _s get "table";
private _st = _table get "right";
// (ACE's Arsenal that closed late has made its state anew)
if !("veh" in axr_ars) then {{axr_ars set _x} forEach [["veh", _st], ["vehL", _table get "left"], ["vehC", _s get "crewPanel"], ["presentCache", createHashMap]]};
private _items = _display displayCtrl 15;
// no row is marked: the engine leaves its - at the last place
private _fade = parseNumber (lnbCurSelRow _items < 0);
private _minus = _display displayCtrl 101;
if (ctrlFade _minus != _fade) then {_minus ctrlSetFade _fade; _minus ctrlCommit 0};
private _sel = "";
if ((_st get "mode") != "" && {lnbCurSelRow _items >= 0}) then {_sel = _items lnbData [lnbCurSelRow _items, 0]};
private _sig = format ["%1|%2", _sel, _st get "gen"];
if (_sig isNotEqualTo (_st get "sig")) then {
    _st set ["sig", _sig];
    [_sel, "veh"] call axr_fnc_rightSync;
};
{
    [_x] call axr_fnc_uiFollow;
    [_x] call axr_fnc_reveal;
} forEach [_st, _table get "left"];
private _crewPanel = _s get "crewPanel";
[_crewPanel] call axr_fnc_uiFollow;
if ("scrollTo" in _crewPanel) then {
    (_crewPanel get "scrollTo") params ["_to", "_frames"];
    (_crewPanel get "group") ctrlSetScrollValues [_to, -1];
    if (_frames > 0) then {_crewPanel set ["scrollTo", [_to, _frames - 1]]} else {_crewPanel deleteAt "scrollTo"};
};
[_table, [[15, ["", _st getOrDefault ["root", ""]] select ((_st get "mode") != ""), 1], [13, "axr_veh", 0]]] call axr_fnc_rowIcons;
private _list = _display displayCtrl 14;
if ("keepTop" in _s) then {
    (_s get "keepTop") params ["_top", "_frames"];
    private _more = ([_list] call axr_fnc_listView) select 4;
    if (_more > 0) then {_list ctrlSetScrollValues [(_top / _more) min 1, -1]};
    if (_frames > 0) then {_s set ["keepTop", [_top, _frames - 1]]} else {_s deleteAt "keepTop"};
};
// the bright bar of the pylon that is being changed, of the person the panel is about
private _mark = _s getOrDefault ["rightMark", -1];
private _strip = _s get "strip";
private _seen = false;
if (_mark >= 0 && {ctrlShown _list}) then {
    ([_list] call axr_fnc_listView) params ["_first", "", "_rowH", "", "_more"];
    (ctrlPosition _list) params ["_x0", "_y0", "_w", "_h"];
    private _top = _y0 + (_mark - _first) * _rowH;
    private _bottom = (_top + _rowH) min (_y0 + _h);
    _top = _top max _y0;
    _seen = _bottom - _top > pixelH;
    if (_seen) then {
        _strip ctrlSetPosition [_x0 + 2 * pixelW, _top, _w - 2 * pixelW - ([0, [] call axr_fnc_barWidth] select (_more > 0)), _bottom - _top];
        _strip ctrlCommit 0;
    };
};
if (ctrlShown _strip isNotEqualTo _seen) then {_strip ctrlShow _seen};
// the vehicle was destroyed or removed by somebody else
if ((_s get "mode") == "real" && {!alive (_s get "target")}) exitWith {
    _display closeDisplay 2;
    ["STR_axr_veh_gone"] call axr_veh_tell;
};
// axr_fnc_garageOpen made it black until the vehicle stands there
private _black = _s getOrDefault ["black", -1];
if (_black >= 0) then {
    _s set ["black", _black - 1];
    if (_black == 0) then {"axr_veh" cutText ["", "BLACK IN", 0.25]};
};
private _until = _s getOrDefault ["messageUntil", -1];
if (_until > 0 && {diag_tickTime > _until}) then {
    _s set ["messageUntil", -1];
    private _ctrl = _s getOrDefault ["messageCtrl", controlNull];
    _ctrl ctrlSetFade 1;
    _ctrl ctrlCommit 0.5;
};
private _preview = _s get "preview";
if (isNull _preview) exitWith {};
// it hangs still (axr_veh_fnc_spawn), but the game goes on adding the speed of a fall, and the object it hangs on may roll away
private _anchor = _s getOrDefault ["anchor", objNull];
if (!isNull _anchor) then {
    (_s get "place") params ["_at", "_dir", "_up"];
    _preview setVelocity [0, 0, 0];
    _anchor setVelocity [0, 0, 0];
    if ((getPosASL _anchor) vectorDistance _at > 0.001 || {(vectorDir _anchor) vectorDotProduct _dir < 0.99999} || {(vectorUp _anchor) vectorDotProduct _up < 0.99999}) then {
        _anchor setPosASL _at;
        _anchor setVectorDirAndUp [_dir, _up];
    };
};
// nobody is seen sitting down: at once as they sit
if (!is3DEN) then {
    {
        private _move = animationState _x;
        private _n = count _move - 9;
        if (_n > 0 && {(_move select [_n]) == "_settlein"} && {isClass (configFile >> "CfgMovesMaleSdr" >> "States" >> (_move select [0, _n]))}) then {_x switchMove (_move select [0, _n])};
    } forEach crew _preview;
};
(_s get "cam") params ["_distance", "_yaw", "_pitch", "_aim"];
// the window of the loadouts covers the right side: the whole vehicle in the middle of what is left, from wherever the user looked at it
private _beside = 0;
if (!isNull (_s getOrDefault ["loadoutsDisplay", displayNull])) then {
    private _free = safeZoneW - 180 * pixelW * pixelGridNoUIScale * 0.25;
    _distance = 1.15 * (_s get "size") * ((safeZoneW / _free) max 1);
    _yaw = 35;
    _pitch = 10;
    (boundingBoxReal _preview) params ["_low", "_high"];
    _aim = (_low vectorAdd _high) vectorMultiply 0.5;
    // how wide a metre is on the screen, a metre away: measured once
    private _metre = _s getOrDefault ["metre", 0];
    if (_metre == 0) then {
        private _eye = positionCameraToWorld [0, 0, 10];
        private _a = worldToScreen _eye;
        private _b = worldToScreen positionCameraToWorld [1, 0, 10];
        if (_a isNotEqualTo [] && {_b isNotEqualTo []}) then {
            _metre = 10 * abs ((_b select 0) - (_a select 0));
            _s set ["metre", _metre];
        };
    };
    if (_metre > 0) then {_beside = (safeZoneW - _free) / 2 * _distance / _metre};
};
private _around = _yaw + getDirVisual _preview;
private _away = [sin _around * cos _pitch, cos _around * cos _pitch, sin _pitch];
private _aimed = _preview modelToWorldVisualWorld _aim;
private _pos = _aimed vectorAdd (_away vectorMultiply _distance);
// never below the ground or the water
_pos set [2, (_pos select 2) max (0.1 + ((getTerrainHeightASL _pos) max 0))];
private _look = vectorNormalized (_aimed vectorDiff _pos);
private _side = [-(cos _around), sin _around, 0];
_pos = _pos vectorAdd (_side vectorMultiply _beside);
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
