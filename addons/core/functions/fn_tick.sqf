/*
 * Frame handler while the Arsenal is open (Draw3D). Compares small signatures and only does work when one
 * changed: our settings, left tab / worn class / selection, right list / selected row, visibility.
 */
private _ars = axr_ars;
private _display = _ars getOrDefault ["display", displayNull];
if (isNull _display) exitWith {removeMissionEventHandler ["Draw3D", _thisEventHandler]};
if (_ars getOrDefault ["loadouts", false]) exitWith {};
private _left = _ars get "left";
private _right = _ars get "right";
if (isNil "_left" || {isNil "_right"}) exitWith {};

// settings: the CBA values are the only copy; whoever changed one, lists and panels follow in the same frame.
// A change of the settings window that CBA reset meanwhile is put back first (no double refill).
if (!isNil "axr_setPending") then {call axr_fnc_setKeep};
private _set = [
    axr_enableArsenal, axr_rememberVariant, axr_enableChecklist, axr_enableAuto, axr_blacklistAuto, axr_blacklistGroup,
    axr_enableRightPanel, axr_enableContainerGroups, axr_rowLabel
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
    // the label of the model to the right of every row that has one, grey, as Arsenal Extended shows it
    // (ACE draws the right-hand text of a row invisibly and empties it when it sorts)
    if (_ars getOrDefault ["decorate", false]) then {
        _ars set ["decorate", false];
        if (axr_rowLabel && {!isNil "_tab"}) then {
            private _root = _tab select 0;
            for "_i" from 0 to (lbSize _list) - 1 do {
                private _m = [_root, _list lbData _i, false] call axr_fnc_modelOf;
                if (!isNil "_m" && {!((_m select 0) getOrDefault ["auto", false])}) then {
                    private _label = (_m select 0) getOrDefaultCall ["label", {
                        getText (configFile >> "XtdGearModels" >> ((_m select 0) get "root") >> ((_m select 0) get "name") >> "label")
                    }, true];
                    _list lbSetTextRight [_i, _label];
                    _list lbSetColorRight [_i, [0.5, 0.5, 0.5, 1]];
                    _list lbSetSelectColorRight [_i, [0, 0, 0, 1]];
                };
            };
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
    if ((ctrlShown _group) isNotEqualTo _show) then {_group ctrlShow _show};
} forEach [_left, _right];
