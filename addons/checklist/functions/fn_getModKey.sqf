// Mod key of an arsenal row class (fn_configMod: source addons of the class, vanilla wins over patching mods).
// Params: 0: class <STRING>, 1: kind <STRING> "" | "face" | "voice" | "insignia"
params [["_class", ""], ["_kind", ""]];

private _root = 0;
if (_kind == "insignia") then {
    _root = (missionNamespace getVariable ["ace_arsenal_insigniaCache", createHashMap]) getOrDefault [_class, 0];
    if (isNil "_root" || {!(_root isEqualType 0)}) then {_root = 0};
};
// Campaign / mission insignia (root 1 / 2) belong to no loaded mod: key "" = not listed, never filtered
if (_root > 0) exitWith {""};

private _cache = uiNamespace getVariable "axr_cl_classCache";
if (isNil "_cache") then {
    _cache = createHashMap;
    uiNamespace setVariable ["axr_cl_classCache", _cache];
};

_cache getOrDefaultCall [format ["%1|%2|%3", _kind, _root, _class], {
    private _cfg = configNull;
    switch (_kind) do {
        case "face": {
            private _type = ((missionNamespace getVariable ["ace_arsenal_faceCache", createHashMap]) getOrDefault [_class, []]) param [2, "Man_A3"];
            _cfg = configFile >> "CfgFaces" >> _type >> _class;
        };
        case "voice": {_cfg = configFile >> "CfgVoice" >> _class};
        case "insignia": {_cfg = ([configFile, campaignConfigFile, missionConfigFile] select (0 max _root min 2)) >> "CfgUnitInsignia" >> _class};
        default {
            private _roots = ["CfgWeapons", "CfgMagazines", "CfgGlasses", "CfgVehicles"];
            private _i = _roots findIf {isClass (configFile >> _x >> _class)};
            if (_i != -1) then {_cfg = configFile >> (_roots select _i) >> _class};
        };
    };
    private _key = ([_cfg] call axr_cl_fnc_configMod) param [0, ""];
    if (isNil "_key" || {!(_key isEqualType "")}) then {_key = "#vanilla"};
    _key
}, true]
