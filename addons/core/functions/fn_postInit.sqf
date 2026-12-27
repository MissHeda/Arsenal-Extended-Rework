/*
 * XEH postInit. Warns on screen when the original Arsenal Extended is loaded too, and prepares the
 * collapsed item lists of a full Arsenal while the loading screen is still up.
 */
if (!hasInterface) exitWith {};
if (axr_conflict isNotEqualTo []) exitWith {
    [] spawn {
        waitUntil {sleep 1; !isNull (findDisplay 46)};
        sleep 3;
        private _text = localize "STR_axr_conflict";
        systemChat _text;
        hint _text;
    };
};
if (!axr_active || {!axr_hasAce}) exitWith {};
// last line of ACE's first stats page (ACE shows at most four of its own there) for whatever goes into a uniform, vest or backpack
[
    [[], [0, 1, 2, 3, 4, 5, 6, 7]], "axr_space", [], localize "STR_axr_stat_space", [false, true],
    [{}, {str ([_this select 1] call axr_fnc_itemMass)}, {(missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1]) in [2010, 2012, 2014]}], -1
] call ace_arsenal_fnc_addStat;
call axr_fnc_sortNames;
call axr_fnc_garageInit;
// CBA may have initialised the settings already (its own postInit runs first): then the event is over
private _fnc_warm = {
    if (axr_enableArsenal) then {[true] call axr_fnc_filterVirtual};
    if (missionNamespace getVariable ["axr_garage", false]) then {
        axr_zeusUp = true;
        [] call axr_fnc_zeus;
    };
};
if (missionNamespace getVariable ["cba_settings_ready", false]) then {
    call _fnc_warm;
} else {
    ["CBA_settingsInitialized", _fnc_warm] call CBA_fnc_addEventHandler;
};
