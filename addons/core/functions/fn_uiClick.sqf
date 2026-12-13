/*
 * axr_fnc_uiClick - a value button was pressed (Arsenal Extended: onValueButton + changeCurrentConfig).
 * Arguments: 0: button <CONTROL>
 */
params [["_button", controlNull, [controlNull]]];
private _ars = axr_ars;
private _display = _ars getOrDefault ["display", displayNull];
if (isNull _display || {isNull _button}) exitWith {};
private _base = (ctrlIDC _button) - 2;
private _side = "left";
private _data = ((_ars get "left") get "cfgOf") get _base;
if (isNil "_data") then {
    _side = "right";
    _data = ((_ars get "right") get "cfgOf") get _base;
};
if (isNil "_data") exitWith {};
private _st = _ars get _side;
private _rec = _st get "rec";
if (isNil "_rec") exitWith {};
_data params ["_oi", "_optionName", "", "_value", "_kind"];

if (_kind == "textureoptions") exitWith {
    if !(_button getVariable ["axr_ok", true]) exitWith {[_display, localize "STR_axr_tip_requires"] call ace_arsenal_fnc_message};
    [ace_arsenal_center, _rec get "name", _optionName, _value] call aceax_gearinfo_fnc_setTextureOption;
    [_side] call axr_fnc_uiRefresh;
};
if (((_st get "values") param [_oi, ""]) == _value) exitWith {};

private _always = ((_st get "options") select _oi) select 6;
([_rec, _st get "ids", _oi, _value, [0, 2] select _always, _st get "allowed"] call axr_fnc_find) params ["_target"];
if (_target == "") exitWith {
    [_display, localize "STR_axr_tip_none"] call ace_arsenal_fnc_message;
};
[_side, _target] call axr_fnc_uiPick;
