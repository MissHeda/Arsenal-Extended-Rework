/*
 * ace_arsenal_displayOpened: collapse the item lists, create the two option panels, the gear button and the catalogue
 * button, start the frame handler.
 * ACE fills the left panel after this event, so the collapsed lists are in place before any row is created.
 * Arguments: 0: Arsenal display <DISPLAY>
 */
params [["_display", displayNull, [displayNull]]];
if (!axr_active || {isNull _display}) exitWith {};

axr_ars = createHashMapFromArray [["display", _display], ["loadouts", false], ["fromZeus", !isNull findDisplay 312], ["decorate", false], ["presentCache", createHashMap]];

if (is3DEN) then {
    aceax_arsenal_edenEntity = (uiNamespace getVariable ["bis_fnc_3DENEntityMenu_data", []]) param [1, objNull];
    aceax_arsenal_textureOptions = "";
    if (!isNull aceax_arsenal_edenEntity) then {
        private _attr = aceax_arsenal_edenEntity get3DENAttribute "aceax_textureOptions";
        if (_attr isNotEqualTo [] && {(_attr select 0) isEqualType ""}) then {aceax_arsenal_textureOptions = _attr select 0};
    };
};

if (axr_enableArsenal) then {[false] call axr_fnc_filterVirtual};

{axr_ars set [_x select 0, ([_display] + _x) call axr_fnc_uiCreate]} forEach [
    ["left", 9990000, 13, 9980000, 9900000, 9700000],
    ["right", 9600000, 14, 9610000, 9620000, 9660000]
];
// ACE's sorting empties the right-hand text of every row: write the model labels again afterwards
{(_display displayCtrl _x) ctrlAddEventHandler ["LBSelChanged", {axr_ars set ["decorateLeft", true]}]} forEach [16, 161];
{(_display displayCtrl _x) ctrlAddEventHandler ["LBSelChanged", {axr_ars set ["decorateRight", true]}]} forEach [17, 171];
{
    (_display displayCtrl _x) ctrlAddEventHandler ["LBSelChanged", {if (!axr_sortFilling) then {axr_sortDirty set [0, true]}}];
} forEach [16, 161];
{
    (_display displayCtrl _x) ctrlAddEventHandler ["LBSelChanged", {if (!axr_sortFilling) then {axr_sortDirty set [1, true]}}];
} forEach [17, 171];
axr_sortDirty = [false, false];
call axr_fnc_sortNames;   // here as well: no postInit in 3DEN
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

// every opening starts with everything unfolded (Mia 2026-12-25): a click on an item always shows its options. What
// earlier versions stored is dropped. ACE's positions as they are now are the base
axr_layout = [[]] call axr_fnc_layoutClean;
if (!isNil {profileNamespace getVariable "axr_layout"}) then {profileNamespace setVariable ["axr_layout", nil]};
private _base = createHashMap;
{
    private _ctrl = _display displayCtrl _x;
    if (!isNull _ctrl) then {_base set [_x, ctrlPosition _ctrl]};
} forEach [3, 4, 5, 6, 7, 8, 18, 19, 41, 42];
// one line per side (Mia 2026-12-26), the squares at the inner end, as big as the magnifier of ACE. Left: search bar, magnifier,
// catalogue, gear. Right: as ACE has it. The left search bar gives up the room
private _gap = (round (pixelGridNoUIScale * 0.125) max 1) * pixelW;
private _search = _base get 41;
private _searchBar = _base get 18;
if (!isNil "_search" && {!isNil "_searchBar"}) then {
    _search params ["_sx", "_sy", "_sw", "_sh"];
    private _step = _sw + _gap;
    _base set ["gear", [_sx, _sy, _sw, _sh]];
    _base set ["catalogLeft", [_sx - _step, _sy, _sw, _sh]];
    _base set [41, [_sx - 2 * _step, _sy, _sw, _sh]];
    _base set [18, [_searchBar select 0, _searchBar select 1, (_searchBar select 2) - 2 * _step, _searchBar select 3]];
};
axr_ars set ["base", _base];
[_display] call axr_fnc_catButton;
[_display] call axr_fnc_garageButton;
// opens our settings. Also there when the grouping is off, or it could not be switched on again from here
private _gear = _display ctrlCreate ["axr_ui_gear", 9990100];
_gear ctrlSetTooltip localize "STR_axr_set_open";
_gear ctrlAddEventHandler ["ButtonClick", {call axr_fnc_setOpen}];
axr_ars set ["gear", _gear];
// font size and row height of the lists: the rows are as high as they were when the display was created
axr_listMetrics = nil;
{[_x] call axr_fnc_listMetrics} forEach [13, 14, 15];
call axr_fnc_layoutApply;

// arrow keys: always in the list that was used last
_display displayAddEventHandler ["KeyDown", {[_this select 0, _this select 1] call axr_fnc_key}];

// CBA's per-frame handlers do not run in 3DEN; Draw3D does (ACE uses it for the Arsenal camera)
axr_ars set ["tick", addMissionEventHandler ["Draw3D", {call axr_fnc_tick}]];
