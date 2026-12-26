// Classes a side shows although their mod is unticked: what the unit wears or carries, with "Include favorites" also
// ACE's favourites. Used by the filter of the panels (fn_filterPanel) and by the catalogue (axr_fnc_catChecked).
// Params: 0: side <NUMBER> 0 left / 1 right. Return: hashmap with lower-case class names as keys
params [["_side", 0, [0]]];
// Lower case on both sides: ACE compares with == (case-insensitive), hashmap keys are case-sensitive
private _keep = createHashMap;
{
    if (_x isEqualType "" && {_x != ""}) then {_keep set [toLowerANSI _x, true]};
} forEach ((flatten (missionNamespace getVariable ["ace_arsenal_currentItems", []])) + [
    missionNamespace getVariable ["ace_arsenal_currentFace", ""],
    missionNamespace getVariable ["ace_arsenal_currentVoice", ""],
    missionNamespace getVariable ["ace_arsenal_currentInsignia", ""]
]);

if (axr_cl_favorites select _side) then {
    private _favorites = missionNamespace getVariable ["ace_arsenal_favorites", createHashMap];
    if (_favorites isEqualType createHashMap) then {
        {
            if (_x isEqualType "") then {_keep set [toLowerANSI _x, true]};
        } forEach keys _favorites;
    };
};
_keep
