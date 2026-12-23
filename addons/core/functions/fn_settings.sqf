/*
 * axr_fnc_settings - CBA settings (preInit). Every feature has its own switch.
 * Defaults are set first so that code running before CBA has initialised the settings finds values.
 * The window in the Arsenal (fn_setOpen) shows the same settings in the same order. A change takes effect in the
 * open Arsenal through axr_fnc_tick / axr_fnc_liveApply, which compare the values. The window hands its changes
 * to CBA when it or the Arsenal closes (axr_fnc_setFlush).
 */
{
    _x params ["_name", "_default"];
    if (isNil _name) then {missionNamespace setVariable [_name, _default]};
} forEach [
    ["axr_enableArsenal", true], ["axr_enableRightPanel", true], ["axr_enableContainerGroups", true],
    ["axr_enableAuto", true], ["axr_enableChecklist", true], ["axr_enableIngame", true],
    ["axr_blacklistAuto", ""], ["axr_blacklistGroup", ""], ["axr_rememberVariant", true],
    ["axr_rowIcon", true], ["axr_rowLabel", false], ["axr_textScale", 1], ["axr_pictureScale", 1], ["axr_enableLayout", true], ["axr_enableLoadouts", true], ["axr_debug", false]
];

private _cat = localize "STR_axr_category";
private _fnc_add = {
    params ["_name", "_type", "_value", ["_sub", ""], ["_script", {}]];
    [
        _name, _type,
        [localize ("STR_axr_set_" + _name), localize ("STR_axr_set_" + _name + "_tip")],
        [_cat, _sub], _value, 0, _script
    ] call CBA_fnc_addSetting;
};
private _subArsenal = localize "STR_axr_sub_arsenal";
private _subAuto = localize "STR_axr_sub_auto";
private _subOther = localize "STR_axr_sub_other";

["axr_enableArsenal", "CHECKBOX", true, _subArsenal] call _fnc_add;
["axr_enableRightPanel", "CHECKBOX", true, _subArsenal] call _fnc_add;
["axr_enableContainerGroups", "CHECKBOX", true, _subArsenal] call _fnc_add;
["axr_enableChecklist", "CHECKBOX", true, _subArsenal] call _fnc_add;
["axr_rememberVariant", "CHECKBOX", true, _subArsenal] call _fnc_add;
["axr_rowIcon", "CHECKBOX", true, _subArsenal] call _fnc_add;
["axr_rowLabel", "CHECKBOX", false, _subArsenal] call _fnc_add;
["axr_textScale", "SLIDER", [0.7, 1.5, 1, 0, true], _subArsenal] call _fnc_add;
["axr_pictureScale", "SLIDER", [0.7, 2, 1, 0, true], _subArsenal] call _fnc_add;
["axr_enableLayout", "CHECKBOX", true, _subArsenal] call _fnc_add;
["axr_enableLoadouts", "CHECKBOX", true, _subArsenal] call _fnc_add;
["axr_enableAuto", "CHECKBOX", true, _subAuto, {call axr_fnc_autoApply}] call _fnc_add;
["axr_blacklistAuto", "EDITBOX", "", _subAuto, {call axr_fnc_autoApply}] call _fnc_add;
["axr_blacklistGroup", "EDITBOX", "", _subAuto, {call axr_fnc_autoApply}] call _fnc_add;
["axr_enableIngame", "CHECKBOX", true, _subOther] call _fnc_add;
["axr_debug", "CHECKBOX", false, _subOther] call _fnc_add;
