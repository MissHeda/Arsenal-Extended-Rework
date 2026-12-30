/*
 * axr_fnc_uiPick - equips the class a button led to: rewrites the selected list row and lets ACE handle
 * the change exactly as if that row had been selected (Arsenal Extended's method).
 * In the catalogue nothing is put on yet: the class becomes the marked one.
 * Arguments: 0: side <STRING>  1: class <STRING>
 */
params ["_side", "_target"];
private _ars = axr_ars;
private _st = _ars get _side;
private _rec = _st get "rec";
if (isNil "_rec") exitWith {};
if (_side == "cat") exitWith {[_target] call axr_fnc_catVariant};
if (_side == "vehL") exitWith {["pick", ["class", _target]] call axr_veh_fnc_later};
if (_side == "veh") exitWith {[_target] call axr_veh_fnc_variant};
private _root = _rec get "root";
private _key = _rec get "key";
private _cfg = configFile >> _root >> _target;
private _name = getText (_cfg >> "displayName");
private _picture = getText (_cfg >> "picture");
private _unit = missionNamespace getVariable ["ace_arsenal_center", objNull];
private _list = _st get "list";

if (_side == "left") exitWith {
    private _i = lbCurSel _list;
    if (_i < 0) exitWith {};
    private _previous = _list lbData _i;
    private _m = [_root, _previous] call axr_fnc_modelOf;
    // the selected row must be this model's row (it is not when the worn item is not part of the Arsenal)
    if (isNil "_m" || {((_m select 0) get "key") isNotEqualTo _key}) exitWith {};
    private _tab = _ars get ("tab" + str ace_arsenal_currentLeftPanel);
    if (!isNil "_tab") then {
        (_tab select 4) deleteAt _previous;
        (_tab select 4) set [_target, nil];
        (_tab select 5) set [_key, _target];
    };
    _list lbSetData [_i, _target];
    _list lbSetText [_i, _name];
    _list lbSetTooltip [_i, format ["%1\n%2", _name, _target]];
    _list lbSetPicture [_i, _picture];
    [_list, _i] call ace_arsenal_fnc_onSelChangedLeft;
    _st set ["sig", ""];
    ["axr_variantChanged", [_unit, _root, _rec get "name", _target, "left"]] call CBA_fnc_localEvent;
};

if ((_st get "mode") == "att") exitWith {
    private _i = lbCurSel _list;
    if (_i < 0) exitWith {};
    _list lbSetData [_i, _target];
    _list lbSetText [_i, _name];
    _list lbSetTooltip [_i, format ["%1\n%2", _name, _target]];
    _list lbSetPicture [_i, _picture];
    [_list, _i] call ace_arsenal_fnc_onSelChangedRight;
    _st set ["sig", ""];
    ["axr_variantChanged", [_unit, _root, _rec get "name", _target, "attachment"]] call CBA_fnc_localEvent;
};

// container content: a row with an amount keeps its class; the variant gets its own row
private _row = lnbCurSelRow _list;
if (_row < 0) exitWith {};
private _found = -1;
for "_r" from 0 to ((lnbSize _list) select 0) - 1 do {
    if ((_list lnbData [_r, 0]) == _target) exitWith {_found = _r};
};
if (_found < 0) then {
    if (parseNumber (_list lnbText [_row, 2]) == 0) then {
        _found = _row;
    } else {
        _found = _list lnbAddRow ["", _name, "0"];
    };
    _list lnbSetText [[_found, 1], _name];
    _list lnbSetData [[_found, 0], _target];
    // 1: carried, but not offered by this Arsenal; ACE adds none of it. Goes with the class, not with the row
    _list lnbSetValue [[_found, 2], parseNumber !(_target in ace_arsenal_virtualItemsFlat)];
    _list lnbSetPicture [[_found, 0], _picture];
    _list lnbSetTooltip [[_found, 0], format ["%1\n%2", _name, _target]];
    [_list] call axr_fnc_cargoGrey;
};
_ars set ["decorate", true];   // the symbol of a new row
_list lnbSetCurSelRow _found;
_st set ["sig", ""];
["axr_variantChanged", [_unit, _root, _rec get "name", _target, "container"]] call CBA_fnc_localEvent;
