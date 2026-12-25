/*
 * axr_fnc_catGoto - another category of the left list from the row at the top of the catalogue: ACE's own tab is opened as by
 * a click on it, then the same window is built again for it. Called by axr_fnc_catTick, never by the button itself: the
 * button is deleted here.
 * Arguments: 0: IDC of ACE's tab button <NUMBER>
 */
params [["_idc", -1, [0]]];
private _cat = axr_cat;
private _parent = axr_ars getOrDefault ["display", displayNull];
if (count _cat == 0 || {isNull _parent}) exitWith {};
private _tab = _parent displayCtrl _idc;
if (isNull _tab || {!ctrlEnabled _tab}) exitWith {};
private _now = missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1];
if (_idc == _now && {(_cat get "side") == "left"}) exitWith {};
if (_idc != _now) then {
    // ACE empties both search bars with another tab: nothing to put back, also not after coming back to this one
    {axr_ars deleteAt _x} forEach ["catTextleft", "catTextright"];
    [_parent, _tab, false] call ace_arsenal_fnc_fillLeftPanel;
} else {
    // from the right side to its own left list: the text of the right search bar goes back
    ["right", true] call axr_fnc_catSearch;
};
["left", true] call axr_fnc_catOpen;
