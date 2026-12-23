/*
 * axr_fnc_cargoGrey - ACE greys the rows of the container list that do not fit any more; again after we added a row.
 * Arguments: 0: container list <CONTROL>
 */
params ["_list"];
private _unit = missionNamespace getVariable ["ace_arsenal_center", objNull];
if (isNull _unit) exitWith {};
(switch (missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1]) do {
    case 2010: {[uniformContainer _unit, uniformItems _unit]};
    case 2012: {[vestContainer _unit, vestItems _unit]};
    default {[backpackContainer _unit, backpackItems _unit]};
}) params ["_container", "_items"];
[_list, _container, _items isNotEqualTo []] call ace_arsenal_fnc_updateRightPanel;
