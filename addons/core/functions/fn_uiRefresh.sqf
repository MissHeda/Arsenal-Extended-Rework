/*
 * axr_fnc_uiRefresh - check marks and grey states of a panel (Arsenal Extended: refreshCheckboxes).
 * One index lookup per button, whatever the size of the model.
 *   checked: the value of the current class (compared without case, like Arsenal Extended)
 *   enabled: an exact match exists, or - for alwaysSelectable options - any class with the value
 * A value that is not available is grey and a click on it does nothing (axr_fnc_uiClick finds no class), as in
 * Arsenal Extended. Only its check box is disabled, though: the engine tells a disabled button nothing about the
 * mouse, and the button has to show the tooltip that names the blocker (axr_fnc_uiHint).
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
private _unit = missionNamespace getVariable ["ace_arsenal_center", objNull];
private _name = _rec get "name";
// axr_state: see axr_fnc_uiHint. The hint belonged to the previous state of the panel
private _fnc_state = {
    params ["_ctrl", "_state"];
    _ctrl setVariable ["axr_state", _state];
    if (_ctrl getVariable ["axr_hinted", false]) then {
        _ctrl setVariable ["axr_hinted", false];
        _ctrl ctrlSetTooltip (_ctrl getVariable ["axr_desc", ""]);
    };
};
// the chosen value: a tick (off by default) and a white border (on), each a setting; both off: no sign (Mia 2026-12-24).
// A value that cannot be picked: dark with stripes (setting, on), else picture dimmed under a grey veil
private _fnc_grey = {
    params ["_button", "_enabled", "_check"];
    [_button, cbChecked _check] call axr_fnc_uiBorder;
    // faded, not hidden: the layout shows and hides it with its block
    private _fade = parseNumber !axr_showTick;
    if (ctrlFade _check != _fade) then {
        _check ctrlSetFade _fade;
        _check ctrlCommit 0;
    };
    // stripes (setting) darken by themselves; never on the chosen value
    private _striped = axr_showStripes && {!_enabled} && {!cbChecked _check};
    [_button, _striped] call axr_fnc_uiStripes;
    private _plain = _enabled || _striped;
    private _text = _button getVariable ["axr_text", controlNull];
    _text ctrlSetBackgroundColor ([[0.45, 0.45, 0.45, 0.35], [0, 0, 0, 0]] select _plain);
    (_button getVariable ["axr_pic", controlNull]) ctrlSetTextColor (
        // the pictures of vehicles are white: the text on them would not be readable
        if (_side == "vehL" || {(_rec get "root") == "CfgVehicles" && {((_rec get "key") find "axr_veh|") == 0}}) then {[1, 1, 1, 0.3]} else {[[1, 1, 1, 0.45], [1, 1, 1, 1]] select _plain}
    );
    // dark letters of a light value are lost on the darkened one: white with an outline there
    if (_text getVariable ["axr_light", false]) then {
        _text ctrlSetShadow ([0, 2] select _striped);
        if (_striped) then {_text ctrlSetTextColor [1, 1, 1, 0.85]} else {
            if ((ctrlTextColor _text) select 0 > 0.5) then {_text ctrlSetTextColor [0.06, 0.06, 0.06, 1]};
        };
    };
};
{
    _x params ["_base", "_kind", "_oi", "_vi", "_value", "_check", "_button", "_edit"];
    if (_kind == 0) then {
        private _always = (_options select _oi) select 6;
        ([_rec, _ids, _oi, _value, [0, 1] select _always, _allowed] call axr_fnc_find) params ["_target", "_exact"];
        private _checked = _value == (_values param [_oi, ""]);
        // the value of the item itself is never greyed, also when a restricted Arsenal does not hold the item
        if (_checked) then {_target = _st get "cls"; _exact = true};
        private _enabled = _target != "";
        _check cbSetChecked _checked;
        _check ctrlEnable _enabled;
        // everything that can be picked looks the same, also what changes other options with it (Mia 2026-12-25)
        private _text = _button getVariable ["axr_text", _button];
        private _shade = [1, 0.06] select (_text getVariable ["axr_light", false]);
        _text ctrlSetTextColor [_shade, _shade, _shade, [0.7, 1] select _enabled];
        [_button, _enabled, _check] call _fnc_grey;
        [_button, if (_exact) then {0} else {[1, 2] select _enabled}] call _fnc_state;
    } else {
        private _option = _textures select _oi;
        private _current = if (isNull _unit) then {""} else {_unit getVariable [_name + "_" + (_option select 0), ""]};
        private _enabled = true;
        {
            _x params ["_reqIndex", "_reqValue"];
            _enabled = _enabled && {_reqIndex >= 0} && {(_values param [_reqIndex, ""]) == _reqValue};
        } forEach (_option select 7);
        if (isNull _edit) then {
            _check cbSetChecked (_value == _current);
            _check ctrlEnable _enabled;   // Arsenal Extended leaves the button of a texture value alone
            [_button, _enabled, _check] call _fnc_grey;
            [_button, [1, 0] select _enabled] call _fnc_state;
        } else {
            if (ctrlText _edit isNotEqualTo _current) then {_edit ctrlSetText _current};
            _edit ctrlEnable _enabled;
            private _cover = _edit getVariable ["axr_cover", controlNull];
            _cover setVariable ["axr_blocked", !_enabled];
            _cover ctrlShow (!_enabled && {!(_edit getVariable ["axr_folded", false])});
            [_cover, [1, 0] select _enabled] call _fnc_state;
        };
    };
} forEach (_st get "cells");
// after a click the mouse still stands on the value: its tooltip stays complete
private _hover = axr_ars getOrDefault ["hover", controlNull];
if (!isNull _hover) then {[_hover] call axr_fnc_uiHint};
