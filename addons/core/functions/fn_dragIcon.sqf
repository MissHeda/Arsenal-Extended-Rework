/*
 * axr_fnc_dragIcon - one frame of the mouse pointer over a width grip (called by axr_fnc_tick): the pointer turns into
 * a double arrow (CfgWrapperUI, axr_resize) while it is over a grip and while one is dragged, and the grip gets a light strip.
 * Only a map control's pointer can be changed by a script, so the grips are see-through map controls; while dragging
 * the grip covers the whole screen, or the pointer would turn back beside it.
 */
private _ars = axr_ars;
private _mark = _ars getOrDefault ["gripMark", controlNull];
if (isNull _mark) exitWith {};
private _drag = _ars getOrDefault ["drag", []];
private _dragged = if (_drag isEqualTo []) then {controlNull} else {_ars getOrDefault ["gripW" + (_drag param [1, ""]), controlNull]};
private _was = _ars getOrDefault ["gripFull", controlNull];
private _full = [safeZoneX, safeZoneY, safeZoneW, safeZoneH];
if (_was isNotEqualTo _dragged && {!isNull _was}) then {
    // let go: back to its strip
    _was ctrlSetPosition (_was getVariable ["axr_strip", [0, 0, 0, 0]]);
    _was ctrlCommit 0;
};
if (!isNull _dragged && {ctrlPosition _dragged isNotEqualTo _full}) then {
    _dragged ctrlSetPosition _full;
    _dragged ctrlCommit 0;
};
_ars set ["gripFull", _dragged];
getMousePosition params ["_px", "_py"];
private _hot = controlNull;
{
    private _grip = _ars getOrDefault [_x, controlNull];
    if (isNull _grip) then {continue};
    (_grip getVariable ["axr_strip", [0, 0, 0, 0]]) params ["_gx", "_gy", "_gw", "_gh"];
    private _over = if (isNull _dragged) then {
        ctrlShown _grip && {_px >= _gx} && {_px <= _gx + _gw} && {_py >= _gy} && {_py <= _gy + _gh}
    } else {
        _grip isEqualTo _dragged
    };
    if (_over) then {_hot = _grip};
    if (_over isNotEqualTo (_grip getVariable ["axr_over", false])) then {
        _grip setVariable ["axr_over", _over];
        _grip ctrlMapCursor ["", ["Arrow", "axr_resize"] select _over];
    };
} forEach ["gripWleft", "gripWright"];
_ars set ["hover", _hot];
if (isNull _hot) then {
    if (ctrlShown _mark) then {_mark ctrlShow false};
} else {
    _mark ctrlSetPosition (_hot getVariable ["axr_strip", [0, 0, 0, 0]]);
    _mark ctrlCommit 0;
    if (!ctrlShown _mark) then {_mark ctrlShow true};
};
