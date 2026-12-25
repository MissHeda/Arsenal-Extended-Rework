/*
 * axr_fnc_sortNames - "Sort alphabetically" of ACE compares names with axr_fnc_sortName (numbers by their size). ACE keeps
 * its sorts as [name, title, code, condition] per tab; its own code for this one is empty (the name decides alone).
 * May be called again: other mods can make ACE build its sorts anew.
 */
private _new = false;
{
    {
        {
            if (((_x param [0, ""]) select [0, 18]) == "ACE_alphabetically" && {!("axr_fnc_sortName" in str (_x select 2))}) then {
                _x set [2, {([_this select 0] call axr_fnc_sortName) + toString [1]}];   // ACE puts the name right behind it: "Mag" before "Mag (Tracer)"
                _new = true;
            };
        } forEach _x;
    } forEach (missionNamespace getVariable [_x, []]);
} forEach ["ace_arsenal_sortListLeftPanel", "ace_arsenal_sortListRightPanel"];
if (!_new) exitWith {};
// values ACE kept from its own code (its cache outlives the mission)
private _cache = uiNamespace getVariable ["ace_arsenal_sortCache", createHashMap];
{if ((_x select [0, 18]) == "ACE_alphabetically") then {_cache deleteAt _x}} forEach keys _cache;
