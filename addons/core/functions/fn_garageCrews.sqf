/*
 * axr_fnc_garageCrews - ACE's test mission hides everything around the player in the Arsenal, and so does the garage: who sits in a
 * vehicle (one placed by Zeus) is not in allMissionObjects and stayed in the picture; nor are the squares below the
 * vehicles (axr_fnc_garagePlace). Zeus itself has to go on.
 * Arguments: 0: hide <BOOL>  1: vehicle that stays <OBJECT> (default none)
 */
params [["_hide", false, [false]], ["_except", objNull, [objNull]]];
{
    if (_x != _except) then {
        {
            if (_x != player) then {
                _x enableSimulation !_hide;
                _x hideObject _hide;
            };
        } forEach crew _x;
    };
} forEach vehicles;
{_x hideObject _hide} forEach axr_garagePads;
if (_hide) then {{if (!isNull _x) then {_x enableSimulation true}} forEach [curatorCamera, getAssignedCuratorLogic player, missionNamespace getVariable ["axr_zeusLogic", objNull]]};
