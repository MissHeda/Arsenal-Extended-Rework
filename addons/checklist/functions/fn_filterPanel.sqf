// ace_arsenal_leftPanelFilled / rightPanelFilled: deletes rows of mods unchecked in this side's checklist.
// Runs BEFORE ACE re-selects the equipped item; if that row were gone, ACE would select "Empty" and
// unequip it. So every class the unit wears/carries is kept, like ACE's own favourites filter.
// "Include favorites" on: ACE Arsenal favourites are kept too. ACE keeps them in ace_arsenal_favorites, a hashmap
// with lower-case class names as keys (fnc_onArsenalOpen / fnc_onPanelDblClick), only while the arsenal is open.
// Params: 0: display, 1: side <NUMBER> 0 left / 1 right
params ["_display", ["_side", -1]];
if !(_side in [0, 1]) exitWith {};

private _active = [_side] call axr_cl_fnc_isActive;
axr_cl_applied set [_side, _active];
private _unchecked = axr_cl_unchecked select _side;
if (!_active || {count _unchecked == 0}) exitWith {};

// Lower case on both sides: ACE compares with == (case-insensitive), hashmap keys are case-sensitive
private _keep = createHashMap;
{
    if (_x isEqualType "" && {_x != ""}) then {_keep set [toLowerANSI _x, true]};
} forEach ((flatten (missionNamespace getVariable ["ace_arsenal_currentItems", []])) + [
    missionNamespace getVariable ["ace_arsenal_currentFace", ""],
    missionNamespace getVariable ["ace_arsenal_currentVoice", ""],
    missionNamespace getVariable ["ace_arsenal_currentInsignia", ""]
]);

if (axr_cl_favorites select _side) then {
    private _favorites = missionNamespace getVariable ["ace_arsenal_favorites", createHashMap];
    if (_favorites isEqualType createHashMap) then {
        {
            if (_x isEqualType "") then {_keep set [toLowerANSI _x, true]};
        } forEach keys _favorites;
    };
};

private _leftIDC = missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1];
private _fnc_drop = {
    params ["_class", "_kind"];
    _class != "" && {!((toLowerANSI _class) in _keep)} && {([_class, _kind] call axr_cl_fnc_getModKey) in _unchecked}
};

if (_side == 0) exitWith {
    private _kind = switch (_leftIDC) do {
        case 2033: {"face"};     // IDC_buttonFace
        case 2035: {"voice"};    // IDC_buttonVoice
        case 2037: {"insignia"}; // IDC_buttonInsignia
        default {""};
    };
    private _ctrl = _display displayCtrl 13; // IDC_leftTabContent
    for "_i" from (lbSize _ctrl) - 1 to 0 step -1 do {
        if ((_ctrl lbValue _i) != -1 && {[_ctrl lbData _i, _kind] call _fnc_drop}) then {_ctrl lbDelete _i};
    };
};

// Right side: containers (uniform/vest/backpack) use the ListNBox, weapons/binoculars the listbox
if (_leftIDC in [2010, 2012, 2014]) then {
    private _ctrl = _display displayCtrl 15; // IDC_rightTabContentListnBox
    for "_i" from ((lnbSize _ctrl) select 0) - 1 to 0 step -1 do {
        if ([_ctrl lnbData [_i, 0], ""] call _fnc_drop) then {_ctrl lnbDeleteRow _i};
    };
} else {
    private _ctrl = _display displayCtrl 14; // IDC_rightTabContent
    // the core has already put the selection on the row ACE ends on (axr_fnc_rightFilled); a delete shifts that
    // index, and ACE's sorting would select the shifted row (attachment off and on, a CBA switch state lost):
    // the selection is set again by class afterwards
    private _sel = lbCurSel _ctrl;
    private _selData = if (_sel >= 0) then {_ctrl lbData _sel} else {""};
    private _deleted = false;
    for "_i" from (lbSize _ctrl) - 1 to 0 step -1 do {
        if ((_ctrl lbValue _i) != -1 && {[_ctrl lbData _i, ""] call _fnc_drop}) then {
            _ctrl lbDelete _i;
            _deleted = true;
        };
    };
    if (_deleted) then {
        private _target = -1;
        if (_sel >= 0) then {
            for "_r" from 0 to (lbSize _ctrl) - 1 do {
                if ((_ctrl lbData _r) == _selData) exitWith {_target = _r};
            };
        };
        _ctrl lbSetCurSel _target;
    };
};
