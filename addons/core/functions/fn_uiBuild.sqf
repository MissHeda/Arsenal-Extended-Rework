/*
 * axr_fnc_uiBuild - creates the controls of an option panel (Arsenal Extended: generateOptionsUI).
 * Control IDCs of the left panel follow Arsenal Extended's scheme, other mods address them:
 *   title k * 40000 + 9980000 + i; value k * 40000 + 9900000 + i * 1000 + v * 4 (picture), +1 (checkbox),
 *   +2 (button); text box of a text texture option at k * 40000 + 9900000 + i * 1000
 *   (k: 0 options, 1 textureoptions; i: option index; v: index in the values listed).
 * A value index of 250 or more does not fit that scheme (Arsenal Extended overwrote the next option's
 * controls); those get IDCs from a separate range.
 * Side "cat" (catalogue window) lives on that window's own display, named in its state.
 * Arguments: 0: side <STRING>
 */
params ["_side"];
private _ars = axr_ars;
private _st = _ars get _side;
private _display = _st getOrDefault ["display", _ars get "display"];
private _group = _st get "group";
private _isLeft = _side == "left";

{ctrlDelete _x} forEach (_st get "ctrls");
private _ctrls = [];
private _blocks = [];
private _cells = [];
private _cfgOf = createHashMap;
_st set ["ctrls", _ctrls];
_st set ["blocks", _blocks];
_st set ["cells", _cells];
_st set ["cfgOf", _cfgOf];
if (_isLeft) then {
    aceax_arsenal_valuesIdc = [];
    aceax_arsenal_idcToConfig = _cfgOf;
};

private _rec = _st get "rec";
if (isNil "_rec") exitWith {[_side] call axr_fnc_uiLayout};

// values listed: present among the allowed classes (see axr_fnc_options)
private _allowed = _st get "allowed";
private _mode = _allowed param [0, 0];
private _present = [];
if (_mode == 1 && {_allowed param [4, true]}) then {
    _present = _rec get "present";
} else {
    if (_mode != 0) then {
        private _list = _allowed param [[3, 2] select (_mode == 2), []];
        private _hiddenKeys = if (_mode == 1) then {keys (_rec get "hidden")} else {[]};
        // the Arsenal holds every class of the model: same result as the index, no scan
        if (_mode == 1 && {count _list >= (_rec getOrDefault ["n", 1e12])} && {(_rec getOrDefault ["u", 0]) == 0}) exitWith {_present = _rec get "present"};
        // no class of the model in this Arsenal: list what the index knows, never a value without a class
        if (count _list + count _hiddenKeys == 0) exitWith {_present = _rec get "present"};
        private _cacheKey = format ["%1|%2|%3", _side, _rec get "key", _st get "stamp"];
        private _known = (_ars get "presentCache") get _cacheKey;
        if (!isNil "_known") exitWith {_present = _known};
        _present = (_rec get "options") apply {[]};
        private _need = _rec getOrDefaultCall ["presentCount", {
            private _n = 0;
            {{if (!isNil "_x") then {_n = _n + 1}} forEach _x} forEach (_rec get "present");
            _n
        }, true];
        private _got = 0;
        {
            private _ids = (_x splitString ",") apply {parseNumber _x};
            {
                private _p = _present select _forEachIndex;
                if (_x >= 0 && {_x >= count _p || {isNil {_p select _x}}}) then {_p set [_x, true]; _got = _got + 1};
            } forEach _ids;
        } forEach _hiddenKeys;
        {
            if (_got >= _need) exitWith {};
            {
                private _p = _present select _forEachIndex;
                if (_x >= 0 && {_x >= count _p || {isNil {_p select _x}}}) then {_p set [_x, true]; _got = _got + 1};
            } forEach (([_rec, _x] call axr_fnc_tupleOf) select 1);
        } forEach _list;
        (_ars get "presentCache") set [_cacheKey, _present];
    };
};
private _options = [_rec, _present] call axr_fnc_options;
_st set ["options", _options];
private _textures = if (_isLeft && {!(_rec get "auto")}) then {[_rec, "textureoptions"] call axr_fnc_modelDef} else {[]};
_st set ["textures", _textures];

