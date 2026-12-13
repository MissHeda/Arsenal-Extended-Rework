// Closes the mod checklist.
params ["_display"];
axr_cl_listSide = -1;
private _list = _display getVariable ["axr_cl_list", controlNull];
if (!isNull _list) then {_list ctrlShow false};
