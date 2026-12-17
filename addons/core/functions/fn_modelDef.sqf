/*
 * axr_fnc_modelDef - the options of a model with their values, read once and cached in the record.
 * Same shape as aceax_gearinfo_fnc_getModelOptions returns (third parties read it):
 *   option: [name, label, icon, changeingame, values, centerImage, alwaysSelectable, requires, isTextTexture]
 *   value:  [name, label, image, icon, description, faction, actionLabel, changeingame, itemingame, changedelay]
 * Option and value keys fall back to XtdGearModels >> Conventional >> <option>, as in Arsenal Extended.
 * Arguments: 0: record <HASHMAP>  1: "options" or "textureoptions" <STRING>
 * Return: <ARRAY>
 */
params ["_rec", ["_kind", "options", [""]]];
private _cacheKey = "def:" + toLowerANSI _kind;
private _cached = _rec get _cacheKey;
if (!isNil "_cached") exitWith {_cached};

private _cfg = configFile >> "XtdGearModels" >> (_rec get "root") >> (_rec get "name");
private _conventional = configFile >> "XtdGearModels" >> "Conventional";
private _fnc_text = {
    params ["_a", "_b", "_name", "_default"];
    if (isText (_a >> _name)) exitWith {getText (_a >> _name)};
    if (isText (_b >> _name)) exitWith {getText (_b >> _name)};
    _default
};
private _fnc_number = {
    params ["_a", "_b", "_name", "_default"];
    if (isNumber (_a >> _name)) exitWith {getNumber (_a >> _name)};
    if (isNumber (_b >> _name)) exitWith {getNumber (_b >> _name)};
    _default
};
private _isTexture = (toLowerANSI _kind) == "textureoptions";
private _optionNames = (getArray (_cfg >> "options")) select {_x isEqualType ""};
private _names = if (_isTexture) then {(getArray (_cfg >> "textureoptions")) select {_x isEqualType ""}} else {_optionNames};
private _options = [];
{
    private _name = _x;
    private _def1 = _cfg >> _name;
    private _def2 = _conventional >> _name;
    private _label = [_def1, _def2, "label", _name] call _fnc_text;
    private _icon = [_def1, _def2, "icon", ""] call _fnc_text;
    private _inGame = [_def1, _def2, "changeingame", 0] call _fnc_number;
    private _delay = [_def1, _def2, "changedelay", 2] call _fnc_number;
    private _always = ([_def1, _def2, "alwaysSelectable", 0] call _fnc_number) == 1;
    private _requires = [];
    {
        if (_x isEqualType [] && {count _x >= 2} && {(_x select 0) isEqualType ""} && {(_x select 1) isEqualType ""}) then {
            _requires pushBack [_optionNames find (_x select 0), _x select 1];
        };
    } forEach (getArray (_def1 >> "requires"));
    private _isText = _isTexture && {isText (_def1 >> "texttexture")};
    private _values = [];
    if (!_isText) then {
        {
            if !(_x isEqualType "") then {continue};
            private _v1 = _def1 >> _x;
            private _v2 = _def2 >> _x;
            private _valueLabel = [_v1, _v2, "label", _x] call _fnc_text;
            private _faction = if (isArray (_v1 >> "faction")) then {getArray (_v1 >> "faction")} else {getArray (_v2 >> "faction")};
            private _description = [_v1, _v2, "description", ""] call _fnc_text;
            // picture-only value (label = ""): the in-game menu has no picture, so name it by its description
            // (Arsenal Extended shows the option label alone, the same text for every value)
            private _actionText = _valueLabel;
            if (_actionText == "") then {_actionText = _description};
            if (_actionText == "") then {_actionText = _x};
            _values pushBack [
                _x, _valueLabel,
                [_v1, _v2, "image", ""] call _fnc_text,
                [_v1, _v2, "icon", ""] call _fnc_text,
                _description,
                _faction,
                [_v1, _v2, "actionLabel", format ["%1 %2", _label, _actionText]] call _fnc_text,
                [_v1, _v2, "changeingame", _inGame] call _fnc_number,
                [_v1, _v2, "itemingame", ""] call _fnc_text,
                [_v1, _v2, "changedelay", _delay] call _fnc_number
            ];
        } forEach (getArray (_def1 >> "values"));
    };
    _options pushBack [_name, _label, _icon, _inGame, _values, getNumber (_def1 >> "centerImage"), _always, _requires, _isText];
} forEach _names;
_rec set [_cacheKey, _options];
_options
