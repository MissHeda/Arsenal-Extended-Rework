/*
 * axr_fnc_sortNames - "Sort alphabetically" of ACE compares names with axr_fnc_sortName (numbers by their size). ACE keeps
 * its sorts as [name, title, code, condition] per tab; its own code for this one is empty (the name decides alone).
 */
{
    {
        {
            if (((_x param [0, ""]) select [0, 18]) == "ACE_alphabetically") then {_x set [2, {_this call axr_fnc_sortName}]};
        } forEach _x;
    } forEach (missionNamespace getVariable [_x, []]);
} forEach ["ace_arsenal_sortListLeftPanel", "ace_arsenal_sortListRightPanel"];
