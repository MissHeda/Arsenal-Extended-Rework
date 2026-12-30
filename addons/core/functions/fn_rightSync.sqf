/*
 * axr_fnc_rightSync - shows the option panel for the selected row of the right list
 * (the mounted attachment, or the container item the user clicked).
 * Arguments: 0: class of the selected row <STRING>  1: side <STRING> (default "right"; "veh": the items in the Vehicle Arsenal)
 */
params [["_sel", "", [""]], ["_side", "right"]];
private _st = axr_ars get _side;
if (isNil "_st") exitWith {};
private _mode = _st get "mode";
if (_mode == "" || {_sel == ""}) exitWith {[_side] call axr_fnc_uiShow};
private _m = [_st getOrDefault ["root", "CfgWeapons"], _sel] call axr_fnc_modelOf;
if (isNil "_m") exitWith {[_side] call axr_fnc_uiShow};
private _allowed = (_st getOrDefault ["attAllowed", createHashMap]) get ((_m select 0) get "key");
if (isNil "_allowed" || {count (_allowed select 1) < 2}) exitWith {[_side] call axr_fnc_uiShow};
[_side, _m select 0, _sel, [2, _allowed select 0, _allowed select 1], format ["%1|%2", _mode, _st get "gen"]] call axr_fnc_uiShow;
