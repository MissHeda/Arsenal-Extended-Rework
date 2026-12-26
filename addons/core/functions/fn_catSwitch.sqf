/*
 * axr_fnc_catSwitch - the switch in the head of the catalogue: from the items of a category to the contents or attachments of
 * the one worn, and back. axr_fnc_catTick goes there.
 * Arguments: 0: side <STRING> "left" | "right"
 */
params [["_side", "left", [""]]];
private _cat = axr_cat;
if (count _cat == 0 || {_side == (_cat get "side")}) exitWith {};
_cat set ["focus", diag_frameNo + 1];
if (_side == "left") exitWith {_cat set ["goto", (_cat get "panels") select 0]};
private _tabs = (_cat get "tabsRight") select {ctrlShown _x && {ctrlEnabled _x}} apply {ctrlIDC _x};
if (_tabs isEqualTo []) exitWith {};
private _right = missionNamespace getVariable ["ace_arsenal_currentRightPanel", -1];
_cat set ["goto", [_tabs select 0, _right] select (_right in _tabs)];
