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
    private _group = _display ctrlCreate ["RscControlsGroupNoHScrollbars", _idcGroup];
    _group ctrlSetPosition [0, 0, 0, 0];
    _group ctrlShow false;
    _group ctrlCommit 0;
    _display ctrlCreate ["axr_ui_label", _idcGroup + 1, _group];
    _display ctrlCreate ["axr_ui_author", _idcGroup + 2, _group];
    axr_ars set [_side, createHashMapFromArray [
        ["side", _side], ["group", _group], ["list", _list], ["orig", ctrlPosition _list], ["idcGroup", _idcGroup],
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
} forEach [16, 161];
private _right = axr_ars get "right";
_right set ["list14", _display displayCtrl 14];
_right set ["list15", _display displayCtrl 15];
_right set ["orig14", ctrlPosition (_display displayCtrl 14)];
_right set ["orig15", ctrlPosition (_display displayCtrl 15)];

// gear button in the free corner above the right tab column: opens our settings. Also there when the grouping is
// off, or it could not be switched on again from here
private _gear = _display ctrlCreate ["axr_ui_gear", 9990100];
_gear ctrlSetTooltip localize "STR_axr_set_open";
_gear ctrlAddEventHandler ["ButtonClick", {call axr_fnc_setOpen}];
axr_ars set ["gear", _gear];

// CBA's per-frame handlers do not run in 3DEN; Draw3D does (ACE uses it for the Arsenal camera)
axr_ars set ["tick", addMissionEventHandler ["Draw3D", {call axr_fnc_tick}]];
