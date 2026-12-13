// Creates the "Mods (x/y)" fields (one per side, shown in place of the direction combo) and the shared
// checklist, and hooks the sort combos, outside clicks and a per-frame UI sync.
params ["_display"];

// Original direction combo positions; in checklist mode the combo is parked off-screen
// (not hidden: ACE re-shows it in several places and fnc_sortPanel still reads its lbValue)
private _dirPos = [ctrlPosition (_display displayCtrl 161), ctrlPosition (_display displayCtrl 171)];
_display setVariable ["axr_cl_dirPos", _dirPos];

private _fields = [0, 1] apply {
    private _side = _x;
    (_dirPos select _side) params ["_x0", "_y0", "_w", "_h"];
    private _back = _display ctrlCreate ["axr_checklist_back", -1];
    private _arrow = _display ctrlCreate ["axr_checklist_arrow", -1];
    private _btn = _display ctrlCreate ["axr_checklist_button", -1];
    _back ctrlSetPosition [_x0, _y0, _w, _h];
    _arrow ctrlSetPosition [_x0 + _w - _h, _y0, _h, _h];
    _btn ctrlSetPosition [_x0, _y0, _w, _h];
    _btn ctrlSetTooltip localize "STR_axr_checklist_buttonTooltip";
    _btn setVariable ["axr_cl_side", _side];
    _btn ctrlAddEventHandler ["ButtonClick", {
        params ["_btn"];
        private _side = _btn getVariable ["axr_cl_side", 0];
        if (axr_cl_listSide == _side) then {
            [ctrlParent _btn] call axr_cl_fnc_closeList;
        } else {
            [ctrlParent _btn, _side] call axr_cl_fnc_openList;
        };
    }];
    {
        _x ctrlShow false;
        _x ctrlCommit 0;
    } forEach [_back, _arrow, _btn];
    [_back, _arrow, _btn]
};
_display setVariable ["axr_cl_fields", _fields];

private _list = _display ctrlCreate ["axr_checklist_list", -1];
_list ctrlShow false;
_list ctrlAddEventHandler ["LBSelChanged", {call axr_cl_fnc_onListSel}];
// Only mouse clicks toggle: swallow the keys that move a listbox selection (arrows, PgUp/Dn, Home/End, Space, Enter)
_list ctrlAddEventHandler ["KeyDown", {(_this select 1) in [200, 208, 201, 209, 199, 207, 203, 205, 57, 28, 156]}];
// Drag lock (see fn_onListSel): released over the list; fn_onFrame covers releases elsewhere
_list ctrlAddEventHandler ["MouseButtonUp", {axr_cl_dragLock = -1}];
_list ctrlAddEventHandler ["KillFocus", {
    params ["_list"];
    if (axr_cl_listSide == -1) exitWith {};
    // a click on the field of the open side is handled by its ButtonClick (toggle); focus moved by a
    // refill while the mouse is over the list must not close it either
    private _btn = (((ctrlParent _list) getVariable ["axr_cl_fields", []]) param [axr_cl_listSide, []]) param [2, controlNull];
    if ([_list, _btn] findIf {!isNull _x && {[_x, getMousePosition] call axr_cl_fnc_isInside}} != -1) exitWith {};
    [ctrlParent _list] call axr_cl_fnc_closeList;
}];
_display setVariable ["axr_cl_list", _list];

// Sort combos: script handler next to ACE's / ACE Arsenal Extended's config onLBSelChanged
{
    (_display displayCtrl _x) ctrlAddEventHandler ["LBSelChanged", {call axr_cl_fnc_onSortChanged}];
} forEach [16, 17]; // IDC_sortLeftTab, IDC_sortRightTab

// Clicks on the 3D area (a static, takes no focus, so no KillFocus) close the list
_display displayAddEventHandler ["MouseButtonDown", {
    params ["_display", "", "_xPos", "_yPos"];
    if (axr_cl_listSide == -1) exitWith {};
    private _hit = [_display getVariable ["axr_cl_list", controlNull]];
    {_hit pushBack (_x select 2)} forEach (_display getVariable ["axr_cl_fields", []]);
    if (_hit findIf {[_x, [_xPos, _yPos]] call axr_cl_fnc_isInside} == -1) then {
        [_display] call axr_cl_fnc_closeList;
    };
}];

// Per frame: deferred jobs + button visibility (ACE shows/hides the sort combos in buttonHide, the loadouts
// screen and the right panel toggles, partly before firing its events). Draw3D like ACE's own camera
// update, because CBA frame functions do not run in 3DEN.
if (!isNil "axr_cl_drawEH") then {removeMissionEventHandler ["Draw3D", axr_cl_drawEH]};
uiNamespace setVariable ["axr_cl_display", _display];
axr_cl_drawEH = addMissionEventHandler ["Draw3D", {call axr_cl_fnc_onFrame}];
