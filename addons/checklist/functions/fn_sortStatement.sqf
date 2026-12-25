// Statement of the "Sort by checklist" sort (ace_arsenal_sorts >> axr_sortChecklist). With "Sort mods together" on
// (axr_cl_grouped of the sorted side) it groups the rows by the same mod the checklist shows (fn_configMod),
// Vanilla first (char 1 sorts before any name, ACE uses it as filler); off, the name alone.
// ACE passes no side. ACE's fnc_sortPanel calls this with its private _sortName in scope, the sort ID
// <class><L|R><2-digit tab> (e.g. "axr_sortChecklistR04"), which is also the key of its sort cache, so the value is
// cached per side. Missing (other caller, changed ACE): left.
// Params: 0: item config <CONFIG>
params [["_cfg", configNull]];
private _side = 0;
if (!isNil "_sortName" && {_sortName isEqualType ""} && {count _sortName > 3}) then {
    _side = parseNumber ((_sortName select [count _sortName - 3, 1]) == "R");
};
private _natural = ([_cfg] call axr_fnc_sortName) + toString [1];   // then by name, numbers by their size
if !((missionNamespace getVariable ["axr_cl_grouped", [true, true]]) param [_side, true]) exitWith {_natural};
([_cfg] call axr_cl_fnc_configMod) params ["_key", "_name"];
if (_key == "#vanilla") exitWith {toString [1] + _natural};
(toLower _name) + toString [1] + _natural
