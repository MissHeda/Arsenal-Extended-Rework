/*
 * axr_veh_fnc_variant - a value was clicked in the option panel below the items: the marked row becomes that variant. A row with an amount stays, the
 * variant then gets one of its own (as axr_fnc_uiPick in a container of the Arsenal).
 * Arguments: 0: class <STRING>
 */
params ["_class"];
if (isNil "axr_veh_s") exitWith {};
private _s = axr_veh_s;
private _list = (_s get "display") displayCtrl 15;
private _row = lnbCurSelRow _list;
if (_row < 0) exitWith {};
private _there = -1;
for "_i" from 0 to ((lnbSize _list) select 0) - 1 do {
    if ((_list lnbData [_i, 0]) == _class) exitWith {_there = _i};
};
if (_there >= 0) exitWith {_list lnbSetCurSelRow _there};
if (parseNumber trim (_list lnbText [_row, 2]) > 0) exitWith {
    _s set ["pickClass", _class];
    ["fillRight"] call axr_veh_fnc_later;
};
private _cfg = [_class] call axr_veh_fnc_cargo;
private _name = getText (_cfg >> "displayName");
_list lnbSetText [[_row, 1], _name];
_list lnbSetData [[_row, 0], _class];
_list lnbSetPicture [[_row, 0], getText (_cfg >> "picture")];
_list lnbSetTooltip [[_row, 0], format ["%1\n%2\n%3", _name, _class, ([_cfg] call axr_cl_fnc_configMod) select 1]];
private _table = _s get "table";
_table set ["rowGen", (_table getOrDefault ["rowGen", 0]) + 1];
