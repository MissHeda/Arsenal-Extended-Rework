/*
 * axr_fnc_listMetrics - font, font size and row height of one of ACE's Arsenal lists, from the display's config
 * (found by IDC, nested groups included; expressions in quotes evaluated). Cached per IDC for the game.
 * Arguments: 0: IDC <NUMBER>
 * Return: [font <STRING>, config size <NUMBER>, row height <NUMBER>, colour of the selected row <ARRAY>] (size / row height 0 when not found)
 */
params [["_idc", -1, [0]]];
if (isNil "axr_listMetrics") then {axr_listMetrics = createHashMap};
private _known = axr_listMetrics get _idc;
if (!isNil "_known") exitWith {_known};
private _found = configNull;
private _walk = {
    params ["_cfg"];
    {
        if (getNumber (_x >> "idc") == _idc && {_idc >= 0}) exitWith {_found = _x};
        if (isClass (_x >> "controls")) then {[_x >> "controls"] call _walk};
        if (!isNull _found) exitWith {};
    } forEach ("true" configClasses _cfg);
};
[configFile >> "ace_arsenal_display" >> "controls"] call _walk;
private _num = {
    params ["_entry"];
    private _v = if (isText _entry) then {call compile getText _entry} else {getNumber _entry};
    if (isNil "_v" || {!(_v isEqualType 0)} || {!finite _v}) then {0} else {_v}
};
private _result = if (isNull _found) then {["", 0, 0, [1, 1, 1, 0.5]]} else {
    // without a rowHeight the engine takes the config's sizeEx; the smaller font ACE sets at opening
    // (ctrlSetFontHeight, its setting "font height") does not change the rows (28 px = 7 grid at 1600x900)
    private _size = [_found >> "sizeEx"] call _num;
    private _row = [_found >> "rowHeight"] call _num;
    private _colour = (getArray (_found >> "colorSelectBackground")) apply {if (_x isEqualType "") then {call compile _x} else {_x}};
    if (count _colour != 4 || {_colour findIf {isNil "_x" || {!(_x isEqualType 0)}} != -1}) then {_colour = [1, 1, 1, 0.5]};
    [getText (_found >> "font"), _size, [_row, _size] select (_row <= 0), _colour]
};
axr_listMetrics set [_idc, _result];
_result
