/*
 * axr_fnc_loClose - ace_arsenal_loadoutsDisplayClosed: categories go to the profile when something changed.
 */
private _lo = axr_lo;
if (_lo isEqualTo createHashMap) exitWith {};
if (_lo get "dirty") then {
    profileNamespace setVariable ["axr_loadouts", [1, _lo get "cats", values (_lo get "of")]];
    saveProfileNamespace;
};
axr_lo = createHashMap;
