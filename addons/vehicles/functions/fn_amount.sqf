/*
 * axr_veh_fnc_amount - more or less of the marked item in the cargo, five with Shift; the bar below shows how full the vehicle is.
 * Arguments: 0: 1 more, -1 less, 0 only the bar <NUMBER>
 */
params [["_by", 0]];
if (isNil "axr_veh_s") exitWith {};
private _s = axr_veh_s;
private _display = _s get "display";
private _list = _display displayCtrl 15;
private _record = _s get "record";
if (_by != 0) then {
    private _row = lnbCurSelRow _list;
    if (_row < 0 || {_row >= (lnbSize _list) select 0}) exitWith {};
    private _class = _list lnbData [_row, 0];
    private _kind = _list lnbValue [_row, 0];
    if (_s get "shift") then {_by = _by * 5};
    ["cargo", _kind, _class, _by] call axr_veh_fnc_pick;
    ((_record get "cargo") select _kind) params ["_classes", "_amounts"];
    private _n = _amounts param [_classes findIf {_x == _class}, 0];
    if (_classes findIf {_x == _class} < 0) then {_n = 0};
    _list lnbSetText [[_row, 2], [_n] call axr_veh_fnc_number];
    {_list lnbSetColor [[_row, _x], [1, 1, 1, [1, 0.5] select (_n == 0)]]} forEach [1, 2];
};
private _mass = 0;
{
    _x params ["_classes", "_amounts"];
    {_mass = _mass + (_amounts select _forEachIndex) * ([_x] call axr_fnc_itemMass)} forEach _classes;
} forEach (_record get "cargo");
private _room = (([typeOf (_s get "preview")] call axr_veh_fnc_info) get "values") select 4;
private _bar = _display displayCtrl 7 controlsGroupCtrl 701;
private _full = [_mass / (_room max 1), 1] select (_room <= 0 && {_mass > 0});
_bar progressSetPosition (_full min 1);
// more than fits is possible, as in the editor: shown in red
_bar ctrlSetTextColor ([[1, 1, 1, 0.3], [0.9, 0.2, 0.1, 0.6]] select (_full > 1));
(_display displayCtrl 7 controlsGroupCtrl 702) ctrlSetText format ["%1 / %2   (%3%4)", round _mass, round _room, round (100 * _full), "%"];
