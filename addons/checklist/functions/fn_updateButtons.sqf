// Sets the text "Mods (checked/total)" on the field of each side, counted with that side's checklist.
params ["_display"];
private _mods = missionNamespace getVariable ["axr_cl_mods", []];
{
    private _unchecked = axr_cl_unchecked select _forEachIndex;
    private _checked = {!((_x select 0) in _unchecked)} count _mods;
    (_x select 2) ctrlSetText format [localize "STR_axr_checklist_button", _checked, count _mods];
} forEach (_display getVariable ["axr_cl_fields", []]);
