/*
 * ace_arsenal_displayOpened: collapse the item lists, create the two option panels and the gear button, start the
 * frame handler.
 * ACE fills the left panel after this event, so the collapsed lists are in place before any row is created.
 * Arguments: 0: Arsenal display <DISPLAY>
 */
params [["_display", displayNull, [displayNull]]];
if (!axr_active || {isNull _display}) exitWith {};

axr_ars = createHashMapFromArray [["display", _display], ["loadouts", false], ["decorate", false], ["presentCache", createHashMap]];

if (is3DEN) then {
    aceax_arsenal_edenEntity = (uiNamespace getVariable ["bis_fnc_3DENEntityMenu_data", []]) param [1, objNull];
    aceax_arsenal_textureOptions = "";
    if (!isNull aceax_arsenal_edenEntity) then {
        private _attr = aceax_arsenal_edenEntity get3DENAttribute "aceax_textureOptions";
        if (_attr isNotEqualTo [] && {(_attr select 0) isEqualType ""}) then {aceax_arsenal_textureOptions = _attr select 0};
    };
};

if (axr_enableArsenal) then {[false] call axr_fnc_filterVirtual};

{
    _x params ["_side", "_idcGroup", "_idcList", "_titleBase", "_valueBase", "_overflowBase"];
    private _list = _display displayCtrl _idcList;
    // the panel's surface first: drawn below its scrolling content
    private _plate = _display ctrlCreate ["axr_ui_plate", -1];
    private _group = _display ctrlCreate ["RscControlsGroupNoHScrollbars", _idcGroup];
    _group ctrlSetPosition [0, 0, 0, 0];
    _group ctrlShow false;
    _group ctrlCommit 0;
    // label and author keep their IDCs for scripts written for Arsenal Extended; the header bar shows them
    {(_display ctrlCreate [_x, _idcGroup + 1 + _forEachIndex, _group]) ctrlShow false} forEach ["axr_ui_label", "axr_ui_author"];
    // header bar on the display (it does not scroll): name, author, fold arrow; axr_fnc_uiLayout places it
    private _chrome = [_plate] + (["axr_ui_bar", "axr_ui_barTitle", "axr_ui_barAuthor", "axr_ui_barArrow"] apply {_display ctrlCreate [_x, -1]});
    {
        _x ctrlShow false;
        _x ctrlEnable false;
    } forEach _chrome;
    // a click on the header bar folds the whole panel (axr_fnc_uiFold)
    private _headFold = _display ctrlCreate ["axr_ui_fold", -1];
    _headFold ctrlShow false;
    _headFold setVariable ["axr_fold", [_side, ""]];
    _headFold ctrlSetTooltip localize "STR_axr_fold_panel_tip";
    _headFold ctrlAddEventHandler ["ButtonClick", {[_this select 0] call axr_fnc_uiFold}];
    axr_ars set [_side, createHashMapFromArray [
        ["side", _side], ["group", _group], ["list", _list], ["orig", ctrlPosition _list], ["idcGroup", _idcGroup],
        ["headFold", _headFold], ["chrome", _chrome],
        ["titleBase", _titleBase], ["valueBase", _valueBase], ["overflowBase", _overflowBase],
        ["ctrls", []], ["blocks", []], ["cells", []], ["cfgOf", createHashMap], ["sig", ""], ["mode", ""],
        ["stamp", ""], ["gen", 0], ["height", 0]
    ]];
} forEach [
    ["left", 9990000, 13, 9980000, 9900000, 9700000],
    ["right", 9600000, 14, 9610000, 9620000, 9660000]
];
// ACE's sorting empties the right-hand text of every row: write the model labels again afterwards
{
    (_display displayCtrl _x) ctrlAddEventHandler ["LBSelChanged", {axr_ars set ["decorate", true]}];
} forEach [16, 161, 17, 171];
// a click on a row belongs to its list, also when the selection hides a panel and the engine moves the focus at once
{
    (_display displayCtrl _x) ctrlAddEventHandler ["MouseButtonDown", {
        axr_ars set ["keyList", _this select 0];
        axr_ars set ["listAt", diag_tickTime];
    }];
} forEach [13, 14, 15];
private _right = axr_ars get "right";
_right set ["list14", _display displayCtrl 14];
_right set ["list15", _display displayCtrl 15];
_right set ["orig14", ctrlPosition (_display displayCtrl 14)];
_right set ["orig15", ctrlPosition (_display displayCtrl 15)];

