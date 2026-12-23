/*
 * axr_fnc_loSaved - ace_arsenal_onLoadoutSave: ACE puts the saved loadout into the list whatever category is open;
 * when it belongs to another one the list is filled again.
 */
private _lo = axr_lo;
if (isNull (_lo getOrDefault ["display", displayNull])) exitWith {};
[] call axr_fnc_loSync;
if ((missionNamespace getVariable ["ace_arsenal_currentLoadoutsTab", -1]) != 402) exitWith {};
private _name = toLower (call axr_fnc_loSelected);
private _view = _lo get "view";
if (_view != "*" && {(((_lo get "of") getOrDefault [_name, ["", ""]]) select 1) isNotEqualTo _view}) then {[] call axr_fnc_loFill};
