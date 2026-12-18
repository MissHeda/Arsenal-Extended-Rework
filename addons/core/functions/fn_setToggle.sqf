/*
 * axr_fnc_setToggle - a check box of the settings window was clicked.
 * Switching the grouping of the left list (or auto-grouping) off makes ACE list every single class. With a mod of
 * 100,000 classes and more that blocks the game for a long time, so these ask for a second click when a tab of
 * everything ACE can list would get more than 10,000 rows. Measured on ACE's full lists, not on the open box.
 * Arguments: 0: settings display <DISPLAY>  1: setting <STRING>  2: wanted value <BOOL>
 */
params ["_display", "_name", "_value"];
private _note = _display getVariable ["axr_note", controlNull];
private _sure = _display getVariable ["axr_sure", ""];
private _rows = 0;
if (!_value && {_sure != _name}) then {
    if (_name == "axr_enableArsenal") then {
        private _cfg = uiNamespace getVariable ["ace_arsenal_configItems", createHashMap];
        {
            _x params ["", "_virt", "_sub"];
            private _tab = _cfg getOrDefault [_virt, createHashMap];
            if (_sub != -1) then {_tab = _tab getOrDefault [_sub, createHashMap]};
            _rows = _rows max count _tab;
        } forEach axr_meta;
    };
    if (_name == "axr_enableAuto") then {_rows = ["*", true] call axr_fnc_setBroad};
};
_display setVariable ["axr_sureText", nil];   // a text waiting for its second Enter is given up with the note
if (_rows > 10000 && {(([_name] call axr_fnc_setSource) select 1) == ""}) then {
    _display setVariable ["axr_sure", _name];
    _note ctrlSetText format [localize "STR_axr_set_sure", _rows toFixed 0];
} else {
    _display setVariable ["axr_sure", ""];
    _note ctrlSetText "";
    if ([_name, _value] call axr_fnc_setWrite && {_sure == _name}) then {
        call axr_fnc_setFlush;   // the game may block now: the changes so far go to CBA first
    };
};
[_display] call axr_fnc_setRefresh;