// layout of the player (list widths, panel heights, folded blocks): ACE's positions as they are now are the base
axr_layout = [profileNamespace getVariable ["axr_layout", []]] call axr_fnc_layoutClean;
axr_ars set ["layoutDirty", false];
axr_ars set ["drag", []];
axr_ars set ["layoutOn", axr_enableLayout];
private _base = createHashMap;
{
    private _ctrl = _display displayCtrl _x;
    if (!isNull _ctrl) then {_base set [_x, ctrlPosition _ctrl]};
} forEach [3, 4, 13, 16, 18, 41, 52, 53, 54, 5, 6, 7, 14, 15, 17, 19, 42];
// the direction combos stand right of the sort combos, as wide (the checklist may have parked them already)
{
    _x params ["_dir", "_sort"];
    private _p = _base get _sort;
    if (!isNil "_p") then {_base set [_dir, [(_p select 0) + (_p select 2), _p select 1, _p select 2, _p select 3]]};
} forEach [[161, 16], [171, 17]];
// the gear button takes the end of the left search bar: the bar gets shorter, ACE's magnifier moves left
private _search = _base get 41;
private _searchBar = _base get 18;
if (!isNil "_search" && {!isNil "_searchBar"}) then {
    _search params ["_sx", "_sy", "_sw", "_sh"];
    _base set ["gear", [_sx, _sy, _sw, _sh]];
    _base set [41, [_sx - _sw, _sy, _sw, _sh]];
    _base set [18, [_searchBar select 0, _searchBar select 1, (_searchBar select 2) - _sw, _searchBar select 3]];
};
axr_ars set ["base", _base];
// opens our settings. Also there when the grouping is off, or it could not be switched on again from here
private _gear = _display ctrlCreate ["axr_ui_gear", 9990100];
_gear ctrlSetTooltip localize "STR_axr_set_open";
_gear ctrlAddEventHandler ["ButtonClick", {call axr_fnc_setOpen}];
_gear ctrlAddEventHandler ["MouseEnter", {(_this select 0) ctrlSetTextColor [1, 1, 1, 1]}];
_gear ctrlAddEventHandler ["MouseExit", {(_this select 0) ctrlSetTextColor [0.65, 0.65, 0.65, 1]}];
axr_ars set ["gear", _gear];
{
    _x params ["_side", "_name"];
    private _grip = _display ctrlCreate ["axr_ui_gripW", -1];
    _grip ctrlShow false;
    _grip setVariable ["axr_grip", ["w", _side]];
    _grip ctrlSetTooltip localize "STR_axr_grip_w_tip";
    _grip ctrlMapAnimAdd [0, 0.01, [-1e5, -1e5]];   // nothing of the map to draw there
    ctrlMapAnimCommit _grip;
    _grip ctrlAddEventHandler ["MouseButtonDown", {(_this select [0, 4]) call axr_fnc_layoutGrip}];
    _grip ctrlAddEventHandler ["MouseButtonDblClick", {((_this select [0, 4]) + [true]) call axr_fnc_layoutGrip}];
    _grip ctrlAddEventHandler ["MouseButtonUp", {axr_ars set ["drag", []]}];
    axr_ars set [_name, _grip];
} forEach [["left", "gripWleft"], ["right", "gripWright"]];
private _mark = _display ctrlCreate ["axr_ui_gripMark", -1];
_mark ctrlShow false;
_mark ctrlEnable false;
axr_ars set ["gripMark", _mark];
// a drag ends where the button is let go, whatever is under the mouse then
_display displayAddEventHandler ["MouseButtonUp", {
    if ((_this select 1) == 0) then {axr_ars set ["drag", []]};
    false
}];
// font size and row height of the lists: the rows are as high as they were when the display was created
axr_listMetrics = nil;
{[_x] call axr_fnc_listMetrics} forEach [13, 14, 15];
call axr_fnc_applyScale;
call axr_fnc_layoutWidth;

// arrow keys: always in the list that was used last
_display displayAddEventHandler ["KeyDown", {[_this select 0, _this select 1] call axr_fnc_key}];

// CBA's per-frame handlers do not run in 3DEN; Draw3D does (ACE uses it for the Arsenal camera)
axr_ars set ["tick", addMissionEventHandler ["Draw3D", {call axr_fnc_tick}]];
