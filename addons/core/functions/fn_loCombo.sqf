/*
 * axr_fnc_loCombo - fills the "category" field: shows the selected loadout's category; with none selected the one that
 * is open on the left, which is where a new loadout goes.
 */
private _lo = axr_lo;
private _combo = _lo getOrDefault ["combo", controlNull];
if (isNull _combo) exitWith {};
private _name = call axr_fnc_loSelected;
private _cat = if (_name == "") then {
    private _view = _lo get "view";
    ["", _view] select (_view != "*")
} else {
    ((_lo get "of") getOrDefault [toLower _name, ["", ""]]) select 1
};
_lo set ["comboCat", _cat];
_lo set ["quiet", true];
lbClear _combo;
{
    private _i = _combo lbAdd ([_x, localize "STR_axr_lo_none"] select (_x == ""));
    _combo lbSetData [_i, _x];
    if (_x isEqualTo _cat) then {_combo lbSetCurSel _i};
} forEach ([""] + (_lo get "cats"));
_lo set ["quiet", false];
