/*
 * axr_fnc_uiPick - equips the class a button led to: rewrites the selected list row and lets ACE handle
 * the change exactly as if that row had been selected (Arsenal Extended's method).
 * Arguments: 0: side <STRING>  1: class <STRING>
 */
params ["_side", "_target"];
private _ars = axr_ars;
private _st = _ars get _side;
private _rec = _st get "rec";
if (isNil "_rec") exitWith {};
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
    if (axr_rememberVariant) then {
        private _last = profileNamespace getVariable ["axr_lastVariant", createHashMap];
        if !(_last isEqualType createHashMap) then {_last = createHashMap};
        _last set [_key, _target];
        profileNamespace setVariable ["axr_lastVariant", _last];
    };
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
        _list lnbSetValue [[_found, 2], 0];
    };
    _list lnbSetText [[_found, 1], _name];
    _list lnbSetData [[_found, 0], _target];
    _list lnbSetPicture [[_found, 0], _picture];
    _list lnbSetTooltip [[_found, 0], format ["%1\n%2", _name, _target]];
    if (!isNull _unit) then {
        private _panel = missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1];
        private _container = switch (_panel) do {
            case 2010: {uniformContainer _unit};
            case 2012: {vestContainer _unit};
            default {backpackContainer _unit};
        };
        private _items = switch (_panel) do {
            case 2010: {uniformItems _unit};
            case 2012: {vestItems _unit};
            default {backpackItems _unit};
        };
        [_list, _container, _items isNotEqualTo []] call ace_arsenal_fnc_updateRightPanel;
    };
};
_list lnbSetCurSelRow _found;
_st set ["sig", ""];
["axr_variantChanged", [_unit, _root, _rec get "name", _target, "container"]] call CBA_fnc_localEvent;
