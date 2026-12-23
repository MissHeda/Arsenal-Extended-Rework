/*
 * axr_fnc_rowLabels - the text on the right of every row of a list:
 *  - the grey model label (setting, as Arsenal Extended shows it in the item list; also in the attachment list). A label
 *    that would run into the row's name is left out.
 *  - blanks where the "has options" symbol stands (axr_fnc_rowIcons): the engine cuts a long name off before the
 *    right-hand text, so it ends at the symbol as it does at the mod icon.
 * Arguments: 0: list <CONTROL>  1: root <STRING> "CfgWeapons" / "CfgVehicles" / "CfgGlasses"
 */
params [["_list", controlNull, [controlNull]], ["_root", "", [""]]];
if (isNull _list || {_root == ""}) exitWith {};
([ctrlIDC _list] call axr_fnc_listMetrics) params ["_font", "", "_rowH"];
private _size = ctrlFontHeight _list;   // ACE's setting, not the config's size
private _measure = _font != "" && {_size > 0};
private _gw = pixelW * pixelGridNoUIScale * 0.25;
private _gh = pixelH * pixelGridNoUIScale * 0.25;
// room for name and label in grid, measured in pictures: the row less the scroll bar (5.5), the picture on the left
// (a weapon's or attachment's is up to two rows wide), a gap (2) and the mod icon on the right, if there is one
private _isRight = ctrlIDC _list == 14;
private _wide = _isRight || {(missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1]) in [2002, 2004, 2006, 2020]};
private _base = (((ctrlPosition _list) select 2) / _gw) - 5.5 - ([10.5, 17.5] select _wide) - 2 - ([0, 7] select axr_rowIcon);
// the symbol's width and gap in blanks
private _blanks = "";
if (axr_rowIcon && {_measure}) then {
    private _one = (("a          a" getTextWidth [_font, _size]) - ("aa" getTextWidth [_font, _size])) / 10;
    if (_one > 0) then {
        for "_n" from 1 to ((ceil (((((0.72 * _rowH / _gh) min 7) + 2) * _gw) / _one)) min 60) do {_blanks = _blanks + " "};
    };
};
for "_i" from 0 to (lbSize _list) - 1 do {
    private _cls = _list lbData _i;
    private _text = "";
    private _m = if (axr_rowLabel && {_cls != ""}) then {[_root, _cls, false] call axr_fnc_modelOf} else {nil};
    if (!isNil "_m" && {!((_m select 0) getOrDefault ["auto", false])}) then {
        _text = (_m select 0) getOrDefaultCall ["label", {
            getText (configFile >> "XtdGearModels" >> ((_m select 0) get "root") >> ((_m select 0) get "name") >> "label")
        }, true];
        if (_text != "" && {_measure} && {((_list lbText _i) getTextWidth [_font, _size]) + (_text getTextWidth [_font, _size]) > _gw * (_base - ([13, 3.5] select ((_list lbPictureRight _i) == "")))}) then {
            _text = "";
        };
    };
    if (_blanks != "" && {([_isRight, _root, _cls] call axr_fnc_rowSymbol) != ""}) then {_text = _blanks + _text};
    if ((_list lbTextRight _i) isEqualTo _text) then {continue};
    _list lbSetTextRight [_i, _text];
    _list lbSetColorRight [_i, [0.5, 0.5, 0.5, 1]];
    _list lbSetSelectColorRight [_i, [0, 0, 0, 1]];
};