// header
private _cfg = configFile >> "XtdGearModels" >> (_rec get "root") >> (_rec get "name");
private _idcGroup = _st get "idcGroup";
(_group controlsGroupCtrl (_idcGroup + 1)) ctrlSetText (_rec getOrDefaultCall ["label", {getText (_cfg >> "label")}, true]);
// second line: the author, as in Arsenal Extended (a detected family has no model entry: the item's author)
(_group controlsGroupCtrl (_idcGroup + 2)) ctrlSetText (if (_rec get "auto") then {
    getText (configFile >> (_rec get "root") >> ((_rec get "members") param [0, ""]) >> "author")
} else {
    getText (_cfg >> "author")
});

// blocks in the order the model asks for (axr_uiOrder[], else bwsk_uiOrder[]), the rest in config order
private _all = [];
{_all pushBack [0, _forEachIndex, _x]} forEach _options;
{_all pushBack [1, _forEachIndex, _x]} forEach _textures;
private _order = getArray (_cfg >> "axr_uiOrder");
if (_order isEqualTo []) then {_order = getArray (_cfg >> "bwsk_uiOrder")};
private _picks = [];
private _names = _all apply {(_x select 2) select 0};
{
    private _i = _names find _x;
    if (_i >= 0 && {!(_i in _picks)}) then {_picks pushBack _i};
} forEach _order;
{if !(_forEachIndex in _picks) then {_picks pushBack _forEachIndex}} forEach _all;

