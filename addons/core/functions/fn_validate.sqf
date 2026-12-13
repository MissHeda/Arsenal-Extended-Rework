/*
 * axr_fnc_validate - checks the XtdGear data of every loaded mod and lists what is wrong, for mod authors.
 * Defects found while indexing (once per game start) plus checks per model:
 *   model-undefined    a class names a model that XtdGearModels does not define
 *   missing-class      XtdGearInfos entry for a class that does not exist
 *   duplicate-values   two classes of a model have the same option values (only the last one is reachable)
 *   option-undefined   options[] names an option the model (and Conventional) does not define
 *   option-no-values   an option without values[]
 *   value-not-listed   a class carries a value that values[] does not list (no button leads to it)
 *   value-undefined    values[] names a value without a class (no label, no picture)
 *   value-unused       values[] names a value no class has (the button never appears)
 *   no-classes         a model no visible class uses
 *
 * Arguments: 0: filter <STRING> only models / classes whose name contains this text (default: all)
 *            1: write to the RPT <BOOL> (default: true)
 * Return: <ARRAY> of [kind, root, model, detail]
 * Example: ["bwsk"] call axr_fnc_validate
 */
params [["_filter", "", [""]], ["_toLog", true, [true]]];
_filter = toLowerANSI _filter;
private _index = uiNamespace getVariable ["axr_index", createHashMap];
private _result = +(_index getOrDefault ["defects", []]);
private _conventional = configFile >> "XtdGearModels" >> "Conventional";
{
    private _rec = _y;
    private _root = _rec get "root";
    private _model = _rec get "name";
    if !(_rec get "defined") then {continue};
    private _cfg = configFile >> "XtdGearModels" >> _root >> _model;
    if (count (_rec get "byTuple") == 0) then {_result pushBack ["no-classes", _root, _model, ""]};
    {
        private _option = _x;
        private _def = _cfg >> _option;
        if (!isClass _def && {!isClass (_conventional >> _option)}) then {
            _result pushBack ["option-undefined", _root, _model, _option];
            continue
        };
        private _listed = (getArray (_def >> "values")) select {_x isEqualType ""};
        if (_listed isEqualTo []) then {_result pushBack ["option-no-values", _root, _model, _option]};
        private _strings = (_rec get "strings") select _forEachIndex;
        private _first = (_rec get "first") select _forEachIndex;
        private _present = (_rec get "present") select _forEachIndex;
        {
            if (_forEachIndex < count _listed) then {
                if (!isClass (_def >> _x) && {!isClass (_conventional >> _option >> _x)}) then {
                    _result pushBack ["value-undefined", _root, _model, format ["%1 = %2", _option, _x]];
                };
                if !(_present param [_forEachIndex, false]) then {
                    _result pushBack ["value-unused", _root, _model, format ["%1 = %2", _option, _x]];
                };
            } else {
                _result pushBack ["value-not-listed", _root, _model, format ["%1 = '%2' (e.g. %3)", _option, _x, _first param [_forEachIndex, "?"]]];
            };
        } forEach _strings;
    } forEach (_rec get "options");
} forEach (_index getOrDefault ["models", createHashMap]);

if (_filter != "") then {
    _result = _result select {_filter in (toLowerANSI ((_x select 2) + " " + (_x select 3)))};
};
if (_toLog) then {
    [0, format ["validate: %1 findings%2", count _result, ["", " for '" + _filter + "'"] select (_filter != "")]] call axr_fnc_log;
    {[1, format ["validate %1: %2 >> %3  %4", _x select 0, _x select 1, _x select 2, _x select 3]] call axr_fnc_log} forEach _result;
};
_result
