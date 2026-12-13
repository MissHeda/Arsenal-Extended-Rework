/*
 * axr_fnc_ingameChange - swaps one worn item for its variant in the field (Arsenal Extended: changeGear).
 * Keeps insignia, texture options, night vision state and TFAR long range radio settings, takes the item
 * the value needs and gives back the one the old value held. Raises aceax_ingame_optionChanged.
 * Arguments: 0, 1: unused  2: [player, layout, action label, class, give back, consume, delay, [model, option, value]]
 */
params ["", "", "_params"];
_params params ["_player", "", "_actionLabel", "", "", "", ["_delay", 2]];

private _callback = {
    params ["_args"];
    _args params ["_player", "_layout", "", "_config", "_giveBack", "_consume", "", ["_optionInfos", []]];
    private _insignia = [_player] call BIS_fnc_getUnitInsignia;
    // setUnitLoadout clears the insignia without BIS_fnc_setUnitInsignia knowing: reset its cache first
    [_player, ""] call BIS_fnc_setUnitInsignia;

    private _loadout = getUnitLoadout _player;
    _layout params ["", "_loadoutIndex", "_loadoutSecondary"];
    if (_loadoutSecondary == -1) then {
        _loadout set [_loadoutIndex, _config];
    } else {
        (_loadout select _loadoutIndex) set [_loadoutSecondary, _config];
    };
    private _nvgState = currentVisionMode _player;

    // TFAR long range radio settings do not survive setUnitLoadout
    private _lrSettings = [];
    private _tfar = isClass (configFile >> "CfgPatches" >> "tfar_core") && {!isNil "TFAR_fnc_isLRRadio"};
    if (_tfar && {[(_loadout select 5) param [0, ""]] call TFAR_fnc_isLRRadio}) then {
        _lrSettings = (_player call TFAR_fnc_backpackLr) call TFAR_fnc_getLrSettings;
    };

    _player setUnitLoadout _loadout;
    [_player] call aceax_gearinfo_fnc_applyTextureOptions;
    [_player, _insignia] call BIS_fnc_setUnitInsignia;
    if (_consume != "") then {_player removeItem _consume};
    if (_giveBack != "") then {_player addItem _giveBack};

    if (_tfar && {_lrSettings isNotEqualTo []} && {[backpack _player] call TFAR_fnc_isLRRadio}) then {
        [_player call TFAR_fnc_backpackLr, +_lrSettings] call TFAR_fnc_setLrSettings;
    };
    private _nvg = hmd _player;
    if (_nvg != "" && {_nvgState > 0} && {"NVG" in (getArray (configFile >> "CfgWeapons" >> _nvg >> "visionMode"))}) then {
        _player action ["nvGoggles", _player];
    };
    ["aceax_ingame_optionChanged", [_player, _optionInfos]] call CBA_fnc_localEvent;
};

if (_delay <= 0) exitWith {[_params] call _callback};
// the ACE progress bar does not work inside a vehicle: wait there instead
if (isNull objectParent _player) then {
    [_delay, _params, _callback, {}, _actionLabel + "..."] call ace_common_fnc_progressBar;
} else {
    [_callback, [_params], _delay] call CBA_fnc_waitAndExecute;
};
