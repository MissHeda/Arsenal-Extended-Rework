// Mod directory (as from configSourceModList) -> [key, display name, logo]. Cached per game session.
// Key = mod name, lower case, leading "@" and a trailing version ("3.21.4", "v3.20.0") removed, so the
// same mod keeps its key whether it is loaded from the Workshop folder (dir = item ID), an @folder or a
// dev build (dir = "build"/"release"). Without a mod.cpp name the key falls back to the dir.
// Base game + official BI DLC = "#vanilla" (axr_cl_fnc_isVanillaDir); Creator DLC are listed as their own mods.
params [["_dir", ""]];
if !(_dir isEqualType "") then {_dir = ""};

private _cache = uiNamespace getVariable "axr_cl_dirCache";
if (isNil "_cache") then {
    _cache = createHashMap;
    uiNamespace setVariable ["axr_cl_dirCache", _cache];
};

// Not getOrDefaultCall with exitWith inside its code: exitWith there most likely does not hand its value back (nil).
// The vanilla branch was the only such exitWith, and a nil key for vanilla items explains the 1.2.13/1.2.14 bug:
// never filtered, no "Vanilla" row, a row formatted from nil ("any"). call {} returns exitWith values as expected.
private _lower = toLowerANSI _dir;
private _info = _cache get _lower;
if (!isNil "_info") exitWith {_info};

_info = call {
    if ([_dir] call axr_cl_fnc_isVanillaDir) exitWith {
        (modParams ["A3", ["logoSmall", "logo"]]) params [["_small", ""], ["_big", ""]];
        ["#vanilla", localize "STR_axr_checklist_vanilla", [_small, _big] select (_small == "")]
    };

    (modParams [_dir, ["name", "logoSmall", "logo"]]) params [["_name", ""], ["_small", ""], ["_big", ""]];
    if (!(_name isEqualType "") || {_name == ""}) then {_name = _dir};

    private _fnc_norm = {
        private _s = (toLower _this) regexReplace ["^@+", ""];
        _s = _s regexReplace ["[\s_-]*[(\[]?v?\d+(\.\d+)+[a-z0-9.-]*[)\]]?\s*$", ""];
        trim _s
    };
    private _key = _name call _fnc_norm;
    if (_key == "") then {_key = _dir call _fnc_norm};
    if (_key == "") then {_key = toLowerANSI _dir};

    [_key, _name, [_small, _big] select (_small == "")]
};
_cache set [_lower, _info];
_info
