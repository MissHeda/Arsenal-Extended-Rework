/*
 * Frame handler while the Arsenal is open (Draw3D). Compares small signatures and only does work when one
 * changed: our settings, left tab / worn class / selection, right list / selected row, visibility.
 */
private _ars = axr_ars;
private _display = _ars getOrDefault ["display", displayNull];
if (isNull _display) exitWith {
    removeMissionEventHandler ["Draw3D", _thisEventHandler];
    // Zeus opened over the Arsenal: the game throws the Arsenal's display away without telling ACE. Its camera stays, what it hid stays
    // hidden, and it never opens again (Mia 2026-12-27). ACE's own clean-up, late
    if (!isNil "ace_arsenal_camera" && {!is3DEN}) then {["onUnload", [displayNull, 2], "ace_arsenal_display"] call ace_arsenal_fnc_onArsenalClose};
};
if (!isNull findDisplay 312 && {!(_ars getOrDefault ["fromZeus", true])}) exitWith {_display closeDisplay 2};
call axr_fnc_cameraBack;
call axr_fnc_catTick;   // before the loadout screen ends this frame's work
call axr_fnc_sortFix;
if (_ars getOrDefault ["loadouts", false]) exitWith {
    call axr_fnc_rowIcons;
    _ars deleteAt "keyList";
    call axr_fnc_hideAll;
};
private _left = _ars get "left";
private _right = _ars get "right";
if (isNil "_left" || {isNil "_right"}) exitWith {};

// settings: the CBA values are the only copy; whoever changed one, lists and panels follow in the same frame.
// A change of the settings window that CBA reset meanwhile is put back first (no double refill).
if (!isNil "axr_setPending") then {call axr_fnc_setKeep};
private _set = [
    axr_enableArsenal, axr_enableChecklist, axr_enableAuto, axr_blacklistAuto, axr_blacklistGroup,
    axr_enableRightPanel, axr_enableContainerGroups, axr_showIcon, axr_showLabel, axr_imageScale, axr_showTick, axr_showBorder, axr_showStripes, axr_searchAll, axr_whitelistGroup
];
if (isNil {_ars get "setSig"}) then {_ars set ["setSig", _set]};
// (not while the interface is hidden: ACE's fills would show the right list again)
if (_set isNotEqualTo (_ars get "setSig") && {ctrlShown (_display displayCtrl 10)}) then {[_set] call axr_fnc_liveApply};
private _window = _ars getOrDefault ["settings", displayNull];
if (!isNull _window && {diag_tickTime > (_ars getOrDefault ["settingsNext", 0])}) then {
    _ars set ["settingsNext", diag_tickTime + 0.25];
    [_window] call axr_fnc_setRefresh;
};
// the gear button comes and goes with ACE's menu bar (hidden interface, loadout screen)
private _gear = _ars getOrDefault ["gear", controlNull];
private _bar = ctrlShown (_display displayCtrl 10);
if (ctrlShown _gear isNotEqualTo _bar) then {_gear ctrlShow _bar};
[] call axr_fnc_catButton;
[] call axr_fnc_garageButton;

call axr_fnc_layoutBack;

call axr_fnc_searchVariants;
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
    // the label of the model to the right of every row that has one, grey, as Arsenal Extended shows it, in the item
    // list and in the attachment list (ACE draws the right-hand text of a row invisibly and empties it when it sorts;
    // a refill - search, tab, sorting - shows as another row count or first row)
    private _list14 = _right getOrDefault ["list14", controlNull];
    // each side by itself: ACE fills the right list at every click on the left, the left one (thousands of rows) keeps its labels
    private _decoLeft = format ["%1|%2|%3", _tabIdc, lbSize _list, _list lbData 0];
    private _decoRight = format ["%1|%2|%3|%4|%5", lbSize _list14, _list14 lbData 0, _right get "mode", _right get "gen", (lnbSize (_display displayCtrl 15)) select 0];
    private _all = _ars getOrDefault ["decorate", false];
    private _doLeft = _all || {_ars getOrDefault ["decorateLeft", false]} || {_decoLeft isNotEqualTo (_ars getOrDefault ["decoLeft", ""])};
    if (_doLeft || {_ars getOrDefault ["decorateRight", false]} || {_decoRight isNotEqualTo (_ars getOrDefault ["decoRight", ""])}) then {
        {_ars set [_x, false]} forEach ["decorate", "decorateLeft", "decorateRight"];
        _ars set ["decoLeft", _decoLeft];
        _ars set ["decoRight", _decoRight];
        _ars set ["rowGen", (_ars getOrDefault ["rowGen", 0]) + 1];
        if (_doLeft && {!isNil "_tab"}) then {[_list, _tab select 0] call axr_fnc_rowLabels};
        if ((_right get "mode") == "att" && {ctrlShown _list14}) then {[_list14, "CfgWeapons"] call axr_fnc_rowLabels};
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
    // showing goes through the layout: ctrlShow true on the group would show folded values again
    if ((ctrlShown _group) isNotEqualTo _show) then {if (_show) then {[_x get "side"] call axr_fnc_uiLayout} else {_group ctrlShow false}};
    // the header bar and surface on the display follow the panel (axr_fnc_uiLayout shows them with it)
    if (!ctrlShown _group) then {
        {if (ctrlShown _x) then {_x ctrlShow false}} forEach ((_x getOrDefault ["chrome", []]) + [_x getOrDefault ["headFold", controlNull]]);
    };
} forEach [_left, _right];
{[_x] call axr_fnc_reveal} forEach [_left, _right];
// after the panels: a click changes the height of a list, and squares, bright bar and logos must stand right in the same frame
// (before, they lay over the panel for one frame, Mia 2026-12-26)
call axr_fnc_rowIcons;
call axr_fnc_focus;   // last: what happened above may have moved the keyboard focus
