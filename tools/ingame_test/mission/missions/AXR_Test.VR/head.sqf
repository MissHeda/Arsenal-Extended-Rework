// Phase head: hints as ACE's, no catalogue button on the right, switch of the catalogue in two lines (Mia 2026-12-26)
player forceAddUniform "U_B_CombatUniform_mcam";
player addVest "V_PlateCarrier1_rgr";
player addBackpack "B_Kitbag_mcamo";
player addWeapon "arifle_MX_F";
call axrtest_open;
private _d = call axrtest_display;
private _px = {round (_this / pixelW)};
// ----- hints: a script cannot hover, so the colours the engine takes are compared with those of ACE's magnifier -----
private _ace = configNull;
private _walk = {
    {
        if (getNumber (_x >> "idc") == 41) exitWith {_ace = _x};
        if (isClass (_x >> "controls")) then {[_x >> "controls"] call _walk};
    } forEach ("true" configClasses (_this select 0));
};
[configFile >> "ace_arsenal_display" >> "controls"] call _walk;
private _keys = ["tooltipColorShade", "tooltipColorText", "tooltipColorBox"];
private _fnc_tip = {params ["_cfg"]; _keys apply {(getArray (_cfg >> _x)) apply {if (_x isEqualType "") then {call compile _x} else {_x}}}};
private _want = [_ace] call _fnc_tip;
format ["head ACE's magnifier: %1", _want] call axrtest_log;
[isClass _ace && {(_want select 0) isEqualTo [0, 0, 0, 1]}, "ACE's hint is black", str _want] call axrtest_check;
{
    private _is = [configFile >> _x] call _fnc_tip;
    [isClass (configFile >> _x) && {_is isEqualTo _want}, "hint as ACE's: " + _x, str _is] call axrtest_check;
} forEach ["axr_ui_gear", "axr_ui_catButton", "axr_ui_catClose", "axr_ui_button", "axr_ui_fold", "axr_ui_catHit", "axr_ui_catTip", "axr_ui_catSelect", "axr_ui_edit",
    "axr_ui_loList", "axr_ui_loCombo", "axr_ui_loButton", "axr_ui_catCombo", "axr_checklist_button", "axr_checklist_list", "aceax_arsenal_valueButton"];

// ----- right line as ACE has it: magnifier at the left end, the search bar up to the end of the list -----
2014 call axrtest_tab;
sleep 1;
isNil {[_d, _d displayCtrl 38, false] call ace_arsenal_fnc_fillRightPanel};
sleep 0.8;
private _pos = [42, 19, 17, 171] apply {ctrlPosition (_d displayCtrl _x)};
_pos params ["_mag", "_bar", "_sort", "_dir"];
[abs ((_mag select 0) - (_sort select 0)) < 2 * pixelW && {abs ((_bar select 0) - (_mag select 0) - (_mag select 2)) < 4 * pixelW}
    && {abs ((_bar select 0) + (_bar select 2) - (_dir select 0) - (_dir select 2)) < 3 * pixelW}, "right: magnifier and search bar as wide as the sort fields, no hole",
    str (_pos apply {[(_x select 0) call _px, (_x select 2) call _px]})] call axrtest_check;
[allControls _d findIf {ctrlClassName _x == "axr_ui_catButton" && {((ctrlPosition _x) select 0) > safeZoneX + 0.5 * safeZoneW}} < 0
    && {{ctrlClassName _x == "axr_ui_catButton"} count allControls _d == 1}, "one catalogue button, on the left"] call axrtest_check;
[!axr_garage && {!("space" in axr_ars)}, "no switch to the vehicles outside ACE's test mission"] call axrtest_check;
"100_hd_arsenal" call axrtest_shot;

// ----- head of the catalogue: nothing overlaps or is cut, on both sides -----
private _fnc_head = {
    params ["_name"];
    private _switch = axr_cat get "switch";
    private _bad = [];
    {
        _x params ["", "_word", "_plate", "_note"];
        private _p = ctrlPosition _plate;
        private _w = ctrlPosition _word;
        private _n = ctrlPosition _note;
        if (ctrlTextWidth _word > _p select 2 || {ctrlTextWidth _note > _p select 2}) then {_bad pushBack ["text too wide", ctrlText _word, ctrlText _note]};
        if (ctrlTextHeight _word > (_w select 3) + pixelH || {ctrlTextHeight _note > (_n select 3) + pixelH}) then {_bad pushBack ["text too high", ctrlTextHeight _word / pixelH, (_w select 3) / pixelH, ctrlTextHeight _note / pixelH, (_n select 3) / pixelH]};
        if ((_w select 1) + (_w select 3) > (_n select 1) + pixelH || {(_n select 1) + (_n select 3) > (_p select 1) + (_p select 3) + pixelH}) then {_bad pushBack ["lines", _w, _n, _p]};
        // the German words in the same field
        {
            _x params ["_text", "_ctrl"];
            private _was = ctrlText _ctrl;
            _ctrl ctrlSetText _text;
            if (ctrlTextWidth _ctrl > _p select 2) then {_bad pushBack ["too wide", _text]};
            _ctrl ctrlSetText _was;
        } forEach [["Ausrüstung", _word], ["Aufsätze", _word], ["(rechtes Panel)", _note]];
    } forEach _switch;
    private _a = ctrlPosition ((_switch select 0) select 2);
    private _b = ctrlPosition ((_switch select 1) select 2);
    private _space = ((_b select 0) - (_a select 0) - (_a select 2)) call _px;
    if (_space < 8) then {_bad pushBack ["no gap", _space]};
    private _title = (allControls (axr_cat get "display")) select {ctrlClassName _x == "axr_ui_catTitle"} select 0;
    private _t = ctrlPosition _title;
    if ((_t select 0) + ctrlTextWidth _title > (_a select 0) + pixelW) then {_bad pushBack ["title under the switch", ctrlText _title]};
    private _top = selectMin ((axr_cat get "nav") apply {(ctrlPosition (_x select 1)) select 1});
    if ((_a select 1) + (_a select 3) > _top) then {_bad pushBack ["switch over the tabs"]};
    [_bad isEqualTo [], "head of the catalogue: " + _name, str [_bad, _space, ctrlText _title, _switch apply {[ctrlText (_x select 1), ctrlText (_x select 3)]}]] call axrtest_check;
};
{
    _x params ["_tab", "_name", "_shot"];
    _tab call axrtest_tab;
    sleep 1;
    isNil {["left"] call axr_fnc_catOpen};
    sleep 0.8;
    [_name + ", left"] call _fnc_head;
    (_shot + "_left") call axrtest_shot;
    isNil {["right"] call axr_fnc_catSwitch};
    sleep 1;
    [(axr_cat getOrDefault ["side", ""]) == "right", _name + ": the switch leads to the right side"] call axrtest_check;
    [_name + ", right"] call _fnc_head;
    (_shot + "_right") call axrtest_shot;
    isNil {[] call axr_fnc_catClose};
    sleep 0.6;
} forEach [[2012, "vest", "101_hd_vest"], [2002, "rifle", "102_hd_rifle"]];
2008 call axrtest_tab;
sleep 1;
isNil {["left"] call axr_fnc_catOpen};
sleep 0.8;
["helmets"] call _fnc_head;
"103_hd_helmet" call axrtest_shot;
isNil {[] call axr_fnc_catClose};
sleep 0.5;
call axrtest_close;
