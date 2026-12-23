/*
 * Frame handler while the Arsenal is open (Draw3D). Compares small signatures and only does work when one
 * changed: our settings, left tab / worn class / selection, right list / selected row, visibility.
 */
private _ars = axr_ars;
private _display = _ars getOrDefault ["display", displayNull];
if (isNull _display) exitWith {removeMissionEventHandler ["Draw3D", _thisEventHandler]};
call axr_fnc_dragIcon;
call axr_fnc_rowIcons;
call axr_fnc_focus;
if (_ars getOrDefault ["loadouts", false]) exitWith {};
private _left = _ars get "left";
private _right = _ars get "right";
if (isNil "_left" || {isNil "_right"}) exitWith {};

// settings: the CBA values are the only copy; whoever changed one, lists and panels follow in the same frame.
// A change of the settings window that CBA reset meanwhile is put back first (no double refill).
if (!isNil "axr_setPending") then {call axr_fnc_setKeep};
private _set = [
    axr_enableArsenal, axr_rememberVariant, axr_enableChecklist, axr_enableAuto, axr_blacklistAuto, axr_blacklistGroup,
    axr_enableRightPanel, axr_enableContainerGroups, axr_rowLabel, axr_rowIcon, axr_textScale, axr_pictureScale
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

// layout: switched on or off from anywhere; a grip being dragged; ACE's stats and actions boxes beside a wider list
if (axr_enableLayout isNotEqualTo (_ars getOrDefault ["layoutOn", axr_enableLayout])) then {
    _ars set ["layoutOn", axr_enableLayout];
    _ars set ["drag", []];
    call axr_fnc_layoutWidth;
};
if ((_ars getOrDefault ["drag", []]) isNotEqualTo []) then {call axr_fnc_layoutDrag};
call axr_fnc_layoutBack;
private _dl = _ars getOrDefault ["dL", 0];
private _dlBox = _ars getOrDefault ["dLBox", 0];
if (_dl != 0 || {_dlBox != 0}) then {
    private _gw = pixelW * pixelGridNoUIScale * 0.25;
    // ACE's x for both boxes (defines.hpp: (0.5 - WIDTH_TOTAL / 2) + WIDTH_GAP): ACE puts them back there on every
    // selection. Moved is a box at ACE's x or where we put it last; a box another mod moved stays
    private _total = safeZoneW - 186 * _gw;
    private _aceX = 0.5 - _total / 2 + _total / 100;
    {
        private _box = _display displayCtrl _x;
        private _pos = ctrlPosition _box;
        private _x0 = _pos param [0, -1];
        if (
            !isNull _box && {abs (_x0 - (_aceX + _dl)) > 0.0001}
            && {abs (_x0 - _aceX) < 0.0001 || {abs (_x0 - (_aceX + _dlBox)) < 0.0001}}
        ) then {
            _pos set [0, _aceX + _dl];
            _box ctrlSetPosition _pos;
            _box ctrlCommit 0;
        };
    } forEach [51, 90];
    _ars set ["dLBox", _dl];
};
// the width grips follow their lists (hidden interface, loadout screen, tabs without a right list)
{
    _x params ["_name", "_idc"];
    private _grip = _ars getOrDefault [_name, controlNull];
    private _ref = _display displayCtrl _idc;
    private _show = axr_enableLayout && {_bar} && {ctrlShown _ref} && {ctrlFade _ref < 0.5};
    if (ctrlShown _grip isNotEqualTo _show) then {_grip ctrlShow _show};
} forEach [["gripWleft", 13], ["gripWright", 5]];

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
    private _decoSig = format ["%1|%2|%3|%4|%5", lbSize _list, _list lbData 0, lbSize _list14, _list14 lbData 0, format ["%1|%2|%3", _right get "mode", _right get "gen", (lnbSize (_display displayCtrl 15)) select 0]];
    if (_decoSig isNotEqualTo (_ars getOrDefault ["decoSig", ""])) then {
        _ars set ["decoSig", _decoSig];
        _ars set ["decorate", true];
    };
    if (_ars getOrDefault ["decorate", false]) then {
        _ars set ["decorate", false];
        _ars set ["rowGen", (_ars getOrDefault ["rowGen", 0]) + 1];
        call axr_fnc_rowCargo;
        if (axr_rowLabel) then {
            private _jobs = [];
            if (!isNil "_tab") then {_jobs pushBack [_list, _tab select 0]};
            if ((_right get "mode") == "att" && {ctrlShown _list14}) then {_jobs pushBack [_list14, "CfgWeapons"]};
            {
                _x params ["_lb", "_root"];
                [_lb, _root] call axr_fnc_rowLabels;
            } forEach _jobs;
        };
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
