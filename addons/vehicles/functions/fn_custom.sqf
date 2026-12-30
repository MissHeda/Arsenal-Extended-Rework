/*
 * axr_veh_fnc_custom - tabs that ACE itself (tools, food, medical) and other mods add to the right side of its Arsenal
 * (ace_arsenal_fnc_addRightPanelButton): the same ones here, below ACE's own, without gaps.
 * Return: [[classes, picture, tooltip], ...], at most ten
 */
private _list = [];
{
    if (!isNil "_x" && {_x isEqualType []}) then {
        _x params [["_items", [], [[]]], ["_picture", "", [""]], ["_tip", "", [""]]];
        if (_items isNotEqualTo []) then {_list pushBack [_items, _picture, _tip]};
    };
} forEach (missionNamespace getVariable ["ace_arsenal_customRightPanelButtons", []]);
_list
