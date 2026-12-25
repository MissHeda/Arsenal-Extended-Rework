// Phase "main": first start on a clean test profile. Self-test, fold, resize (real mouse), the setting, the gear
// window, and settings and a layout that is left stored for phase "reopen".
profileNamespace setVariable ["axr_layout", nil];
profileNamespace setVariable ["axrtest_expect", nil];
saveProfileNamespace;

private _st = [] call axr_fnc_selfTest;
[(_st select 1) == 0 && {(_st select 0) > 10}, "selftest without Arsenal", str _st] call axrtest_check;

[call axrtest_open, "arsenal opens"] call axrtest_check;
private _d = call axrtest_display;
[axr_layout isEqualTo axrtest_default, "nothing stored gives the default layout", str axr_layout] call axrtest_check;
"01_open_default" call axrtest_shot;

_st = [] call axr_fnc_selfTest;
[(_st select 1) == 0, "selftest with Arsenal open (panel checks)", str _st] call axrtest_check;

private _left = axr_ars get "left";
private _rec = _left get "rec";
private _blocks = _left getOrDefault ["blocks", []];
[!isNil "_rec" && {count _blocks >= 1}, "left panel shows the weapon's options", format ["%1 blocks, model %2", count _blocks, if (isNil "_rec") then {"-"} else {_rec get "name"}]] call axrtest_check;

// real mouse from here on (clicks, drags); the window goes back at the end
call axrtest_toFront;

// ----- fold one option, then the whole panel -----
private _foldKey = "";
if (count _blocks >= 1) then {
    (_blocks select 0) params ["_title", "_cells", "_edit", "_fold"];
    private _height0 = _left getOrDefault ["height", 0];
    _fold call axrtest_click;
    sleep 0.5;
    _foldKey = (axr_layout select 1) param [0, ""];
    private _hidden = (_cells select {ctrlShown (_x select 2)}) isEqualTo [];
    [_foldKey != "" && {_hidden} && {ctrlShown _title}, "fold an option: values hidden, title stays", format ["key %1, %2 values", _foldKey, count _cells]] call axrtest_check;
    [(_left getOrDefault ["height", 0]) < _height0, "fold an option: the panel gets shorter", format ["%1 -> %2", _height0, _left getOrDefault ["height", 0]]] call axrtest_check;
    "left" call axrtest_shown;
    "02_fold_option" call axrtest_shot;
    _fold call axrtest_click;
    sleep 0.5;
    [(axr_layout select 1) isEqualTo [] && {(_cells select {!ctrlShown (_x select 2)}) isEqualTo []}, "unfold the option: values back"] call axrtest_check;

    (_left get "headFold") call axrtest_click;
    sleep 0.5;
    private _shownCells = (_left get "cells") select {!isNull (_x select 6) && {ctrlShown (_x select 6)}};
    [((axr_layout select 2) select 0) && {_shownCells isEqualTo []}, "fold the whole panel: only the header stays", str (axr_layout select 2)] call axrtest_check;
    "left" call axrtest_shown;
    "03_fold_panel" call axrtest_shot;
    (_left get "headFold") call axrtest_click;
    sleep 0.5;
    [!((axr_layout select 2) select 0), "unfold the panel"] call axrtest_check;
};

// ----- nothing to drag any more; both sides end at the same height above two boxes of the same size -----
[{!isNull (axr_ars getOrDefault [_x, controlNull])} count ["gripWleft", "gripWright", "gripMark"] == 0, "no grips"] call axrtest_check;
private _gw = pixelW * pixelGridNoUIScale * 0.25;
private _fnc_ends = {
    params ["_name"];
    private _low = [4, 6] apply {private _p = ctrlPosition (_d displayCtrl _x); (_p select 1) + (_p select 3)};
    private _box = [8, 11] apply {private _p = ctrlPosition (_d displayCtrl _x); [_p select 1, _p select 3]};
    [abs ((_low select 0) - (_low select 1)) < pixelH && {abs (((_box select 0) select 0) - ((_box select 1) select 0)) < pixelH}
        && {abs (((_box select 0) select 1) - ((_box select 1) select 1)) < pixelH}, _name + ": both sides end alike", str [_low, _box]] call axrtest_check;
};
["weapon tab"] call _fnc_ends;
2010 call axrtest_tab;
sleep 1.5;
["uniform tab"] call _fnc_ends;
// both panels folded: the same height and place; the load bar below the right one, at the bottom
private _was = +(axr_layout select 2);
axr_layout set [2, [true, true]];
call axr_fnc_layoutApply;
sleep 0.5;
private _bars = ["left", "right"] apply {private _st = axr_ars get _x; if (isNil {_st get "rec"}) then {[]} else {ctrlPosition ((_st get "chrome") select 1)}};
if !([] in _bars) then {
    (_bars select 0) params ["", "_y1", "", "_h1"];
    (_bars select 1) params ["", "_y2", "", "_h2"];
    [abs (_y1 - _y2) < pixelH && {abs (_h1 - _h2) < pixelH}, "folded panels of the same size", str _bars] call axrtest_check;
};
[ctrlShown (_d displayCtrl 15) && {ctrlFade (_d displayCtrl 15) < 0.5}, "container list is shown"] call axrtest_check;
private _p7 = ctrlPosition (_d displayCtrl 7);
private _p15 = ctrlPosition (_d displayCtrl 15);
private _over = if ((_bars select 1) isEqualTo []) then {(_p15 select 1) + (_p15 select 3)} else {((_bars select 1) select 1) + ((_bars select 1) select 3)};
private _p11 = ctrlPosition (_d displayCtrl 11);
[(_p7 select 1) >= _over - pixelH && {(_p7 select 1) + (_p7 select 3) <= (_p11 select 1) + pixelH}, "load bar at the bottom, below the panel", str [_p15, _p7, _over, _p11]] call axrtest_check;
private _words = axr_ars getOrDefault ["loadWords", []];
[count _words == 2 && {ctrlText (_words select 1) == format ["%1 / %2 (%3 %4)", (round (10 * (loadUniform player) * maxLoad uniformContainer player)) / 10, maxLoad uniformContainer player, round (100 * loadUniform player), "%"]}, "load bar says how full the uniform is", str [_words apply {ctrlText _x}, loadUniform player]] call axrtest_check;
private _w801 = _d displayCtrl 801;
[(ctrlPosition _w801) select 0 == 0 && {(ctrlPosition _w801) select 2 >= (ctrlTextWidth _w801) - 0.001}, "weight stands on the left, not cut", str [ctrlPosition _w801, ctrlTextWidth _w801, ctrlText _w801]] call axrtest_check;
"08_folded_both" call axrtest_shot;
axr_layout set [2, _was];
call axr_fnc_layoutApply;
sleep 0.5;

