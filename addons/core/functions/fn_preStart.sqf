/*
 * XEH preStart (runs once per game start, inside "with uiNamespace do", before any mission exists).
 * Builds the lookup index and the raw auto-detected families so that no mission start and no Arsenal
 * opening has to read the class tree again.
 */
{
    // CfgFunctions has compiled these into uiNamespace already; compile here if a build ever changes that
    private _name = "axr_fnc_" + _x;
    if (isNil {uiNamespace getVariable _name}) then {
        uiNamespace setVariable [_name, compile preprocessFileLineNumbers format ["\axr_core\functions\fn_%1.sqf", _x]];
    };
} forEach ["log", "validWeapon", "buildIndex", "autoBuild", "conflict"];

private _conflict = call (uiNamespace getVariable "axr_fnc_conflict");
uiNamespace setVariable ["axr_conflict", _conflict];
if (_conflict isNotEqualTo []) exitWith {};   // the original is loaded as well: stand down, see fn_conflict

call (uiNamespace getVariable "axr_fnc_buildIndex");
// families are only used by the Arsenal UI
if (hasInterface) then {call (uiNamespace getVariable "axr_fnc_autoBuild")};
