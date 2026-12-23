// Phase loadouts: the loadout screen with categories (Mia 2026-12-23), on ACE's own functions.
private _old = profileNamespace getVariable ["ace_arsenal_saved_loadouts", []];
private _data = player call CBA_fnc_getLoadout;
private _names = ["Rifleman", "Medic", "Sniper", "Pilot", "Recon lead with a long name for testing", "Diver", "Crew", "Engineer", "AT", "MG", "Officer", "Marksman", "Spotter"];
profileNamespace setVariable ["ace_arsenal_saved_loadouts", _names apply {[_x, +_data]}];
private _before = str (profileNamespace getVariable "ace_arsenal_saved_loadouts");
// broken stored values never stop the screen
{
    _x params ["_raw", "_want"];
    [([_raw] call axr_fnc_loClean) isEqualTo _want, "stored categories cleaned: " + (str _raw select [0, 60]), str ([_raw] call axr_fnc_loClean)] call axrtest_check;
} forEach [
    ["x", [1, [], []]], [[], [1, [], []]], [[2, ["A"], []], [1, [], []]],
    [[1, ["A", 5, "a", "", "  B  ", ["x"]], [["L", "a"], ["L", "B"], ["M", "Z"], 7, ["N"], ["", "A"]]], [1, ["A", "B"], [["L", "A"]]]],
    [[1, 7, 8], [1, [], []]]
];
profileNamespace setVariable ["axr_loadouts", [1, ["Infantry", "Air"], [["Rifleman", "Infantry"], ["Medic", "Infantry"], ["Pilot", "Air"]]]];
profileNamespace setVariable ["axr_layout", [1, [], [true, false], [-1, -1], [-1, -1]]];
call axrtest_open;
private _d = call axrtest_display;
2010 call axrtest_tab;
sleep 1.5;
private _fnc_ours = {
    private _all = [axr_ars get "gear"];
    {private _st = axr_ars get _x; _all append [_st get "group", _st get "headFold"]; _all append (_st get "chrome")} forEach ["left", "right"];
    {_all append _y} forEach (axr_ars getOrDefault ["marks", createHashMap]);
    {ctrlShown _x} count _all
};
[call _fnc_ours > 0, "our controls are shown before", str (call _fnc_ours)] call axrtest_check;
private _o = displayNull;
private _list = controlNull;
private _fnc_open = {
    createDialog "ace_arsenal_loadoutsDisplay";
    sleep 1.2;
    _o = findDisplay 1127002;
    _list = _o displayCtrl 302;
};
private _fnc_shown = {private _r = []; for "_i" from 0 to ((lnbSize _list) select 0) - 1 do {_r pushBack (_list lnbText [_i, 1])}; _r};
private _fnc_view = {
    private _c = axr_lo get "catList";
    for "_i" from 0 to (lbSize _c) - 1 do {if ((_c lbData _i) isEqualTo _this) exitWith {_c lbSetCurSel _i}};
    sleep 0.6;
};
// lnbSetCurSelRow raises no LBSelChanged (2026-12-23: ACE's buttons stayed off), a click does: call its two handlers
private _fnc_select = {
    private _row = (call _fnc_shown) find _this;
    _list lnbSetCurSelRow _row;
    [_o, _list, _row] call ace_arsenal_fnc_onSelChangedLoadouts;
    [] call axr_fnc_loSync;
    sleep 0.1;
};
private _fnc_of = {((axr_lo get "of") getOrDefault [toLower _this, ["", ""]]) select 1};
call _fnc_open;
[!isNull _o && {axr_lo isNotEqualTo createHashMap}, "loadout screen opens"] call axrtest_check;
[call _fnc_ours == 0, "nothing of ours stays on the Arsenal behind it", str (call _fnc_ours)] call axrtest_check;
[count (call _fnc_shown) == 13, "all 13 loadouts, each once", str (call _fnc_shown)] call axrtest_check;
private _side = ctrlPosition ((axr_lo get "column") select 0);
private _main = ctrlPosition (_o displayCtrl 3);
[(_side select 0) >= safeZoneX && {(_side select 0) + (_side select 2) < _main select 0} && {(_main select 0) + (_main select 2) <= safeZoneX + safeZoneW + 0.001} && {(_main select 1) + (_main select 3) < safeZoneY + safeZoneH - 9 * pixelH * pixelGridNoUIScale * 0.25}, "both panels on the screen and apart", str [_side, _main]] call axrtest_check;
"80_lo_all" call axrtest_shot;
"Infantry" call _fnc_view;
[(call _fnc_shown) isEqualTo ["Medic", "Rifleman"], "category shows its two loadouts", str (call _fnc_shown)] call axrtest_check;
"" call _fnc_view;
[count (call _fnc_shown) == 10, "ten without a category", str count (call _fnc_shown)] call axrtest_check;
// quick changes while ACE still fills: no row twice
{private _c = axr_lo get "catList"; _c lbSetCurSel _x} forEach [0, 1, 2, 0];
sleep 1;
private _now = call _fnc_shown;
[count _now == 13 && {count (_now arrayIntersect _now) == 13}, "quick changes: no loadout twice", str count _now] call axrtest_check;
// new category, bad names
(axr_lo get "edit") ctrlSetText "  Special  forces ";
["new"] call axr_fnc_loEdit;
["Special  forces" in (axr_lo get "cats"), "new category", str (axr_lo get "cats")] call axrtest_check;
{(axr_lo get "edit") ctrlSetText _x; ["new"] call axr_fnc_loEdit} forEach ["", "   ", "INFANTRY", "*"];
[count (axr_lo get "cats") == 3, "empty and existing names are refused", str (axr_lo get "cats")] call axrtest_check;
// into another category through the field
"*" call _fnc_view;
"Sniper" call _fnc_select;
private _combo = axr_lo get "combo";
for "_i" from 0 to (lbSize _combo) - 1 do {if ((_combo lbData _i) == "Special  forces") exitWith {_combo lbSetCurSel _i}};
sleep 0.2;
["Sniper" call _fnc_of == "Special  forces", "field moves the selected loadout"] call axrtest_check;
[lnbCurSelRow _list >= 0, "it stays selected in 'All'"] call axrtest_check;
// ACE's rename and delete
(_o displayCtrl 303) ctrlSetText "Sniper 2";
[_o, _o displayCtrl 308] call ace_arsenal_fnc_buttonLoadoutsRename;
[] call axr_fnc_loSync;
["Sniper 2" call _fnc_of == "Special  forces" && {"Sniper" call _fnc_of == ""}, "a renamed loadout keeps its category", str (values (axr_lo get "of"))] call axrtest_check;
"Pilot" call _fnc_select;
[_o, _o displayCtrl 307] call ace_arsenal_fnc_buttonLoadoutsDelete;
[] call axr_fnc_loSync;
["Pilot" call _fnc_of == "" && {!("Pilot" in (call _fnc_shown))}, "a deleted loadout leaves its category"] call axrtest_check;
// save inside a category
"Air" call _fnc_view;
[(call _fnc_shown) isEqualTo [], "category 'Air' is empty now", str (call _fnc_shown)] call axrtest_check;
(_o displayCtrl 303) ctrlSetText "New pilot";
[_o, _o displayCtrl 304] call ace_arsenal_fnc_buttonLoadoutsSave;
sleep 0.6;
["New pilot" call _fnc_of == "Air" && {(call _fnc_shown) isEqualTo ["New pilot"]}, "saved into the open category", str [call _fnc_shown, "New pilot" call _fnc_of]] call axrtest_check;
[_o, _o displayCtrl 304] call ace_arsenal_fnc_buttonLoadoutsSave;
sleep 0.4;
["New pilot" call _fnc_of == "Air" && {count (call _fnc_shown) == 1}, "saving over it changes nothing here"] call axrtest_check;
"81_lo_category" call axrtest_shot;
// search inside a category, and in all (more than ten, ACE fills in two frames)
"*" call _fnc_view;
(_o displayCtrl 309) ctrlSetText "man";
[_o, _o displayCtrl 309] call ace_arsenal_fnc_handleLoadoutsSearchbar;
sleep 0.5;
[(call _fnc_shown) isEqualTo ["Marksman", "Rifleman"], "search in all", str (call _fnc_shown)] call axrtest_check;
"Infantry" call _fnc_view;
[(call _fnc_shown) isEqualTo ["Rifleman"], "search inside a category", str (call _fnc_shown)] call axrtest_check;
(_o displayCtrl 309) ctrlSetText "";
[_o, _o displayCtrl 309] call ace_arsenal_fnc_handleLoadoutsSearchbar;
sleep 0.5;
[count (call _fnc_shown) == 2, "search cleared", str (call _fnc_shown)] call axrtest_check;
// rename and delete a category
(axr_lo get "edit") ctrlSetText "Foot";
["rename"] call axr_fnc_loEdit;
sleep 0.3;
["Medic" call _fnc_of == "Foot" && {(axr_lo get "view") == "Foot"}, "category renamed with its loadouts"] call axrtest_check;
["delete"] call axr_fnc_loEdit;
["Foot" in (axr_lo get "cats"), "first click on delete only asks"] call axrtest_check;
"82_lo_sure" call axrtest_shot;
// the picture may take longer than the four seconds the question stands: ask again
(axr_lo) set ["sure", -1];
["delete"] call axr_fnc_loEdit;
["delete"] call axr_fnc_loEdit;
sleep 0.5;
[!("Foot" in (axr_lo get "cats")) && {"Medic" call _fnc_of == ""} && {"Medic" in (call _fnc_shown)}, "second click deletes it, the loadouts stay", str (call _fnc_shown)] call axrtest_check;
// the other tab has no categories
[_o, _o displayCtrl 404] call ace_arsenal_fnc_loadoutsChangeTab;
sleep 0.5;
[{ctrlShown _x} count (axr_lo get "column") == 0, "default loadouts: no categories"] call axrtest_check;
"83_lo_default" call axrtest_shot;
[_o, _o displayCtrl 402] call ace_arsenal_fnc_loadoutsChangeTab;
sleep 0.6;
[{!ctrlShown _x} count (axr_lo get "column") == 0 && {count (call _fnc_shown) == 13}, "back in my loadouts", str count (call _fnc_shown)] call axrtest_check;
// load through ACE, close, open again
"Medic" call _fnc_select;
player addItemToUniform "FirstAidKit";
[_o, _o displayCtrl 305] call ace_arsenal_fnc_buttonLoadoutsLoad;
sleep 0.5;
if (!isNull findDisplay 1127002) then {(findDisplay 1127002) closeDisplay 2};
sleep 1.2;
[axr_lo isEqualTo createHashMap && {call _fnc_ours > 0}, "closed: our controls are back", str (call _fnc_ours)] call axrtest_check;
"84_lo_closed" call axrtest_shot;
private _stored = profileNamespace getVariable ["axr_loadouts", []];
[(_stored param [1, []]) isEqualTo ["Air", "Special  forces"] && {count (_stored param [2, []]) == 2}, "categories stored in the profile", str _stored] call axrtest_check;
call _fnc_open;
[(axr_lo get "cats") isEqualTo ["Air", "Special  forces"] && {"New pilot" call _fnc_of == "Air"}, "there again after opening it again"] call axrtest_check;
_o closeDisplay 2;
sleep 0.8;
// ACE's own data: only what its own buttons changed
private _saved = profileNamespace getVariable "ace_arsenal_saved_loadouts";
[count _saved == 13 && {_saved findIf {count _x != 2 || {count (_x select 1) != count _data}} == -1}, "ACE's saved loadouts keep their format", str count _saved] call axrtest_check;
// setting off: ACE's own screen
axr_enableLoadouts = false;
call _fnc_open;
[axr_lo isEqualTo createHashMap && {ctrlShown (_o displayCtrl 301)} && {((ctrlPosition (_o displayCtrl 3)) select 2) < 161 * pixelW * pixelGridNoUIScale * 0.25}, "setting off: ACE's own screen"] call axrtest_check;
"85_lo_off" call axrtest_shot;
_o closeDisplay 2;
sleep 0.6;
axr_enableLoadouts = true;
call axrtest_close;
profileNamespace setVariable ["ace_arsenal_saved_loadouts", _old];
profileNamespace setVariable ["axr_loadouts", nil];
profileNamespace setVariable ["axr_layout", nil];
