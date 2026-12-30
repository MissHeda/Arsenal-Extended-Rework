/*
 * axr_veh_fnc_selLeft - a row of the left list was chosen.
 * Arguments: 0: list <CONTROL>  1: row <NUMBER>
 */
params ["_list", "_row"];
if (isNil "axr_veh_s" || {axr_veh_s get "filling"} || {_row < 0}) exitWith {};
private _class = _list lbData _row;
if (_class != "" && {_class != typeOf (axr_veh_s get "preview")}) then {["pick", ["class", _class]] call axr_veh_fnc_later};
