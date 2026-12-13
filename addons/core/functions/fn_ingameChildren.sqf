/*
 * axr_fnc_ingameChildren - the actions of one option (Arsenal Extended: generateActions).
 * Arguments: 0: target <OBJECT>  1: unused  2: [player, layout, option index, option actions, item given back]
 * Return: actions <ARRAY>
 */
params ["_target", "", "_params"];
_params params ["_player", "_layout", "_optionIndex", "_optionActions", "_itemBack"];
private _actions = [];
{
    private _itemInGame = _x select 3;
    if (_itemInGame == "" || {_itemInGame == _itemBack} || {_itemInGame in (items _player)}) then {
        private _same = _itemBack == _itemInGame;
        _actions pushBack [[
            format ["gear_%1_%2_%3", _layout select 1, _optionIndex, _forEachIndex],
            _x select 0, _x select 1, {_this call axr_fnc_ingameChange}, {true}, {},
            [_player, _layout, _x select 0, _x select 2, ["", _itemBack] select !_same, ["", _itemInGame] select !_same, _x select 4, _x select 5]
        ] call ace_interact_menu_fnc_createAction, [], _target];
    };
} forEach _optionActions;
_actions
