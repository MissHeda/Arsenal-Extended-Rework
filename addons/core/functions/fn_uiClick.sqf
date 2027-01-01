/*
 * axr_fnc_uiClick - a value button was pressed (Arsenal Extended: onValueButton + changeCurrentConfig).
 * Arguments: 0: button <CONTROL>
 */
params [["_button", controlNull, [controlNull]]];
private _ars = axr_ars;
if (isNull _button) exitWith {};
private _veh = ((_button getVariable ["axr_cell", []]) param [0, ""]) in ["veh", "vehL"] || {(axr_cat getOrDefault ["side", ""]) == "veh"};   // the Vehicle Arsenal stands alone
if (!_veh && {isNull (_ars getOrDefault ["display", displayNull])}) exitWith {};
private _base = (ctrlIDC _button) - 2;
private _side = "";
private _data = nil;
{
    private _found = ((_ars getOrDefault [_x, createHashMap]) getOrDefault ["cfgOf", createHashMap]) get _base;
    if (!isNil "_found") exitWith {_side = _x; _data = _found};
} forEach (if (_veh) then {["veh", "vehL", "cat"]} else {["left", "right", "cat"]});
if (isNil "_data") exitWith {};
private _st = _ars get _side;
private _rec = _st get "rec";
if (isNil "_rec") exitWith {};
_data params ["_oi", "_optionName", "", "_value", "_kind"];

if (_kind == "textureoptions") exitWith {
    [ace_arsenal_center, _rec get "name", _optionName, _value] call aceax_gearinfo_fnc_setTextureOption;
    [_side] call axr_fnc_uiRefresh;
};
if (((_st get "values") param [_oi, ""]) == _value) exitWith {};

private _always = ((_st get "options") select _oi) select 6;
([_rec, _st get "ids", _oi, _value, [0, 2] select _always, _st get "allowed"] call axr_fnc_find) params ["_target"];
if (_target == "") exitWith {};
[_side, _target] call axr_fnc_uiPick;
