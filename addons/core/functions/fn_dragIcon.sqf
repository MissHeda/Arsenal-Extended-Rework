/*
 * axr_fnc_dragIcon - one frame of the drag symbol (called by axr_fnc_tick). The game cannot change the mouse pointer
 * outside a map control, so a double arrow (the Eden Editor's scale cursor) sits beside the pointer while it is over a
 * layout grip or a grip is being dragged: <-> for a list width, an up-down arrow for a panel height.
 */
private _ars = axr_ars;
private _icon = _ars getOrDefault ["dragIcon", controlNull];
if (isNull _icon) exitWith {};
private _drag = _ars getOrDefault ["drag", []];
private _kind = "";
// none on ACE's loadout screen (no grips there)
if !(_ars getOrDefault ["loadouts", false]) then {
    if (_drag isNotEqualTo []) then {
        _kind = _drag param [0, ""];
    } else {
        private _hover = _ars getOrDefault ["hover", controlNull];
        // MouseExit may not come when a grip is hidden or moved away under a resting pointer: the pointer must be in it
        if (!isNull _hover && {ctrlShown _hover} && {axr_enableLayout}) then {
            getMousePosition params ["_px", "_py"];
            ctrlPosition _hover params ["_gx", "_gy", "_gw", "_gh"];
            if (_px >= _gx && {_px <= _gx + _gw} && {_py >= _gy} && {_py <= _gy + _gh}) then {
                _kind = (_hover getVariable ["axr_grip", []]) param [0, ""];
            };
        };
    };
};
if !(_kind in ["w", "h"]) exitWith {if (ctrlShown _icon) then {_icon ctrlShow false}};
if (_kind isNotEqualTo (_icon getVariable ["axr_kind", ""])) then {
    _icon setVariable ["axr_kind", _kind];
    _icon ctrlSetText (["\a3\3den\data\cfgwrapperui\cursors\3dentransformscale0_ca.paa",
        "\a3\3den\data\cfgwrapperui\cursors\3dentransformscale90_ca.paa"] select (_kind == "w"));
};
// above and right of the pointer's tip: not under it (it would take the mouse) and not where the tooltip opens
getMousePosition params ["_mx", "_my"];
private _s = 28;
_icon ctrlSetPosition [_mx + 8 * pixelW, _my - (_s + 4) * pixelH, _s * pixelW, _s * pixelH];
_icon ctrlCommit 0;
if (!ctrlShown _icon) then {_icon ctrlShow true};
