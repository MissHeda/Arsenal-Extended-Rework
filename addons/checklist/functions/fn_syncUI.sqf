// Shows the "Mods (x/y)" field instead of the direction combo while checklist mode is on and ACE shows the
// sort combo; otherwise hides it and closes the list of that side. The direction combo stays parked for as
// long as checklist mode is selected (also while ACE hides the combos), so it never flashes when ACE
// re-shows them; it goes back only when the mode changes.
params ["_display"];
private _fields = _display getVariable ["axr_cl_fields", []];
private _dirPos = _display getVariable ["axr_cl_dirPos", []];
if (_fields isEqualTo [] || {_dirPos isEqualTo []}) exitWith {};
private _parked = _display getVariable ["axr_cl_parked", [false, false]];

{
    private _side = _forEachIndex;
    private _sortCtrl = _display displayCtrl ([16, 17] select _side);
    private _own = [_sortCtrl] call axr_cl_fnc_isOwnSort;

    if (_own isNotEqualTo (_parked select _side)) then {
        private _dirCtrl = _display displayCtrl ([161, 171] select _side);
        _dirCtrl ctrlSetPosition ([_dirPos select _side, [-10, -10]] select _own);
        _dirCtrl ctrlCommit 0;
        _parked set [_side, _own];
    };

    // fade too: buttonHide re-shows the right combo while TOGGLE_RIGHT_PANEL_HIDE left it faded out
    private _show = _own && {ctrlShown _sortCtrl} && {ctrlFade _sortCtrl < 1};
    if (_show isEqualTo ctrlShown (_x select 2)) then {continue};

    if (_show) then {
        if (isNil "axr_cl_mods") then {call axr_cl_fnc_buildModList};
        [_display] call axr_cl_fnc_updateButtons;
    } else {
        if (axr_cl_listSide == _side) then {[_display] call axr_cl_fnc_closeList};
    };
    {_x ctrlShow _show} forEach _x;
} forEach _fields;

_display setVariable ["axr_cl_parked", _parked];
