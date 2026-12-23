/*
 * axr_fnc_loAssign - a category was chosen in the "category" field: the selected loadout moves there at once. With a
 * new name typed (or nothing selected) it counts for the next "Save" (axr_fnc_loSync).
 * Arguments: 0: field <CONTROL>  1: row <NUMBER>
 */
params ["_combo", "_row"];
private _lo = axr_lo;
if (_lo getOrDefault ["quiet", false] || {_row < 0} || {(missionNamespace getVariable ["ace_arsenal_currentLoadoutsTab", -1]) != 402}) exitWith {};
private _name = call axr_fnc_loSelected;
if (_name == "" || {(toLower _name) isNotEqualTo (toLower ctrlText ((_lo get "display") displayCtrl 303))}) exitWith {_lo set ["comboCat", _combo lbData _row]};
[_name, _combo lbData _row] call axr_fnc_loSet;
