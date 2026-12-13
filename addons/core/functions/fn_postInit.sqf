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
// CBA may have initialised the settings already (its own postInit runs first): then the event is over
private _fnc_warm = {
    if (axr_enableArsenal) then {[true] call axr_fnc_filterVirtual};
};
if (missionNamespace getVariable ["cba_settings_ready", false]) then {
    call _fnc_warm;
} else {
    ["CBA_settingsInitialized", _fnc_warm] call CBA_fnc_addEventHandler;
};
