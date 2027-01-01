/*
 * axr_veh_fnc_onLoad - the window opens: hides the vehicle, puts a copy that only exists here in its place, camera, lists.
 * Arguments: 0: display <DISPLAY>
 */
params ["_display"];
if (isNil "axr_veh_s") exitWith {_display closeDisplay 2};
private _s = axr_veh_s;
_s set ["display", _display];
private _mode = _s get "mode";
private _target = _s get "target";

// ----- view -----
_s set ["view", [cameraOn, cameraView, player]];
private _curator = curatorCamera;
if (!isNull _curator) then {_s set ["curator", [getPosASL _curator, vectorDir _curator, vectorUp _curator]]};
cutText ["", "PLAIN"];
showCommandingMenu "";
if (!is3DEN) then {["axr_vehicles", [false, true, true, true, true, true, true, false, true, true]] call ace_common_fnc_showHud};
if (!isNull _target) then {
    private _speed = velocity _target;   // hidden it has none any more
    private _hide = [_target] + crew _target + attachedObjects _target;
    if (!is3DEN && {player distance _target < 30}) then {_hide pushBackUnique player};
    _hide = _hide select {!isObjectHidden _x};
    {_x hideObject true} forEach _hide;
    _s set ["hide", _hide];
    // the copy stands inside it: still simulated, the two would push and damage each other
    if (!is3DEN && {local _target} && {simulationEnabled _target || {_target getVariable ["axr_veh_frozen", false]}}) then {
        _s set ["frozen", _speed];
        _target setVariable ["axr_veh_frozen", true];
        _target enableSimulation false;
    };
};
// as ACE: light, to see the vehicle at night too
private _light = "#lightpoint" createVehicleLocal (ASLToAGL (_s get "pos"));
_light setLightBrightness 1;
_light setLightAmbient [1, 1, 1];
_light setLightColor [0, 0, 0];
_light setPosASL ((_s get "pos") vectorAdd [0, 0, 12]);
_s set ["light", _light];
if (is3DEN) then {
    // as ACE: the editor's vision mode, no editor interface
    _s set ["vision", -2 call BIS_fnc_3DENVisionMode];
    ["ShowInterface", false] spawn BIS_fnc_3DENInterface;
    if (get3DENActionState "toggleMap" > 0) then {do3DENAction "toggleMap"};
};
// people in it and beside it: the copy moves a little and must not hurt them (axr_veh_fnc_onUnload ends it)
if (_mode == "real" && {!isMultiplayer}) then {
    private _people = crew _target + (_target nearEntities ["CAManBase", 30]);
    {[_x, 1e7] call axr_veh_keepSafe} forEach _people;
    _s set ["safe", _people];
};
private _camera = "camera" camCreate (ASLToAGL (_s get "pos"));
_camera cameraEffect ["internal", "back"];
_camera camPrepareFocus [-1, -1];
_camera camPrepareFov 0.35;
_camera camCommitPrepared 0;
showCinemaBorder false;
_s set ["camera", _camera];
_s set ["cam", [0, 35, 10, [0, 0, 0]]];

// ----- controls -----
{(_display displayCtrl _x) ctrlSetFontHeight ((missionNamespace getVariable ["ace_arsenal_fontHeight", 4.5]) * pixelH * pixelGridNoUIScale * 0.25)} forEach [13, 14, 15];
if (_mode == "mission") then {
    (_display displayCtrl 10 controlsGroupCtrl 1001) ctrlSetText localize "STR_A3_RscDisplayArsenal_ButtonOK";
    (_display displayCtrl 10 controlsGroupCtrl 1001) ctrlSetTooltip localize "STR_axr_veh_try_tip";
    _s set ["black", 4];
};
["load"] call axr_veh_fnc_sorts;

// ----- the vehicle -----
private _start = _s get "start";
private _class = _start getOrDefault ["class", ""];
private _index = call axr_veh_fnc_index;
if (_class == "") then {
    // ACE's test mission, nothing chosen yet: the first car of the list
    private _first = ((_index get "tabs") findIf {_x isNotEqualTo []}) max 0;
    _class = "B_MRAP_01_F";
    if !(isClass (configFile >> "CfgVehicles" >> _class)) then {_class = ((_index get "rows") get (((_index get "tabs") select _first) select 0)) select 0};
};
_s set ["tabL", (((_index get "row") getOrDefault [toLowerANSI _class, ["", 0]]) select 1)];
[_class, _start] call axr_veh_fnc_spawn;
_s set ["first", +(_s get "record")];
// tabs of other mods
{
    private _button = _display displayCtrl (2229 + _forEachIndex);
    _button ctrlSetText (_x select 1);
    _button ctrlSetTooltip (_x select 2);
} forEach (_s get "custom");
for "_i" from 29 + count (_s get "custom") to 38 do {{(_display displayCtrl (_x + _i)) ctrlShow false} forEach [2200, 2300]};
// the list of items as in the Arsenal: families with the option panel below, + at the scroll bar, logos of the mods (axr_veh_fnc_tick)
private _items = _display displayCtrl 15;
private _st = [_display, "veh", 9600000, 15, 9610000, 9620000, 9660000] call axr_fnc_uiCreate;
private _table = createHashMapFromArray [["display", _display], ["right", _st], ["digits", "0000"], ["amountGap", 0.35], ["plusClick", {[1] call axr_veh_fnc_amount}]];
_st set ["display", _display];
_st set ["window", _table];
_st set ["orig15", ctrlPosition _items];
_s set ["table", _table];
// and the versions of a vehicle below the left list
private _versions = [_display, "vehL", 8600000, 13, 8610000, 8620000, 8700000] call axr_fnc_uiCreate;
_versions set ["display", _display];
_table set ["left", _versions];
// and the crew below the right one (axr_veh_fnc_equip)
private _crew = [_display, "vehC", 8800000, 14, 8810000, 8820000, 8860000] call axr_fnc_uiCreate;
_crew set ["display", _display];
_s set ["crewPanel", _crew];
{axr_ars set _x} forEach [["veh", _st], ["vehL", _versions], ["vehC", _crew], ["presentCache", createHashMap]];
if (isNil "axr_layout") then {axr_layout = [[]] call axr_fnc_layoutClean};
{[_x] call axr_fnc_uiLayout} forEach ["veh", "vehL"];
// the bright bar of the marked row in the other list
private _strip = _display ctrlCreate ["axr_ui_plate", -1];
_strip ctrlEnable false;
_strip ctrlShow false;
_strip ctrlSetBackgroundColor [1, 1, 1, 0.3];
_s set ["strip", _strip];
[_s get "tabL"] call axr_veh_fnc_fillLeft;
[_s get "tabR"] call axr_veh_fnc_fillRight;
_s set ["draw", addMissionEventHandler ["Draw3D", {call axr_veh_fnc_tick}]];
ctrlSetFocus (_display displayCtrl 13);
["axr_veh_opened", [_display, _mode, _s get "preview"]] call CBA_fnc_localEvent;
call axr_veh_fnc_bar;
