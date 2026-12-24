/*
 * axr_fnc_rowLabels - the text on the right of every row of a list:
 *  - the grey model label of a row with options (setting; as in Arsenal Extended, also in the attachment list). A label
 *    that would run into the row's name is left out.
 * Arguments: 0: list <CONTROL>  1: root <STRING> "CfgWeapons" / "CfgVehicles" / "CfgGlasses"
 */
params [["_list", controlNull, [controlNull]], ["_root", "", [""]]];
if (isNull _list || {_root == ""}) exitWith {};
([ctrlIDC _list] call axr_fnc_listMetrics) params ["_font", "", "_rowH"];
private _size = ctrlFontHeight _list;   // ACE's setting, not the config's size
private _measure = _font != "" && {_size > 0};
// room for name and label, the name always comes first (measured in pictures at 1024x768 and 1920x1080): the engine puts
// a margin of 0.0078 before and after the picture, between name and label and around the mod icon. Pictures are one row
// high, a weapon's or attachment's up to two rows wide; the scroll bar takes 0.0217
private _isRight = ctrlIDC _list == 14;
private _wide = _isRight || {(missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1]) in [2002, 2004, 2006, 2020]};
private _margin = 0.0078;
private _row = _rowH / pixelH * pixelW;
private _base = ((ctrlPosition _list) select 2) - 0.0217 - 3 * _margin - ([1, 2] select _wide) * _row;
for "_i" from 0 to (lbSize _list) - 1 do {
    private _cls = _list lbData _i;
    private _text = "";
    private _m = if (axr_showLabel && {_cls != ""} && {[_isRight, _root, _cls] call axr_fnc_hasOptions}) then {[_root, _cls, false] call axr_fnc_modelOf} else {nil};
    if (!isNil "_m" && {!((_m select 0) getOrDefault ["auto", false])}) then {
        _text = (_m select 0) getOrDefaultCall ["label", {
            getText (configFile >> "XtdGearModels" >> ((_m select 0) get "root") >> ((_m select 0) get "name") >> "label")
        }, true];
        // only a name that a mod gave its own items: not the ready-made data for the game and ACE, which comes from this
        // mod, Arsenal Extended or its data mods (Mia 2026-12-24)
        private _own = (_m select 0) getOrDefaultCall ["ownLabel", {
            (configSourceAddonList (configFile >> "XtdGearModels" >> ((_m select 0) get "root") >> ((_m select 0) get "name"))) findIf {
                private _addon = toLowerANSI _x;
                (_addon select [0, 6]) != "aceax_" && {(_addon select [0, 4]) != "axr_"}
            } != -1
        }, true];
        if (!_own) then {_text = ""};
        if (_text != "" && {_measure} && {((_list lbText _i) getTextWidth [_font, _size]) + (_text getTextWidth [_font, _size]) > _base - ([3 * _margin + _row, 2 * _margin] select ((_list lbPictureRight _i) == ""))}) then {
            _text = "";
        };
    };
    if ((_list lbTextRight _i) isEqualTo _text) then {continue};
    _list lbSetTextRight [_i, _text];
    _list lbSetColorRight [_i, [0.5, 0.5, 0.5, 1]];
    _list lbSetSelectColorRight [_i, [0, 0, 0, 1]];
};
