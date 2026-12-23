/*
 * axr_fnc_layoutReset - unfolds every option block and both panels.
 * Acts in the open Arsenal at once; stored in the profile when the Arsenal closes (or at once without an Arsenal).
 * Debug console: [] call axr_fnc_layoutReset
 */
axr_layout = [] call axr_fnc_layoutClean;
private _ars = axr_ars;
if (isNull (_ars getOrDefault ["display", displayNull])) exitWith {
    profileNamespace setVariable ["axr_layout", axr_layout];
    saveProfileNamespace;
};
_ars set ["layoutDirty", true];
call axr_fnc_layoutApply;
