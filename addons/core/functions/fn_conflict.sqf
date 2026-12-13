/*
 * axr_fnc_conflict - is the original "ACE3 Arsenal Extended - Core" loaded next to this mod?
 * Both provide the aceax_* addons, so that is not supported. This mod then stands down:
 * it registers no handlers and says so in the RPT and on screen.
 * Return: <ARRAY of STRING> reasons, [] when all is well
 */
private _reasons = [];
if (isClass (configFile >> "CfgSettings" >> "CBA" >> "Versioning" >> "aceax")) then {
    _reasons pushBack "CfgSettings >> CBA >> Versioning >> aceax exists";
};
{
    if (isClass (configFile >> "Extended_PreInit_EventHandlers" >> _x)) then {
        _reasons pushBack format ["Extended_PreInit_EventHandlers >> %1 exists", _x];
    };
} forEach ["aceax_gearinfo", "aceax_arsenal", "aceax_ingame"];
private _mods = configSourceModList (configFile >> "CfgPatches" >> "aceax_main");
if (count _mods > 1) then {
    _reasons pushBack format ["CfgPatches >> aceax_main comes from %1", _mods];
};
if (_reasons isNotEqualTo []) then {
    private _log = uiNamespace getVariable ["axr_fnc_log", {}];
    [2, "the original 'ACE3 Arsenal Extended - Core' is loaded together with Arsenal Extended Rework."] call _log;
    [2, format ["found: %1", _reasons joinString "; "]] call _log;
    [2, "Arsenal Extended Rework is switched off for this session. Unload the original mod; this one replaces it."] call _log;
};
_reasons
