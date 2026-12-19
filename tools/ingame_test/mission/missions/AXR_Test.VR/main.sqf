// Phase "main": first start on a clean test profile. Self-test, fold, resize (real mouse), the setting, the gear
// window with "reset layout", and a layout that is left stored for phase "reopen".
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

// ----- grips driven by script (no real mouse, Mia 2026-12-19): press, drag, plain click, double click -----
format ["grips: left %1 shown %2, right %3 shown %4, height %5 shown %6", ctrlPosition (axr_ars get "gripWleft"), ctrlShown (axr_ars get "gripWleft"),
    ctrlPosition (axr_ars get "gripWright"), ctrlShown (axr_ars get "gripWright"), ctrlPosition (_left get "gripH"), ctrlShown (_left get "gripH")] call axrtest_log;
// drag symbol: shown for a drag in progress (the hover case needs the real pointer over a grip: by hand)
private _icon = axr_ars getOrDefault ["dragIcon", controlNull];
{
    _x params ["_g", "_kind", "_shot"];
    // a press not yet seen by inputMouse (the frame handler would end it) at the pointer's place: the size stays
    axr_ars set ["drag", [_kind, "left", false, getMousePosition select ([1, 0] select (_kind == "w")), 80, false]];
    sleep 0.3;
    format ["drag symbol during a %1 drag: shown %2 kind %3 text %4 at %5, mouse %6", _kind, ctrlShown _icon,
        _icon getVariable ["axr_kind", ""], ctrlText _icon, ctrlPosition _icon, getMousePosition] call axrtest_log;
    [ctrlShown _icon && {(_icon getVariable ["axr_kind", ""]) == _kind}, format ["drag symbol shows while a %1 grip is dragged", _kind]] call axrtest_check;
    _shot call axrtest_shot;
    axr_ars set ["drag", []];
    sleep 0.3;
} forEach [[axr_ars get "gripWleft", "w", "03a_symbol_width"], [_left get "gripH", "h", "03b_symbol_height"]];
[!ctrlShown _icon, "drag symbol gone when the drag ends", str ctrlShown _icon] call axrtest_check;
// a grip hidden or moved under a resting pointer may send no MouseExit: a stale hover must not show the symbol
private _gp = ctrlPosition (axr_ars get "gripWleft");
getMousePosition params ["_mx", "_my"];
if !(_mx >= (_gp select 0) && {_mx <= (_gp select 0) + (_gp select 2)} && {_my >= (_gp select 1)} && {_my <= (_gp select 1) + (_gp select 3)}) then {
    axr_ars set ["hover", axr_ars get "gripWleft"];
    sleep 0.3;
    [!ctrlShown _icon, "drag symbol hidden with a stale hover", str ctrlShown _icon] call axrtest_check;
    axr_ars set ["hover", controlNull];
};

private _grip = axr_ars get "gripWleft";
private _seen = [_grip, 200, 0] call axrtest_drag;
private _w = (axr_layout select 4) select 0;
[_seen isNotEqualTo [] && {_w > 80}, "drag the left list's edge: wider", format ["width %1, drag %2", _w, _seen]] call axrtest_check;
private _list13 = (ctrlPosition (_d displayCtrl 13)) select 2;
private _gw = pixelW * pixelGridNoUIScale * 0.25;
[_w <= 80 || {abs (_list13 / _gw - _w) < 0.6}, "left list really has the stored width", format ["%1 grid", _list13 / _gw]] call axrtest_check;
sleep 0.5;
"04_drag_left" call axrtest_shot;

sleep 0.5;   // a press more than 0.4 s after the last one is not a double click
[_grip, 0, 0] call axrtest_drag;
[((axr_layout select 4) select 0) == _w, "plain click on the grip changes nothing", str (axr_layout select 4)] call axrtest_check;

isNil {([_grip, 0] + (_grip call axrtest_center) + [true]) call axr_fnc_layoutGrip};
[((axr_layout select 4) select 0) == -1 && {(axr_ars get "drag") isEqualTo []}, "double click on the grip: default width", str (axr_layout select 4)] call axrtest_check;
sleep 0.5;
"05_dbl_reset" call axrtest_shot;

_grip = axr_ars get "gripWright";
if (ctrlShown _grip) then {
    [_grip, -200, 0] call axrtest_drag;
    [((axr_layout select 4) select 1) > 80, "drag the right list's edge: wider", str (axr_layout select 4)] call axrtest_check;
    sleep 0.5;
    "06_drag_right" call axrtest_shot;
} else {
    [false, "right width grip is shown", "hidden"] call axrtest_check;
};

