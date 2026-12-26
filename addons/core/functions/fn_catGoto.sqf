/*
 * axr_fnc_catGoto - another category from the row at the top, the switch in the head or the choice of container and weapon on the right side of the catalogue: ACE's own tab is opened as by a click on it,
 * then the same window is built again for it. Called by axr_fnc_catTick, never by the button itself: the button is deleted here.
 *  - left tab: its items. From the contents of a container to another container, from the attachments of a weapon to
 *    another weapon: again contents or attachments, when it is worn. The left tab that is open: from the right side to its items
 *  - right tab: attachments, magazines, contents of what is open on the left
 * Arguments: 0: IDC of ACE's tab button <NUMBER>
 */
params [["_idc", -1, [0]]];
private _cat = axr_cat;
private _parent = axr_ars getOrDefault ["display", displayNull];
if (count _cat == 0 || {isNull _parent}) exitWith {};
private _tab = _parent displayCtrl _idc;
if (isNull _tab || {!ctrlEnabled _tab}) exitWith {};
private _left = missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1];
private _right = missionNamespace getVariable ["ace_arsenal_currentRightPanel", -1];
private _side = _cat get "side";
private _to = "left";
if (_idc >= 2002 && {_idc <= 2037}) then {
    if (_idc == _left) exitWith {
        if (_side == "left") then {_to = ""} else {["right", true, true] call axr_fnc_catSearch};   // the text of its search bar goes back
    };
    // ACE empties both search bars with another tab: nothing to put back, also not after coming back to this one
    {axr_ars deleteAt _x} forEach ["catTextleft", "catTextright"];
    [_parent, _tab, false] call ace_arsenal_fnc_fillLeftPanel;
    if (_side == "right" && {[[2010, 2012, 2014], [2002, 2004, 2006, 2020]] findIf {_idc in _x && {_left in _x}} >= 0}
        && {(["left", true] call axr_fnc_catCurrent) != ""}) then {_to = "right"};
} else {
    if (!ctrlShown _tab || {_side == "right" && {_idc == _right}}) exitWith {_to = ""};
    if (_side == "left") then {["left", true, true] call axr_fnc_catSearch};
    if (_idc != _right) then {
        axr_ars deleteAt "catTextright";
        [_parent, _tab, false] call ace_arsenal_fnc_fillRightPanel;
    };
    _to = "right";
};
if (_to == "") exitWith {};
[_to, true] call axr_fnc_catOpen;
