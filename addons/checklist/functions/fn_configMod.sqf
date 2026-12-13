// Owning mod of a config class -> [key, display name, logo] (fn_dirInfo). Cached per game session.
// Keyed on the class's source addons (configSourceAddonList), never on its display name. Like ACE's
// ace_common_fnc_getAddon the first source addon names the mod, with one exception: when any source addon is
// vanilla, the class is vanilla. Vanilla never patches mod classes, but mods patch vanilla ones (ACE realistic
// names, CBA rails, ...): those patches change names and stats, not where the class comes from. Without that,
// a patched vanilla weapon was counted for the patching mod and "Vanilla" unticked did not hide it.
// Params: 0: config <CONFIG>
params [["_cfg", configNull]];
if !(_cfg isEqualType configNull) then {_cfg = configNull};

private _cache = uiNamespace getVariable "axr_cl_cfgCache";
if (isNil "_cache") then {
    _cache = createHashMap;
    uiNamespace setVariable ["axr_cl_cfgCache", _cache];
};
private _addonDirs = uiNamespace getVariable "axr_cl_addonDirs";
if (isNil "_addonDirs") then {
    _addonDirs = createHashMap;
    uiNamespace setVariable ["axr_cl_addonDirs", _addonDirs];
};

_cache getOrDefaultCall [str _cfg, {
    private _dirs = [];
    if (!isNull _cfg) then {
        _dirs = (configSourceAddonList _cfg) apply {
            private _addon = _x;
            _addonDirs getOrDefaultCall [toLowerANSI _addon, {
                (configSourceModList (configFile >> "CfgPatches" >> _addon)) param [0, ""]
            }, true]
        };
    };
    private _dir = _dirs param [0, ""];
    private _vanilla = _dirs findIf {[_x] call axr_cl_fnc_isVanillaDir};
    if (_vanilla != -1) then {_dir = _dirs select _vanilla};
    private _info = [_dir] call axr_cl_fnc_dirInfo;
    if (isNil "_info" || {!(_info isEqualTypeArray ["", "", ""])}) then {
        _info = ["#vanilla", localize "STR_axr_checklist_vanilla", ""];
    };
    _info
}, true]
