/*
 * Frame handler while the Arsenal is open (Draw3D). Compares three small signatures and only does
 * work when one changed: left tab / worn class / selection, right list / selected row, visibility.
 */
private _ars = axr_ars;
private _display = _ars getOrDefault ["display", displayNull];
if (isNull _display) exitWith {removeMissionEventHandler ["Draw3D", _thisEventHandler]};
if (_ars getOrDefault ["loadouts", false]) exitWith {};
private _left = _ars get "left";
private _right = _ars get "right";
if (isNil "_left" || {isNil "_right"}) exitWith {};

if (axr_enableArsenal) then {
    private _tabIdc = missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1];
    private _tab = _ars get ("tab" + str _tabIdc);
    private _worn = "";
    if (!isNil "_tab") then {
        _worn = (missionNamespace getVariable ["ace_arsenal_currentItems", []]) param [_tab select 1, ""];
        if !(_worn isEqualType "") then {_worn = ""};
    };
    private _list = _left get "list";
    private _sig = format ["%1|%2|%3", _tabIdc, _worn, lbCurSel _list];
    if (_sig isNotEqualTo (_left get "sig")) then {
        _left set ["sig", _sig];
        [_worn] call axr_fnc_leftSync;
    };
};

private _mode = _right get "mode";
if (_mode != "") then {
    private _list = _right get "list";
    private _sel = "";
    if (_mode == "att") then {
        private _i = lbCurSel _list;
        if (_i >= 0) then {_sel = _list lbData _i};
    } else {
        private _row = lnbCurSelRow _list;
        if (_row >= 0) then {_sel = _list lnbData [_row, 0]};
    };
    private _sig = format ["%1|%2|%3", _mode, _sel, _right get "gen"];
    if (_sig isNotEqualTo (_right get "sig")) then {
        _right set ["sig", _sig];
        [_sel] call axr_fnc_rightSync;
    };
};

// the panels follow their lists: hidden interface, weapon / container view, fades
{
    private _group = _x get "group";
    private _list = _x get "list";
    private _show = !isNil {_x get "rec"} && {ctrlShown _list} && {ctrlFade _list < 0.5};
    if ((ctrlShown _group) isNotEqualTo _show) then {_group ctrlShow _show};
} forEach [_left, _right];
