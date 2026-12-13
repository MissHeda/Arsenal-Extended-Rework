/*
 * axr_fnc_ingameActions - children of the ACE self action "Gear" (Arsenal Extended: aceSelfActions).
 * One action per value the worn item can be changed to in the field (changeingame > 0, exact match,
 * the item a value needs is in the inventory). Lookups use the index.
 * Arguments: 0: target <OBJECT>      Return: actions <ARRAY>
 */
params ["_target"];
if !(missionNamespace getVariable ["axr_enableIngame", true]) exitWith {[]};
private _actions = [];
private _player = ACE_player;
private _loadout = getUnitLoadout _player;
{
    private _layout = _x;
    _x params ["_classRoot", "_loadoutIndex", "_loadoutSecondary"];
    private _config = _loadout select _loadoutIndex;
    if (_loadoutSecondary != -1) then {
        _config = if (_config isEqualType [] && {_loadoutSecondary < count _config}) then {_config select _loadoutSecondary} else {""};
    };
    if !(_config isEqualType "") then {continue};
    private _m = [_classRoot, _config] call axr_fnc_modelOf;
    if (isNil "_m") then {continue};
    private _rec = _m select 0;
    if (_rec get "auto") then {continue};
    private _model = _rec get "name";
    ([_rec, _config] call axr_fnc_tupleOf) params ["_optionsValues", "_ids"];
    {
        _x params ["_optionName", "_optionLabel", "_optionIcon", "_optionInGame", "_values"];
        private _optionIndex = _forEachIndex;
        if (_optionInGame > 0) then {
            private _optionValue = _optionsValues param [_optionIndex, ""];
            private _optionActions = [];
            private _itemBack = "";
            {
                _x params ["_valueName", "", "", "_valueIcon", "", "", "_valueAction", "_valueInGame", "_itemInGame", "_valueDelay"];
                if (_valueInGame > 0) then {
                    if (_valueName != _optionValue) then {
                        ([_rec, _ids, _optionIndex, _valueName, 0, []] call axr_fnc_find) params ["_preview"];
                        if (_preview != "") then {
                            _optionActions pushBack [_valueAction, _valueIcon, _preview, _itemInGame, _valueDelay, [_model, _optionName, _valueName]];
                        };
                    } else {
                        _itemBack = _itemInGame;
                    };
                };
            } forEach _values;
            private _actionParams = [_player, _layout, _optionIndex, _optionActions, _itemBack];
            switch (count _optionActions) do {
                case 0: {};
                case 1: {
                    private _single = [_target, "", _actionParams] call axr_fnc_ingameChildren;
                    if (_single isNotEqualTo []) then {_actions pushBack (_single select 0)};
                };
                default {
                    _actions pushBack [[
                        format ["gear_%1_%2", _layout select 1, _optionIndex],
                        _optionLabel, _optionIcon, {}, {true}, {_this call axr_fnc_ingameChildren}, _actionParams
                    ] call ace_interact_menu_fnc_createAction, [], _target];
                };
            };
        };
    } forEach ([_rec, "options"] call axr_fnc_modelDef);
} forEach aceax_ingame_layout;
_actions
