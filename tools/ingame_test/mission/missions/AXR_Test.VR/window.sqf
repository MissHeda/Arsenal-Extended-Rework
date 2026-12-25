// Phase window: the settings window with its preview box (Mia 2026-12-25); run at 1024x768, 1920x1080 and 2560x1440
player forceAddUniform "U_I_E_Uniform_01_sweater_F";
call axrtest_open;
(axr_ars get "gear") call axrtest_click;
sleep 1;
axrtest_shotWait = 3.5;   // 18 pictures in a row: outside fell behind (2026-12-25)
private _set = axr_ars getOrDefault ["settings", displayNull];
[!isNull _set, "the gear button opens the settings window"] call axrtest_check;
if (isNull _set) exitWith {call axrtest_close};
private _out = [];
private _cut = [];
{
    (ctrlPosition _x) params ["_px", "_py", "_pw", "_ph"];
    if (isNull ctrlParentControlsGroup _x && {ctrlShown _x} && {_pw < 0.99 * safeZoneW}) then {
        if (_px < safeZoneX - 0.001 || {_py < safeZoneY - 0.001} || {_px + _pw > safeZoneX + safeZoneW + 0.001} || {_py + _ph > safeZoneY + safeZoneH + 0.001}) then {_out pushBack [ctrlClassName _x, ctrlText _x, ctrlPosition _x]};
    };
    if ("setLabel" in ctrlClassName _x && {ctrlTextWidth _x > _pw + 0.002}) then {_cut pushBack [ctrlText _x, ctrlTextWidth _x, _pw]};
} forEach allControls _set;
[_out isEqualTo [], "the whole window is on the screen", str _out] call axrtest_check;
[_cut isEqualTo [], "no name of a setting is cut", str _cut] call axrtest_check;
private _groups = (allControls _set) select {ctrlType _x == 15};
[_groups findIf {(ctrlScrollValues _x) select 0 > 0} == -1, "nothing scrolled away", str (_groups apply {ctrlScrollValues _x})] call axrtest_check;
"110_win_none" call axrtest_shot;
(_set getVariable "axr_previewCtrls") params ["_title", "_pictures", "_words", "_text"];
private _order = (_set getVariable ["axr_rows", []]) apply {_x select 0};
[(_order select [count _order - 3, 3]) isEqualTo ["axr_enableAuto", "axr_blacklistAuto", "axr_blacklistGroup"], "blacklists stand last", str _order] call axrtest_check;
private _textOnly = [];
private _long = [];
private _wide = [];
{
    [_set, _x] call axr_fnc_setPreview;
    sleep 0.25;
    if !(ctrlShown (_pictures select 0) && {ctrlShown (_pictures select 1)}) then {_textOnly pushBack _x};
    if (ctrlTextHeight _text > ((ctrlPosition _text) select 3) + 0.001) then {_long pushBack [_x, ctrlTextHeight _text, ctrlPosition _text]};
    if (ctrlTextWidth _title > ((ctrlPosition _title) select 2) + 0.002) then {_wide pushBack _x};
    format ["111_win_%1", _x] call axrtest_shot;
} forEach _order;
[_long isEqualTo [], "every text fits its box", str _long] call axrtest_check;
[_wide isEqualTo [], "every title fits", str _wide] call axrtest_check;
_textOnly sort true;
[_textOnly isEqualTo ["axr_blacklistAuto", "axr_blacklistGroup", "axr_debug", "axr_rememberSort"], "only settings with nothing to see have no pictures", str _textOnly] call axrtest_check;
[_set, ""] call axr_fnc_setPreview;
[!ctrlShown (_pictures select 0) && {ctrlText _text == localize "STR_axr_preview_none"}, "hint when no setting is under the mouse", ctrlText _text] call axrtest_check;
_set closeDisplay 2;
sleep 0.5;
[!isNull call axrtest_display, "closing the window leaves the Arsenal open"] call axrtest_check;
call axrtest_close;
