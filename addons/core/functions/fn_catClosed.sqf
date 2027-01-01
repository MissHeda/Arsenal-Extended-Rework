/*
 * axr_fnc_catClosed - the catalogue is gone (closed, or the loadout screen took its place: a second child display replaces the
 * first one without an Unload event, axr_fnc_catTick notices). Clears its state and puts the text axr_fnc_catRead took out
 * back into ACE's search bar: in the next frame, or when ACE's interface is there again, because that can fill lists.
 * Arguments: 0: the Arsenal closes as well <BOOL> (default false): now, also what was still waiting
 */
params [["_last", false, [false]]];
private _ars = axr_ars;
if (count axr_cat > 0) then {
    if (!isNil "axr_cl_listSide") then {axr_cl_listSide = -1};   // its checklist goes with the window
    private _side = axr_cat get "side";
    axr_cat = createHashMap;
    _ars deleteAt "cat";
    _ars deleteAt "hover";
    if (_side == "veh") exitWith {
        _ars deleteAt "catDataveh";
        if (!_last && {!isNil "axr_veh_s"}) then {ctrlSetFocus ((axr_veh_s get "display") displayCtrl 13)};
    };
    _ars set ["catBack", _side];
};
if (!_last) exitWith {};
if (!isNil "axr_cl_paused") then {   // the lists go with the Arsenal: nothing to filter again
    axr_cl_paused = false;
    axr_cl_skipped = [false, false];
};
private _side = _ars get "catBack";
if (isNil "_side") exitWith {};
_ars deleteAt "catBack";
[_side, true] call axr_fnc_catSearch;   // the display is still there while ACE closes it; without one this does nothing
