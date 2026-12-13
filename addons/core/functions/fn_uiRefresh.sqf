/*
 * axr_fnc_uiRefresh - check marks, grey states and tooltips of a panel (Arsenal Extended: refreshCheckboxes).
 * One index lookup per button, whatever the size of the model.
 *   checked: the value of the current class (compared without case, like Arsenal Extended)
 *   enabled: an exact match exists, or - for alwaysSelectable options - any class with the value
 * The button itself stays clickable so that it can show why a value is not available.
 * Arguments: 0: side <STRING>
 */
params ["_side"];
private _st = axr_ars get _side;
private _rec = _st get "rec";
if (isNil "_rec") exitWith {};
private _values = _st get "values";
private _ids = _st get "ids";
private _allowed = _st get "allowed";
private _options = _st get "options";
private _textures = _st get "textures";
private _root = _rec get "root";
private _unit = missionNamespace getVariable ["ace_arsenal_center", objNull];
private _name = _rec get "name";
private _tipNone = localize "STR_axr_tip_none";
private _tipWeak = localize "STR_axr_tip_weak";
private _tipRequires = localize "STR_axr_tip_requires";
{
    _x params ["_base", "_kind", "_oi", "_vi", "_value", "_check", "_button", "_edit", ["_desc", ""]];
    if (_kind == 0) then {
        private _always = (_options select _oi) select 6;
        ([_rec, _ids, _oi, _value, [0, 1] select _always, _allowed] call axr_fnc_find) params ["_target", "_exact"];
        private _checked = _value == (_values param [_oi, ""]);
        // the value of the item itself is never greyed, also when a restricted Arsenal does not hold the item
        if (_checked) then {_target = _st get "cls"; _exact = true};
        private _enabled = _target != "";
        _check cbSetChecked _checked;
        _check ctrlEnable _enabled;
        if (_always) then {_button ctrlSetBackgroundColor ([[0.4, 0.4, 0.4, 0.4], [0, 0, 0, 0]] select _exact)};
        _button ctrlSetTextColor (if (_exact) then {[1, 1, 1, 1]} else {[[0.6, 0.6, 0.6, 0.8], [0.9, 0.9, 0.9, 0.9]] select _enabled});
        _button setVariable ["axr_ok", _enabled];
        private _tip = if (_exact) then {
            format ["%1\n%2", getText (configFile >> _root >> _target >> "displayName"), _target]
        } else {
            [_tipNone, _tipWeak] select _enabled
        };
        _button ctrlSetTooltip ([_desc + "\n" + _tip, _tip] select (_desc == ""));
    } else {
        private _option = _textures select _oi;
        private _current = if (isNull _unit) then {""} else {_unit getVariable [_name + "_" + (_option select 0), ""]};
        private _enabled = true;
        {
            _x params ["_reqIndex", "_reqValue"];
            _enabled = _enabled && {(_values param [_reqIndex, ""]) == _reqValue};
        } forEach (_option select 7);
        if (isNull _edit) then {
            _check cbSetChecked (_value == _current);
            _check ctrlEnable _enabled;
            _button ctrlSetTextColor ([[0.6, 0.6, 0.6, 0.8], [1, 1, 1, 1]] select _enabled);
            _button setVariable ["axr_ok", _enabled];
            _button ctrlSetTooltip (([_desc, ["", _tipRequires] select !_enabled] select {_x != ""}) joinString "\n");
        } else {
            if (ctrlText _edit isNotEqualTo _current) then {_edit ctrlSetText _current};
            _edit ctrlEnable _enabled;
        };
    };
} forEach (_st get "cells");
