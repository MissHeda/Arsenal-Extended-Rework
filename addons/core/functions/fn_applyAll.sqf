/*
 * axr_fnc_applyAll - "apply to all gear": every other worn item whose model has an option of the same
 * name is switched to the value the item of the open tab has (same camouflage on uniform, vest, helmet...).
 * Only exact matches that the open Arsenal contains are used; items keep their content and attachments.
 */
private _ars = axr_ars;
private _display = _ars getOrDefault ["display", displayNull];
private _left = _ars get "left";
if (isNull _display || {isNil "_left"}) exitWith {};
private _source = _left get "rec";
private _unit = missionNamespace getVariable ["ace_arsenal_center", objNull];
if (isNil "_source" || {isNull _unit}) exitWith {};

private _want = createHashMap;   // lower-case option name -> value
{
    private _value = (_left get "values") param [_forEachIndex, ""];
    if (_value != "") then {_want set [toLowerANSI _x, _value]};
} forEach (_source get "options");

private _tabs = [2002, 2006, 2004, 2010, 2012, 2014, 2008, 2016, 2020, 2018];
private _loadout = getUnitLoadout _unit;
private _changed = 0;
{
    _x params ["_root", "_index", "_sub"];
    private _entry = _loadout select _index;
    private _cls = if (_sub == -1) then {_entry} else {if (_entry isEqualType []) then {_entry param [_sub, ""]} else {""}};
    if !(_cls isEqualType "") then {continue};
    if (_cls == "" || {_cls == (_left get "cls")}) then {continue};
    private _m = [_root, _cls] call axr_fnc_modelOf;
    if (isNil "_m") then {continue};
    private _rec = _m select 0;
    private _tab = _ars get ("tab" + str (_tabs select _forEachIndex));
    private _allowed = if (isNil "_tab") then {[]} else {
        [1, _tab select 3, _tab select 2, (_tab select 6) getOrDefault [_rec get "key", []], _tab select 7]
    };
    private _new = _cls;
    {
        private _wanted = _want get (toLowerANSI _x);
        if (!isNil "_wanted") then {
            ([_rec, _new] call axr_fnc_tupleOf) params ["_values", "_ids"];
            if ((_values select _forEachIndex) != _wanted) then {
                ([_rec, _ids, _forEachIndex, _wanted, 0, _allowed] call axr_fnc_find) params ["_target"];
                if (_target != "") then {_new = _target};
            };
        };
    } forEach (_rec get "options");
    if (_new != _cls) then {
        if (_sub == -1) then {_loadout set [_index, _new]} else {_entry set [_sub, _new]};
        _changed = _changed + 1;
    };
} forEach aceax_ingame_layout;

if (_changed > 0) then {
    private _insignia = [_unit] call BIS_fnc_getUnitInsignia;
    [_unit, ""] call BIS_fnc_setUnitInsignia;
    _unit setUnitLoadout _loadout;
    [_unit] call aceax_gearinfo_fnc_applyTextureOptions;
    [_unit, _insignia] call BIS_fnc_setUnitInsignia;
    call ace_arsenal_fnc_refresh;
};
[_display, format [localize "STR_axr_applyAll_done", _changed]] call ace_arsenal_fnc_message;