private _faction = if (isNull player) then {""} else {faction player};
private _titleBase = _st get "titleBase";
private _valueBase = _st get "valueBase";
private _overflow = _st get "overflowBase";
private _focusVar = ["ace_arsenal_rightSearchbarFocus", "ace_arsenal_leftSearchbarFocus"] select _isLeft;
// a label wider than the narrowest value (axr_fnc_uiLayout: at least 16.5 grid) is set in a smaller font instead of
// running into the next value
private _font = getText (configFile >> "axr_ui_cellText" >> "font");
if (_font == "") then {_font = getText (configFile >> "RscText" >> "font")};
private _fontSize = 5 * pixelH * pixelGridNoUIScale * 0.25;
private _fitWidth = 15.5 * axr_imageScale * pixelW * pixelGridNoUIScale * 0.25;
if ("cols" in _st) then {_fitWidth = ((_st get "orig") select 2) / (_st get "cols") - 5 * pixelW * pixelGridNoUIScale * 0.25};   // a fixed number in a row
private _autoPicture = _rec get "auto";
{
    (_all select _x) params ["_kind", "_oi", "_option"];
    _option params ["_optionName", "_optionLabel", "", "", "_values", "_center", "", "", "_isText"];
    private _kindName = ["options", "textureoptions"] select _kind;
    private _title = _display ctrlCreate ["axr_ui_title", _titleBase + _kind * 40000 + _oi, _group];
    _title ctrlSetText _optionLabel;
    _title ctrlSetFontHeight (0.9 * _fontSize);
    _ctrls pushBack _title;
    if (_isLeft) then {aceax_arsenal_valuesIdc pushBack (ctrlIDC _title)};
    // a click on the title folds the block (axr_fnc_uiFold): a button of its own on top, the title stays as it is
    private _fold = _display ctrlCreate ["axr_ui_fold", -1, _group];
    _fold setVariable ["axr_fold", [_side, (["o:", "t:"] select _kind) + toLowerANSI _optionName]];
    _fold ctrlSetTooltip localize "STR_axr_fold_tip";
    _fold ctrlAddEventHandler ["ButtonClick", {[_this select 0] call axr_fnc_uiFold}];
    _ctrls pushBack _fold;
    // the header bar's arrow on the right and a line below: a sub-heading that can be folded
    private _arrow = _display ctrlCreate ["axr_ui_barArrow", -1, _group];
    _arrow ctrlSetText "\a3\ui_f\data\gui\rsccommon\rsccombo\arrow_combo_ca.paa";
    _arrow ctrlEnable false;
    private _line = _display ctrlCreate ["axr_ui_line", -1, _group];
    _ctrls append [_arrow, _line];
    // [title, cells, text box, fold button, arrow, line]
    private _block = [_title, [], controlNull, _fold, _arrow, _line];
    _blocks pushBack _block;

    if (_isText) then {
        private _idc = _valueBase + _kind * 40000 + _oi * 1000;
        private _edit = _display ctrlCreate ["axr_ui_edit", _idc, _group];
        _edit setVariable ["axr_focusVar", _focusVar];
        _edit setVariable ["axr_option", _optionName];
        _edit ctrlAddEventHandler ["SetFocus", {missionNamespace setVariable [(_this select 0) getVariable "axr_focusVar", true]}];
        _edit ctrlAddEventHandler ["KillFocus", {missionNamespace setVariable [(_this select 0) getVariable "axr_focusVar", false]}];
        _edit ctrlAddEventHandler ["KeyUp", {
            params ["_ctrl"];
            // only a changed text goes out (public variable + global texture): Shift, arrows and the like send nothing
            private _option = _ctrl getVariable "axr_option";
            if ((ctrlText _ctrl) isEqualTo ([ace_arsenal_center, aceax_arsenal_currentModel, _option] call aceax_gearinfo_fnc_getTextureOption)) exitWith {};
            [ace_arsenal_center, aceax_arsenal_currentModel, _option, ctrlText _ctrl] call aceax_gearinfo_fnc_setTextureOption;
        }];
        _edit setVariable ["aceax_arsenal_config", [_oi, _optionName]];
        // a disabled text box gives no tooltip: an empty button on top says what it needs (fn_uiRefresh shows it)
        private _cover = _display ctrlCreate ["axr_ui_button", _idc + 2, _group];
        _cover ctrlShow false;
        _cover setVariable ["axr_cell", [_side, _kind, _oi, ""]];
        _cover ctrlAddEventHandler ["MouseEnter", {axr_ars set ["hover", _this select 0]; [_this select 0] call axr_fnc_uiHint}];
        _edit setVariable ["axr_cover", _cover];
        _ctrls append [_edit, _cover];
        _block set [2, _edit];
        _cells pushBack [_idc, _kind, _oi, -1, "", controlNull, controlNull, _edit];
        if (_isLeft) then {aceax_arsenal_valuesIdc pushBack _idc};
    } else {
        {
            _x params ["_valueName", "_valueLabel", "_image", "", "_desc", "_factions"];
            // a value with a faction list is hidden for other factions, civilians see everything
            if (_factions isNotEqualTo [] && {!(_faction in ["", "CIV_F"])} && {!(_faction in _factions)}) then {continue};
            private _base = _valueBase + _kind * 40000 + _oi * 1000 + _forEachIndex * 4;
            if (_forEachIndex >= 250) then {
                _base = _overflow;
                _overflow = _overflow + 4;
            };
            if (_image == "" && {_autoPicture}) then {
                _image = getText (configFile >> (_rec get "root") >> ((_rec get "classOf") getOrDefault [_valueName, ""]) >> "picture");
            };
            // no picture, or one that is not there: a plain dark value instead of a see-through one
            if (_image == "" || {(_image select [0, 1]) != "#" && {!fileExists _image} && {!fileExists (_image + ".paa")}}) then {_image = "#(argb,8,8,3)color(0.25,0.25,0.25,1)"};
            // how light the picture is: dark letters on snow and sand, white ones with an outline on the rest
            private _colour = [];
            private _at = (toLowerANSI _image) find "color(";
            if ((_image select [0, 1]) == "#") then {
                if (_at >= 0) then {_colour = ((((_image select [_at + 6]) splitString ")") param [0, ""]) splitString ", ") apply {parseNumber _x}};
            } else {
                _colour = (getTextureInfo _image) param [2, []];
            };
            _colour params [["_red", 0], ["_green", 0], ["_blue", 0], ["_alpha", 1]];
            private _light = _alpha > 0.9 && {0.3 * _red + 0.59 * _green + 0.11 * _blue > 0.45};
            private _tile = _display ctrlCreate ["axr_ui_tile", -1, _group];   // behind see-through pictures
            private _class = "axr_ui_image";
            if (_center > 0 || {_autoPicture}) then {
                // values are 1.6 to 2.1 times as wide as high (axr_fnc_uiLayout); 2:1 pictures and plain colours fill them
                (getTextureInfo _image) params [["_tw", 1], ["_th", 1]];
                private _fills = (_image select [0, 1]) == "#" || {_th > 0 && {_tw / _th >= 1.6} && {_tw / _th <= 2.4}};
                _class = ["axr_ui_imageSquare", "axr_ui_imageFill"] select (_fills && {!_autoPicture});
            };
            private _picture = _display ctrlCreate [_class, _base, _group];
            _picture ctrlSetText _image;
            // below text and button, so that neither letters nor mouse are touched
            private _stripes = _display ctrlCreate ["axr_ui_stripesGroup", -1, _group];
            _stripes ctrlEnable false;
            private _stripePicture = _display ctrlCreate ["axr_ui_stripes", -1, _stripes];
            _stripePicture ctrlSetText "";
            private _text = _display ctrlCreate [["axr_ui_cellText", "axr_ui_cellTextDark"] select _light, -1, _group];
            _text setVariable ["axr_light", _light];
            _text ctrlSetText _valueLabel;
            private _check = _display ctrlCreate ["axr_ui_check", _base + 1, _group];
            private _button = _display ctrlCreate ["axr_ui_button", _base + 2, _group];
            // the button keeps the text (scripts read it there) but draws it invisibly: axr_ui_cellText shows it
            _button ctrlSetText _valueLabel;
            _button ctrlSetTextColor [0, 0, 0, 0];
            _button setVariable ["axr_text", _text];
            _button setVariable ["axr_pic", _picture];
            _button setVariable ["axr_stripes", [_stripes, _stripePicture]];
            _button setVariable ["axr_ctrls", _ctrls];
            // the name; a greyed value adds what blocks it (fn_uiHint)
            private _tip = [_valueLabel, _desc] select (_valueLabel == "");
            _button ctrlSetTooltip _tip;
            _button setVariable ["axr_desc", _tip];
            _button setVariable ["axr_cell", [_side, _kind, _oi, _valueName]];
            _button ctrlAddEventHandler ["MouseEnter", {axr_ars set ["hover", _this select 0]; [_this select 0] call axr_fnc_uiHint}];
            _text ctrlSetFontHeight _fontSize;
            private _width = 0;
            if (_valueLabel != "" && {_font != ""}) then {
                _width = _valueLabel getTextWidth [_font, _fontSize];
                if (_width > _fitWidth) then {
                    private _scale = (_fitWidth / _width) max 0.55;
                    _text ctrlSetFontHeight (_fontSize * _scale);
                    _width = _width * _scale;
                };
            };
            // its width in grid (in-game test)
            _text setVariable ["axr_width", _width / (pixelW * pixelGridNoUIScale * 0.25)];
            _button ctrlAddEventHandler ["ButtonClick", {[_this select 0] call axr_fnc_uiClick}];
            _ctrls append [_tile, _picture, _stripes, _text, _check, _button];
            _cfgOf set [_base, [_oi, _optionName, _forEachIndex, _valueName, _kindName]];
            (_block select 1) pushBack [_picture, _check, _button, _text, _tile];
            _cells pushBack [_base, _kind, _oi, _forEachIndex, _valueName, _check, _button, controlNull];
            if (_isLeft) then {aceax_arsenal_valuesIdc append [_base, _base + 1, _base + 2]};
        } forEach _values;
    };
} forEach _picks;

// BWSK's own layout function (bwsk_gear_patches, fn_uiOrder) leaves the panel alone when it sees this mark
if (_isLeft && {_blocks isNotEqualTo []}) then {
    private _first = _display displayCtrl (_titleBase + ((_all select 0) select 0) * 40000 + ((_all select 0) select 1));
    _first setVariable ["bwsk_patches_ordered", true];
};
[_side] call axr_fnc_uiLayout;
