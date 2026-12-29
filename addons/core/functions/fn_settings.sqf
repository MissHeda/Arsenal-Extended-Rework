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
    ["axr_whitelistGroup", ""], ["axr_blacklistAuto", ""], ["axr_blacklistGroup", ""],
    ["axr_showIcon", true], ["axr_showLabel", true], ["axr_showTick", false], ["axr_showBorder", true], ["axr_showStripes", true], ["axr_imageScale", 1.2], ["axr_keepSort", true], ["axr_rememberSort", false], ["axr_sortPerTab", false], ["axr_searchAll", true], ["axr_catOneClick", false], ["axr_zeus", true], ["axr_zeusObjects", false], ["axr_debug", false]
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
["axr_keepSort", "CHECKBOX", true, _subArsenal] call _fnc_add;
["axr_rememberSort", "CHECKBOX", false, _subArsenal] call _fnc_add;   // the name is older than axr_keepSort: stored values count
["axr_sortPerTab", "CHECKBOX", false, _subArsenal] call _fnc_add;
["axr_showIcon", "CHECKBOX", true, _subArsenal] call _fnc_add;
["axr_showLabel", "CHECKBOX", true, _subArsenal] call _fnc_add;
["axr_showTick", "CHECKBOX", false, _subArsenal] call _fnc_add;
["axr_showBorder", "CHECKBOX", true, _subArsenal] call _fnc_add;
["axr_showStripes", "CHECKBOX", true, _subArsenal] call _fnc_add;
["axr_searchAll", "CHECKBOX", true, _subArsenal] call _fnc_add;
["axr_catOneClick", "CHECKBOX", false, _subArsenal] call _fnc_add;
// a new name: values stored for the earlier axr_pictureScale (removed in between) do not count
["axr_imageScale", "SLIDER", [0.7, 2, 1.2, 0, true], _subArsenal] call _fnc_add;
["axr_enableIngame", "CHECKBOX", true, _subOther] call _fnc_add;
["axr_zeus", "CHECKBOX", true, _subOther, {if (missionNamespace getVariable ["axr_zeusUp", false]) then {[] call axr_fnc_zeus}}] call _fnc_add;
["axr_zeusObjects", "CHECKBOX", false, _subOther] call _fnc_add;
["axr_debug", "CHECKBOX", false, _subOther] call _fnc_add;
["axr_enableAuto", "CHECKBOX", true, _subAuto, {call axr_fnc_autoApply}] call _fnc_add;
["axr_whitelistGroup", "EDITBOX", "", _subAuto, {call axr_fnc_autoApply}] call _fnc_add;
["axr_blacklistAuto", "EDITBOX", "", _subAuto, {call axr_fnc_autoApply}] call _fnc_add;
["axr_blacklistGroup", "EDITBOX", "", _subAuto, {call axr_fnc_autoApply}] call _fnc_add;
