// Fills the checklist of the open side (axr_cl_listSide). lbValue: -1 = check all, -2 = uncheck all,
// -3 = "Sort mods together", -4 = "Sort ascending", -5 = "Include favorites", -6 = "Sync left and right panel",
// -9 = separator (no action), 0 = mod row (data = mod key).
params ["_list"];
axr_cl_ignoreSel = true;
lbClear _list;

{
    _x params ["_value", "_text", ["_tooltip", ""]];
    private _i = _list lbAdd localize _text;
    _list lbSetValue [_i, _value];
    if (_tooltip != "") then {_list lbSetTooltip [_i, localize _tooltip]};
} forEach [
    [-1, "STR_axr_checklist_checkAll"],
    [-2, "STR_axr_checklist_uncheckAll"],
    [-3, "STR_axr_checklist_grouped", "STR_axr_checklist_groupedTooltip"],
    [-4, "STR_axr_checklist_ascending", "STR_axr_checklist_ascendingTooltip"],
    [-5, "STR_axr_checklist_favorites", "STR_axr_checklist_favoritesTooltip"],
    [-6, "STR_axr_checklist_sync", "STR_axr_checklist_syncTooltip"]
];

// Separator between the settings and the mods: an empty row, clicks on it do nothing (fn_onListSel).
// Not a drawn line: a listbox row has no line style, and a picture would only be a square icon.
private _i = _list lbAdd "";
_list lbSetValue [_i, -9];

{
    _x params ["_key", "_name", "_logo", "_count"];
    _i = _list lbAdd format ["%1 (%2)", _name, _count];
    _list lbSetData [_i, _key];
    _list lbSetValue [_i, 0];
    _list lbSetPictureRight [_i, _logo];
    if (_key == "#vanilla") then {_list lbSetTooltip [_i, localize "STR_axr_checklist_vanillaTooltip"]};
} forEach axr_cl_mods;

[_list] call axr_cl_fnc_updatePictures;
_list lbSetCurSel -1;
axr_cl_ignoreSel = false;
