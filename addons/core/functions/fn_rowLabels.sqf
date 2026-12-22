/*
 * axr_fnc_rowLabels - the grey model label to the right of every row of a list that has one (as Arsenal Extended
 * shows it in the item list; also in the attachment list). A label that would run into the row's name is left out.
 * Arguments: 0: list <CONTROL>  1: root <STRING> "CfgWeapons" / "CfgVehicles" / "CfgGlasses"
 */
params [["_list", controlNull, [controlNull]], ["_root", "", [""]]];
if (isNull _list || {_root == ""}) exitWith {};
private _font = ([ctrlIDC _list] call axr_fnc_listMetrics) select 0;
private _size = ctrlFontHeight _list;   // ACE's setting, not the config's size
private _measure = _font != "" && {_size > 0};
// room for name and label in grid, measured in pictures: the row less the scroll bar (5.5), the picture on the left
// (a weapon's or attachment's is up to two rows wide), a gap (2) and the mod icon on the right, if there is one
private _gw = pixelW * pixelGridNoUIScale * 0.25;
private _wide = ctrlIDC _list == 14 || {(missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1]) in [2002, 2004, 2006, 2020]};
private _base = (((ctrlPosition _list) select 2) / _gw) - 5.5 - ([10.5, 17.5] select _wide) - 2 - ([0, 7] select axr_rowIcon);
for "_i" from 0 to (lbSize _list) - 1 do {
    private _m = [_root, _list lbData _i, false] call axr_fnc_modelOf;
    if (!isNil "_m" && {!((_m select 0) getOrDefault ["auto", false])}) then {
        private _label = (_m select 0) getOrDefaultCall ["label", {
            getText (configFile >> "XtdGearModels" >> ((_m select 0) get "root") >> ((_m select 0) get "name") >> "label")
        }, true];
        if (_label != "" && {_measure} && {((_list lbText _i) getTextWidth [_font, _size]) + (_label getTextWidth [_font, _size]) > _gw * (_base - ([13, 3.5] select ((_list lbPictureRight _i) == "")))}) then {
            _label = "";
        };
        _list lbSetTextRight [_i, _label];
        _list lbSetColorRight [_i, [0.5, 0.5, 0.5, 1]];
        _list lbSetSelectColorRight [_i, [0, 0, 0, 1]];
    };
};
