/*
 * axr_fnc_sortClass - ACE remembers a sort by its title, which depends on the language and may change with an update. Kept is
 * the class instead. ACE's lists hold [id, title, code, condition], the id is <class><L|R><2-digit tab>.
 * Arguments: 0: side <NUMBER> 0 left, 1 right  1: class, or title <STRING>  2: from title to class <BOOL> (default false)
 * Return: title, or class <STRING>, "" = there is no such sort
 */
params [["_side", 0], ["_what", ""], ["_toClass", false]];
if (_what == "") exitWith {""};
private _found = "";
{
    {
        if (_x isEqualTo []) then {continue};
        _x params ["_id", "_title"];
        private _class = _id select [0, count _id - 3];
        if (([_class, _title] select _toClass) == _what) exitWith {_found = [_title, _class] select _toClass};
    } forEach _x;
    if (_found != "") exitWith {};
} forEach (missionNamespace getVariable [["ace_arsenal_sortListLeftPanel", "ace_arsenal_sortListRightPanel"] select _side, []]);
_found
