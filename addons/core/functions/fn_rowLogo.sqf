/*
 * axr_fnc_rowLogo - the logo ACE shows on the right of an item in the left list, for items in a container; its setting "mod icons" (off, mod, DLC)
 * counts here too. Cached for the game.
 * Arguments: 0: class <STRING>  1: ACE's setting <NUMBER>      Return: picture <STRING>, "" for none
 */
params [["_cls", "", [""]], ["_mode", 1, [0]]];
if (_cls == "" || {!(_mode in [1, 2])}) exitWith {""};
if (isNil "axr_logos") then {axr_logos = createHashMap};
axr_logos getOrDefaultCall [toLowerANSI _cls + str _mode, {
    private _roots = ["CfgWeapons", "CfgMagazines", "CfgVehicles", "CfgGlasses"];
    private _root = _roots findIf {isClass (configFile >> _x >> _cls)};
    if (_root < 0) then {""} else {
        private _cfg = configFile >> (_roots select _root) >> _cls;
        if (_mode == 1) then {
            private _addon = _cfg call ace_common_fnc_getAddon;
            if (_addon == "") then {""} else {(modParams [_addon, ["logo"]]) param [0, ""]}
        } else {
            private _dlc = (_cfg call ace_common_fnc_getDLC) param [0, ""];
            if (_dlc == "") then {""} else {getText (configFile >> "CfgMods" >> _dlc >> "logo")}
        }
    }
}, true]
