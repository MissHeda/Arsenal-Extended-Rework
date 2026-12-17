/*
 * axr_fnc_setToggle - a check box of the settings window was clicked.
 * Switching the grouping of the left list off makes ACE list every single class. With a mod of 100,000 classes and
 * more that blocks the game for a long time, so this one change asks for a second click when a tab is that large.
 * Arguments: 0: settings display <DISPLAY>  1: setting <STRING>  2: wanted value <BOOL>
 */
params ["_display", "_name", "_value"];
private _note = _display getVariable ["axr_note", controlNull];
private _rows = 0;
if (_name == "axr_enableArsenal" && {!_value} && {!(_display getVariable ["axr_sure", false])}) then {
    {
        private _tab = axr_ars get ("tab" + str (_x select 0));
        if (!isNil "_tab") then {_rows = _rows max count (_tab select 2)};
    } forEach axr_meta;
};
if (_rows > 10000 && {(([_name] call axr_fnc_setSource) select 1) == ""}) then {
    _display setVariable ["axr_sure", true];
    _note ctrlSetText format [localize "STR_axr_set_sure", _rows];
} else {
    _display setVariable ["axr_sure", false];
    _note ctrlSetText "";
    [_name, _value] call axr_fnc_setWrite;
};
[_display] call axr_fnc_setRefresh;
