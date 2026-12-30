/*
 * axr_veh_fnc_mouse - camera: left button moves, right button turns, wheel zooms, as in the ACE Arsenal. The steps grow with the vehicle.
 * Arguments: 0: event <STRING> "down", "up", "move", "wheel", "double"  1: its arguments <ARRAY>
 */
params ["_event", "_args"];
if (isNil "axr_veh_s" || {isNull (axr_veh_s get "preview")}) exitWith {};
private _s = axr_veh_s;
private _mouse = _s get "mouse";
private _cam = _s get "cam";
private _preview = _s get "preview";
switch (_event) do {
    case "down": {
        _args params ["", "_button", "_x0", "_y0"];
        if (_button > 1) exitWith {};
        // the panels lie over the picture; only a drag that begins on the vehicle moves the camera
        if !(_s getOrDefault ["over", true]) exitWith {};
        _mouse set [_button, [_x0, _y0]];
    };
    case "up": {
        if ((_args select 1) < 2) then {_mouse set [_args select 1, []]};
    };
    case "move": {
        _args params ["", "_x1", "_y1", ["_over", true]];
        _s set ["over", _over];
        (boundingBoxReal _preview) params ["_low", "_high"];
        (_mouse select 0) params ["_xl", "_yl"];
        if (!isNil "_xl") then {
            private _sign = [1, -1] select (missionNamespace getVariable ["ace_arsenal_camInverted", false]);
            private _scale = 0.8 * (_cam select 0) * _sign;
            private _yaw = _cam select 1;
            (_cam select 3) params ["_ax", "_ay", "_az"];
            private _dx = (_x1 - _xl) * _scale;
            _cam set [3, [
                (_low select 0) max (_ax + _dx * cos _yaw) min (_high select 0),
                (_low select 1) max (_ay - _dx * sin _yaw) min (_high select 1),
                (_low select 2) max (_az + (_y1 - _yl) * _scale) min (_high select 2)
            ]];
            _mouse set [0, [_x1, _y1]];
        };
        (_mouse select 1) params ["_xr", "_yr"];
        if (!isNil "_xr") then {
            _cam set [1, (_cam select 1) + (_x1 - _xr) * 270];
            _cam set [2, ((_cam select 2) + (_y1 - _yr) * 75) max -89 min 89];
            _mouse set [1, [_x1, _y1]];
        };
    };
    // on somebody of the crew: into the ACE Arsenal with them
    case "double": {
        _args params ["", "_button", "_x0", "_y0"];
        if (_button != 0) exitWith {};
        private _near = [];
        {
            _x params ["_unit", "_role", "_index", "_path"];
            private _at = worldToScreen (_unit modelToWorldVisual (_unit selectionPosition "head"));
            if (_at isNotEqualTo [] && {getNumber (configOf _unit >> "isUAV") == 0}) then {
                _near pushBack [_at distance2D [_x0, _y0], _forEachIndex, [typeOf _unit, toLowerANSI _role, _index, _path]];
            };
        } forEach fullCrew _preview;
        _near sort true;
        if (_near isNotEqualTo [] && {(_near select 0 select 0) < 0.08}) then {
            _mouse set [0, []];
            ["pick", ["dress", _near select 0 select 2]] call axr_veh_fnc_later;
        };
    };
    case "wheel": {
        private _size = _s get "size";
        _cam set [0, (_cam select 0) * (0.9 ^ (_args select 1)) max (0.15 * _size) min (3 * _size)];
    };
};