// ----- gear window: change settings, they are stored (phase "reopen" checks them after the restart) -----
(axr_ars get "gear") call axrtest_click;
sleep 1;
private _set = axr_ars getOrDefault ["settings", displayNull];
[!isNull _set, "a click on the gear button opens the settings window"] call axrtest_check;
format ["with the settings window open: list 13 shown %1 fade %2, bar 10 shown %3 fade %4, display children %5, ace hide %6",
    ctrlShown (_d displayCtrl 13), ctrlFade (_d displayCtrl 13), ctrlShown (_d displayCtrl 10), ctrlFade (_d displayCtrl 10),
    allDisplays select {_x != _d && {_x != findDisplay 46}}, missionNamespace getVariable ["ace_arsenal_visibilityHide", "-"]] call axrtest_log;
[ctrlShown (_d displayCtrl 13) && {ctrlFade (_d displayCtrl 13) < 0.5}, "the lists stay visible beside the settings window"] call axrtest_check;
"11_gear_window" call axrtest_shot;
if (!isNull _set) then {
    [count (_set getVariable ["axr_rows", []]) == 17, "settings window: 17 settings, none of the removed ones", str ((_set getVariable ["axr_rows", []]) apply {_x select 0})] call axrtest_check;
    private _order = (_set getVariable ["axr_rows", []]) apply {_x select 0};
    [(_order select [count _order - 3, 3]) isEqualTo ["axr_enableAuto", "axr_blacklistAuto", "axr_blacklistGroup"], "blacklists stand last", str _order] call axrtest_check;
    [_set, "axr_showLabel"] call axr_fnc_setPreview;
    private _say = ctrlText ((_set getVariable ["axr_previewCtrls", []]) param [3, controlNull]);
    [_say == localize "STR_axr_set_axr_showLabel_tip", "preview box explains the setting", _say] call axrtest_check;
    [_set, "axr_showLabel", false] call axr_fnc_setToggle;
    private _src = (["axr_showLabel"] call axr_fnc_setSource) select 0;
    profileNamespace setVariable ["axrtest_label", axr_showLabel];
    _set closeDisplay 2;
    sleep 0.5;
    [isNil "axr_setPending" && {(["axr_showLabel", _src] call cba_settings_fnc_get) isEqualTo false}, "closing the settings window hands the change to CBA"] call axrtest_check;
    // the Arsenal is told to close with the window still open: the engine keeps it until the window is gone
    call axr_fnc_setOpen;
    sleep 0.5;
    [axr_ars get "settings", "axr_enableContainerGroups", false] call axr_fnc_setToggle;
    (call axrtest_display) closeDisplay 2;
    sleep 0.5;
    if (!isNull (axr_ars getOrDefault ["settings", displayNull])) then {(axr_ars get "settings") closeDisplay 2};
    call axrtest_close;
    sleep 0.5;
    [isNil "axr_setPending" && {(["axr_enableContainerGroups", _src] call cba_settings_fnc_get) isEqualTo false}, "closing the Arsenal hands the change to CBA"] call axrtest_check;
    call axrtest_open;
    _d = call axrtest_display;
};

call axrtest_back;

// ----- leave a layout stored for phase "reopen" -----
ctrlActivate (_d displayCtrl 2002);
sleep 1.5;
private _expect = [1, [], [false, false], [-1, -1], [-1, -1]];
if (_foldKey != "") then {(_expect select 1) pushBack _foldKey};
axr_layout = +_expect;
call axr_fnc_layoutApply;
sleep 1;
"13_stored_layout" call axrtest_shot;
call axrtest_close;
[isNil {profileNamespace getVariable "axr_layout"}, "closing the Arsenal stores no layout"] call axrtest_check;
profileNamespace setVariable ["axr_layout", _expect];   // as an earlier version left it, for phase "reopen"
// what earlier versions stored: values of removed settings, the remembered variants. Phase "reopen" starts with them.
private _hash = profileNamespace getVariable ["cba_settings_hash", []];
if (_hash isEqualType [] && {count _hash >= 3}) then {
    {
        if !((_x select 0) in (_hash select 1)) then {
            (_hash select 1) pushBack (_x select 0);
            (_hash select 2) pushBack [_x select 1, 0];
        };
    } forEach [["axr_textScale", 1.4], ["axr_pictureScale", 0.8], ["axr_enableLayout", false], ["axr_rememberVariant", true]];
};
profileNamespace setVariable ["axr_lastVariant", createHashMapFromArray [["CfgWeapons/acebi_mx", "arifle_MX_Black_F"], ["CfgWeapons/x", 5]]];
saveProfileNamespace;
