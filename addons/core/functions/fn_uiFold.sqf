/*
 * axr_fnc_uiFold - a click on the title of an option block folds the block away or opens it; a click on the panel's
 * header (model label and author) folds the whole panel down to that header.
 * A folded block keeps its title; its values are only hidden, nothing is rebuilt. Folded blocks are remembered by
 * option name ("o:" option, "t:" texture option), for every model that has that option; the panel per side.
 * Arguments: 0: fold button <CONTROL>
 */
params [["_ctrl", controlNull, [controlNull]]];
if (isNull _ctrl || {!axr_enableLayout}) exitWith {};
_ctrl getVariable ["axr_fold", []] params [["_side", ""], ["_key", ""]];
private _i = ["left", "right"] find _side;
if (_i < 0) exitWith {};
if (_key == "") then {
    private _panel = axr_layout select 2;
    _panel set [_i, !(_panel select _i)];
} else {
    private _keys = axr_layout select 1;
    private _at = _keys find _key;
    if (_at >= 0) then {_keys deleteAt _at} else {if (count _keys < 500) then {_keys pushBack _key}};
};
axr_ars set ["layoutDirty", true];
[_side] call axr_fnc_uiLayout;
