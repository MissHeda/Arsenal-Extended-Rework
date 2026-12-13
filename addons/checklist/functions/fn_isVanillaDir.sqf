// Is a mod directory (as from configSourceModList) the base game or an official BI DLC? Creator DLC are not.
// "" (core config) and "a3" are vanilla too.
// Params: 0: dir <STRING>
params [["_dir", ""]];
if !(_dir isEqualType "") exitWith {true};

private _vanilla = uiNamespace getVariable "axr_cl_vanillaDirs2";
if (isNil "_vanilla") then {
    _vanilla = createHashMapFromArray [["", true], ["a3", true]];
    private _cdlc = ["gm", "vn", "ws", "csla", "spe", "rf", "ef"];
    {
        _x params ["", ["_modDir", ""], ["_isDefault", false]];
        if (_modDir isEqualType "" && {_isDefault isEqualTo true} && {!((toLowerANSI _modDir) in _cdlc)}) then {
            _vanilla set [toLowerANSI _modDir, true];
        };
    } forEach getLoadedModsInfo;
    uiNamespace setVariable ["axr_cl_vanillaDirs2", _vanilla];
};

(toLowerANSI _dir) in _vanilla