_grip = _left get "gripH";
if (ctrlShown _grip) then {
    [_grip, 0, -150] call axrtest_drag;
    private _h = (axr_layout select 3) select 0;
    [_h != -1, "drag the gap above the option panel: height changes", str (axr_layout select 3)] call axrtest_check;
    sleep 0.5;
    "07_drag_height" call axrtest_shot;
    sleep 0.5;
    isNil {([_grip, 0] + (_grip call axrtest_center) + [true]) call axr_fnc_layoutGrip};
    [((axr_layout select 3) select 0) == -1, "double click on the height grip: default height", str (axr_layout select 3)] call axrtest_check;
} else {
    [false, "height grip is shown", "hidden"] call axrtest_check;
};

// ----- wide lists set by script, another tab (ACE moves the stats box on every selection) -----
axr_layout set [4, [140, 130]];
call axr_fnc_layoutWidth;
sleep 0.5;
private _gw = pixelW * pixelGridNoUIScale * 0.25;
private _lim = [] call axr_fnc_layoutLimits;
[abs (((ctrlPosition (_d displayCtrl 13)) select 2) / _gw - (_lim select 0)) < 0.6, "left list width follows the layout", format ["%1 vs %2", ((ctrlPosition (_d displayCtrl 13)) select 2) / _gw, _lim]] call axrtest_check;
"08_wide" call axrtest_shot;
ctrlActivate (_d displayCtrl 2008);
sleep 1.5;
"09_wide_headgear" call axrtest_shot;
private _stats = _d displayCtrl 51;
private _p13 = ctrlPosition (_d displayCtrl 13);
format ["stats box x %1, left list right edge %2", (ctrlPosition _stats) select 0, (_p13 select 0) + (_p13 select 2)] call axrtest_log;
[((ctrlPosition _stats) select 0) >= (_p13 select 0) + (_p13 select 2) - 0.001, "stats box stays right of the wide left list"] call axrtest_check;

// ----- the setting off and on -----
["axr_enableLayout", false, 0, "client"] call CBA_settings_fnc_set;
sleep 1;
private _base13 = ((axr_ars get "base") get 13) select 2;
[abs (((ctrlPosition (_d displayCtrl 13)) select 2) - _base13) < 0.001 && {!ctrlShown (axr_ars get "gripWleft")}, "setting off: ACE's widths, no grips"] call axrtest_check;
"10_setting_off" call axrtest_shot;
["axr_enableLayout", true, 0, "client"] call CBA_settings_fnc_set;
sleep 1;
[abs (((ctrlPosition (_d displayCtrl 13)) select 2) / _gw - (_lim select 0)) < 0.6, "setting on: the layout is back"] call axrtest_check;

// ----- gear window: reset layout -----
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
    private _reset = (allControls _set) select {ctrlText _x == localize "STR_axr_layout_reset"};
    [count _reset == 1, "settings window has the reset button"] call axrtest_check;
    if (_reset isNotEqualTo []) then {
        (_reset select 0) call axrtest_click;
        sleep 1;
        [axr_layout isEqualTo axrtest_default, "reset layout: default again", str axr_layout] call axrtest_check;
        [abs (((ctrlPosition (_d displayCtrl 13)) select 2) - _base13) < 0.001, "reset layout: ACE's width at once"] call axrtest_check;
        "12_after_reset" call axrtest_shot;
    };
    _set closeDisplay 2;
    sleep 0.5;
};

call axrtest_back;

// ----- leave a layout stored for phase "reopen" -----
ctrlActivate (_d displayCtrl 2002);
sleep 1.5;
private _expect = [1, [], [false, false], [60, -1], [120, 110]];
if (_foldKey != "") then {(_expect select 1) pushBack _foldKey};
axr_layout = +_expect;
axr_ars set ["layoutDirty", true];
call axr_fnc_layoutWidth;
sleep 1;
"13_stored_layout" call axrtest_shot;
profileNamespace setVariable ["axrtest_expect", _expect];
call axrtest_close;
[(profileNamespace getVariable ["axr_layout", []]) isEqualTo _expect, "closing the Arsenal stores the layout in the profile", str (profileNamespace getVariable ["axr_layout", []])] call axrtest_check;
