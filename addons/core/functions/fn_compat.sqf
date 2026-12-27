/*
 * axr_fnc_compat - every public name of "ACE3 Arsenal Extended" 0.10.0 (docs/compat.md), defined at preInit.
 * Functions other mods call keep their arguments and return values; the lookups go through the index.
 * Texture option code is Arsenal Extended's (MIT, Julien Etelain; see docs/LICENSE-MIT-ACEX.txt) with one
 * fix: applyTextureOptionOnItemArray tested an undefined variable and never applied anything.
 */
aceax_main = true;
aceax_gearinfo = true;
aceax_arsenal = true;
aceax_ingame = true;
aceax_gearinfo_variationCache = createHashMap;
aceax_gearinfo_weakMatchesCache = createHashMap;
aceax_arsenal_meta = axr_meta;
aceax_arsenal_currentModel = "";
aceax_arsenal_currentConfig = "";
aceax_arsenal_currentModelOptions = [];
aceax_arsenal_valuesIdc = [];
aceax_arsenal_idcToConfig = createHashMap;
aceax_arsenal_adjustedHeight = 0;
if (is3DEN) then {
    aceax_arsenal_textureOptions = "";
    aceax_arsenal_edenEntity = objNull;
};
// layout of gear in a unit loadout: [root, index, sub index]
aceax_ingame_layout = [
    ["CfgWeapons", 0, 0], ["CfgWeapons", 1, 0], ["CfgWeapons", 2, 0], ["CfgWeapons", 3, 0], ["CfgWeapons", 4, 0],
    ["CfgVehicles", 5, 0], ["CfgWeapons", 6, -1], ["CfgGlasses", 7, -1], ["CfgWeapons", 8, 0], ["CfgWeapons", 9, 5]
];

// record of a model by name; a model without any indexed class gets a record that is not kept
axr_fnc_recordByName = {
    params ["_root", "_model"];
    if (axr_indexLazy) then {call axr_fnc_indexNeed};
    private _rec = axr_models get (_root + "/" + toLowerANSI _model);
    if (!isNil "_rec") exitWith {_rec};
    private _cfg = configFile >> "XtdGearModels" >> _root >> _model;
    private _options = (getArray (_cfg >> "options")) select {_x isEqualType ""};
    private _strings = _options apply {(getArray (_cfg >> _x >> "values")) select {_x isEqualType ""}};
    private _intern = _strings apply {
        private _map = createHashMap;
        {_map set [_x, _forEachIndex, true]} forEach _x;
        _map
    };
    createHashMapFromArray [
        ["key", _root + "/" + toLowerANSI _model], ["root", _root], ["name", [_model, configName _cfg] select (isClass _cfg)],
        ["auto", false], ["options", _options], ["intern", _intern], ["strings", _strings],
        ["byTuple", createHashMap], ["hidden", createHashMap], ["first", _options apply {[]}], ["present", _options apply {[]}]
    ]
};

// ------------------------------------------------------------------------------------------- gearinfo
aceax_gearinfo_fnc_getConfigModel = {
    params [["_classRoot", "", [""]], ["_config", "", [""]]];
    // a dedicated server asks here for every loadout it saves: reading the config is enough, no index for it
    private _m = if (axr_indexLazy) then {nil} else {[_classRoot, _config] call axr_fnc_modelOf};
    if (!isNil "_m" && {!((_m select 0) get "auto")}) exitWith {(_m select 0) get "name"};
    private _model = configFile >> "XtdGearInfos" >> _classRoot >> _config >> "model";
    if (isText _model) exitWith {getText _model};
    getText (configFile >> _classRoot >> _config >> "XtdGearInfo" >> "model")
};
aceax_gearinfo_fnc_getConfigOptions = {
    params ["_classRoot", "_config", ["_model", ""], ["_optionsNames", []]];
    private _gearinfo = configFile >> "XtdGearInfos" >> _classRoot >> _config;
    if (!isClass _gearinfo) then {_gearinfo = configFile >> _classRoot >> _config >> "XtdGearInfo"};
    if (_model == "") then {_model = getText (_gearinfo >> "model")};
    if (count _optionsNames == 0) then {
        _optionsNames = getArray (configFile >> "XtdGearModels" >> _classRoot >> _model >> "options");
    };
    _optionsNames apply {getText (_gearinfo >> _x)}
};
aceax_gearinfo_fnc_getModelOptions = {
    params ["_classRoot", "_model", ["_modelDefinition", configNull], ["_kind", "options"], ["_allowedItems", [], [[]]]];
    private _rec = [_classRoot, _model] call axr_fnc_recordByName;
    private _def = [_rec, _kind] call axr_fnc_modelDef;
    // a copy: callers of the original got fresh arrays and may change them
    if (count _allowedItems == 0 || {_kind != "options"}) exitWith {+_def};
    private _names = _rec get "options";
    private _values = _allowedItems apply {[_classRoot, _x, _model, _names] call aceax_gearinfo_fnc_getConfigOptions};
    private _result = [];
    {
        if ((_x select 3) > 0) then {
            _result pushBack _x;
        } else {
            private _i = _forEachIndex;
            private _has = createHashMap;
            {_has set [_x param [_i, ""], true]} forEach _values;
            private _seen = createHashMap;
            private _kept = (_x select 4) select {(_x select 0) in _has && {!(_seen set [_x select 0, true])}};
            _result pushBack ((_x select [0, 4]) + [_kept] + (_x select [5, 4]));
        };
    } forEach _def;
    _result
};
aceax_gearinfo_fnc_findConfigName = {
    params ["_classRoot", "_model", "_options"];
    private _rec = [_classRoot, _model] call axr_fnc_recordByName;
    private _intern = _rec get "intern";
    private _ids = [];
    {_ids pushBack ((_intern param [_forEachIndex, axr_emptyMap]) getOrDefault [_x, -1])} forEach _options;
    private _key = _ids joinString ",";
    private _hit = (_rec get "hidden") getOrDefault [_key, ""];
    if (_hit == "") then {_hit = (_rec get "byTuple") getOrDefault [_key, ""]};
    _hit
};
aceax_gearinfo_fnc_findConfig = {
    params ["_classRoot"];
    private _name = _this call aceax_gearinfo_fnc_findConfigName;
    if (_name == "") then {configNull} else {configFile >> _classRoot >> _name}
};
aceax_gearinfo_fnc_findConfigByValue = {
    params ["_classRoot", "_model", "_optionIndex", "_valueName"];
    private _rec = [_classRoot, _model] call axr_fnc_recordByName;
    private _first = (_rec get "first") param [_optionIndex, []];
    private _found = "";
    {
        if (_x == _valueName) then {
            private _class = _first param [_forEachIndex, ""];
            if (_class != "") then {_found = _class};
        };
        if (_found != "") exitWith {};
    } forEach ((_rec get "strings") param [_optionIndex, []]);
    if (_found == "") then {configNull} else {configFile >> _classRoot >> _found}
};
aceax_gearinfo_fnc_getModelConfigs = {
    params ["_classRoot", "_model"];
    private _rec = [_classRoot, _model] call axr_fnc_recordByName;
    private _strings = _rec get "strings";
    private _result = [];
    {
        private _values = [];
        {_values pushBack ((_strings select _forEachIndex) select (parseNumber _x))} forEach (_x splitString ",");
        _result pushBack [configFile >> _classRoot >> _y, _values];
    } forEach (_rec get "byTuple");
    _result
};
aceax_gearinfo_fnc_getVariations = {
    params ["_classRoot", "_model"];
    private _cacheKey = [_classRoot, toLowerANSI _model];
    private _cached = aceax_gearinfo_variationCache get _cacheKey;
    if (!isNil "_cached") exitWith {_cached};
    private _variations = createHashMap;
    {_variations set [_x select 1, _x select 0]} forEach ([_classRoot, _model] call aceax_gearinfo_fnc_getModelConfigs);
    aceax_gearinfo_variationCache set [_cacheKey, _variations];
    _variations
};
aceax_gearinfo_fnc_isValidCfgWeapon = {_this call axr_fnc_validWeapon};
aceax_gearinfo_fnc_filterConfigEntries = {
    params ["_classRoot", "_entries"];
    if (_classRoot == "CfgWeapons") exitWith {_entries select {[_x] call axr_fnc_validWeapon}};
    _entries
};
aceax_gearinfo_fnc_diag_detectErrors = {count ([] call axr_fnc_validate)};
aceax_gearinfo_fnc_diag_fullReportExport = {
    params [["_pattern", "", [""]]];
    private _result = [];
    {
        private _classRoot = _x;
        {
            private _name = configName _x;
            if ((toLowerANSI _pattern) in (toLowerANSI _name)) then {
                _result pushBack ([_classRoot, _name, configName (inheritsFrom _x), getText (_x >> "displayName"), isText (_x >> "XtdGearInfo" >> "model")] joinString ";");
            };
        } forEach ([_classRoot, "getNumber (_x >> 'scope') == 2 && {!isNumber (_x >> 'scopeArsenal') || {getNumber (_x >> 'scopeArsenal') == 2}}" configClasses (configFile >> _classRoot)] call aceax_gearinfo_fnc_filterConfigEntries);
    } forEach ["CfgWeapons", "CfgGlasses"];
    copyToClipboard (_result joinString endl);
};

// texture options ---------------------------------------------------------------------------------
// [root, object the texture goes on, class] of the two items that can carry texture options
axr_fnc_textureSlots = {
    params ["_unit"];
    [["CfgWeapons", _unit, uniform _unit], ["CfgVehicles", unitBackpack _unit, backpack _unit]]
};
aceax_gearinfo_fnc_getTextureOption = {
    params ["_unit", "_model", "_textureOption"];
    _unit getVariable [_model + "_" + _textureOption, ""]
};
aceax_gearinfo_fnc_setTextureOption = {
    params ["_unit", "_model", "_textureOption", "_value"];
    _unit setVariable [_model + "_" + _textureOption, _value, true];
    [_unit, _model, _textureOption, _value] call aceax_gearinfo_fnc_applyTextureOption;
    ["axr_textureOptionChanged", [_unit, _model, _textureOption, _value]] call CBA_fnc_localEvent;
};
aceax_gearinfo_fnc_getTextureOptions = {
    params ["_unit", ["_useInsignia", true]];
    private _unitTextureOptions = [];
    {
        _x params ["_classRoot", "", "_config"];
        if (_config != "") then {
            private _model = [_classRoot, _config] call aceax_gearinfo_fnc_getConfigModel;
            if (_model != "") then {
                {
                    _unitTextureOptions pushBack [_model + "_" + _x, [_unit, _model, _x] call aceax_gearinfo_fnc_getTextureOption];
                } forEach (getArray (configFile >> "XtdGearModels" >> _classRoot >> _model >> "textureoptions"));
            };
        };
    } forEach ([_unit] call axr_fnc_textureSlots);
    if (_useInsignia) then {
        _unitTextureOptions pushBack ["BIS_UnitInsignia", [_unit] call BIS_fnc_getUnitInsignia];
    };
    _unitTextureOptions
};
aceax_gearinfo_fnc_setTextureOptions = {
    params ["_unit", "_unitTextureOptions", ["_useInsignia", true]];
    if (_unitTextureOptions isEqualType "") then {
        _unitTextureOptions = if (_unitTextureOptions == "") then {[]} else {parseSimpleArray _unitTextureOptions};
    };
    if !(_unitTextureOptions isEqualType []) exitWith {};
    private _map = createHashMapFromArray (_unitTextureOptions select {_x isEqualType [] && {count _x == 2} && {(_x select 0) isEqualType ""}});
    if (_useInsignia) then {
        private _insignia = _map getOrDefault ["BIS_UnitInsignia", ""];
        [_unit, ""] call BIS_fnc_setUnitInsignia;   // invalidate the cache
        if (_insignia isEqualType "" && {_insignia != ""}) then {[_unit, _insignia] call BIS_fnc_setUnitInsignia};
    };
    {
        _x params ["_classRoot", "_target", "_config"];
        if (_config != "") then {
            private _model = [_classRoot, _config] call aceax_gearinfo_fnc_getConfigModel;
            if (_model != "") then {
                {
                    private _value = _map getOrDefault [_model + "_" + _x, ""];
                    if !(_value isEqualType "") then {_value = str _value};
                    _unit setVariable [_model + "_" + _x, _value, true];
                    [_unit, _classRoot, _target, _config, _model, _x, _value] call aceax_gearinfo_fnc_applyTextureOptionOnItem;
                } forEach (getArray (configFile >> "XtdGearModels" >> _classRoot >> _model >> "textureoptions"));
            };
        };
    } forEach ([_unit] call axr_fnc_textureSlots);
};
aceax_gearinfo_fnc_applyTextureOption = {
    params ["_unit", "_model", "_textureOption", "_value"];
    {
        _x params ["_classRoot", "_target", "_config"];
        [_unit, _classRoot, _target, _config, _model, _textureOption, _value] call aceax_gearinfo_fnc_applyTextureOptionOnItem;
    } forEach ([_unit] call axr_fnc_textureSlots);
};
aceax_gearinfo_fnc_applyTextureOptions = {
    params [["_unit", objNull, [objNull]]];
    if (isNull _unit) exitWith {};
    {
        _x params ["_classRoot", "_target", "_config"];
        if (_config != "") then {
            private _model = [_classRoot, _config] call aceax_gearinfo_fnc_getConfigModel;
            if (_model != "") then {
                {
                    [_unit, _classRoot, _target, _config, _model, _x, [_unit, _model, _x] call aceax_gearinfo_fnc_getTextureOption] call aceax_gearinfo_fnc_applyTextureOptionOnItem;
                } forEach (getArray (configFile >> "XtdGearModels" >> _classRoot >> _model >> "textureoptions"));
            };
        };
    } forEach ([_unit] call axr_fnc_textureSlots);
};
// class that carries the hidden selections of an item: the uniform's CfgVehicles class, or the item itself
axr_fnc_textureClass = {
    params ["_classRoot", "_config"];
    if (_classRoot == "CfgWeapons") then {
        configFile >> "CfgVehicles" >> getText (configFile >> _classRoot >> _config >> "ItemInfo" >> "uniformClass")
    } else {
        configFile >> _classRoot >> _config
    }
};
aceax_gearinfo_fnc_applyTextureOptionOnItem = {
    params ["_unit", "_classRoot", "_target", "_config", "_targetModel", "_textureOption", "_value"];
    if (_config == "" || {isNull _target}) exitWith {};
    private _model = [_classRoot, _config] call aceax_gearinfo_fnc_getConfigModel;
    if (_model != _targetModel) exitWith {};
    private _definition = configFile >> "XtdGearModels" >> _classRoot >> _model >> _textureOption;
    if (isArray (_definition >> "hiddenselections")) exitWith {
        [_classRoot, _target, _config, _value, _definition] call aceax_gearinfo_fnc_applyTextureOptionOnItemArray;
    };
    private _class = [_classRoot, _config] call axr_fnc_textureClass;
    private _selection = _definition >> "hiddenselection";
    private _index = -1;
    if (isNumber _selection) then {_index = getNumber _selection};
    if (isText _selection) then {_index = (getArray (_class >> "hiddenSelections")) find (getText _selection)};
    if (_index < 0) exitWith {};
    if (isText (_definition >> "texttexture")) exitWith {
        _target setObjectTextureGlobal [_index, format [getText (_definition >> "texttexture"), _value]];
        if (isText (_definition >> "textmaterial")) then {
            _target setObjectMaterialGlobal [_index, getText (_definition >> "textmaterial")];
        };
    };
    if (_value == "") exitWith {};
    private _texture = getText (_definition >> _value >> "texture");
    private _material = getText (_definition >> _value >> "material");
    if (_texture == "!DEFAULT!") then {
        private _textures = getArray (_class >> "hiddenSelectionsTextures");
        private _materials = getArray (_class >> "hiddenSelectionsMaterials");
        _texture = _textures param [_index, ""];
        if (count _materials > _index) then {_material = _materials select _index};
    };
    if (_material != "") then {_target setObjectMaterialGlobal [_index, _material]};
    _target setObjectTextureGlobal [_index, _texture];
};
aceax_gearinfo_fnc_applyTextureOptionOnItemArray = {
    params ["_classRoot", "_target", "_config", "_value", "_definition"];
    if (_value == "" || {isNull _target}) exitWith {};
    private _class = [_classRoot, _config] call axr_fnc_textureClass;
    private _classSelections = getArray (_class >> "hiddenSelections");
    private _selections = getArray (_definition >> "hiddenselections");
    private _indexes = _selections apply {_classSelections find _x};
    if (-1 in _indexes) exitWith {
        [1, format ["texture option: hidden selections %1 not all found in %2 (%3)", _selections, _classSelections, _config]] call axr_fnc_log;
    };
    private _textures = getArray (_definition >> _value >> "textures");
    private _materials = _textures apply {""};
    if (isArray (_definition >> _value >> "materials")) then {_materials = getArray (_definition >> _value >> "materials")};
    if (count _textures != count _indexes) exitWith {
        [1, format ["texture option: %1 textures for %2 hidden selections (%3, value %4)", count _textures, count _indexes, _config, _value]] call axr_fnc_log;
    };
    if (count _materials != count _indexes) exitWith {
        [1, format ["texture option: %1 materials for %2 hidden selections (%3, value %4)", count _materials, count _indexes, _config, _value]] call axr_fnc_log;
    };
    private _classTextures = getArray (_class >> "hiddenSelectionsTextures");
    private _classMaterials = getArray (_class >> "hiddenSelectionsMaterials");
    {
        private _material = _materials select _forEachIndex;
        private _texture = _textures select _forEachIndex;
        if (_texture == "!DEFAULT!") then {
            _texture = _classTextures param [_x, ""];
            if (count _classMaterials > _x) then {_material = _classMaterials select _x};
        };
        if (_material != "") then {_target setObjectMaterialGlobal [_x, _material]};
        _target setObjectTextureGlobal [_x, _texture];
    } forEach _indexes;
};
aceax_gearinfo_fnc_getUnitLoadout = {
    params ["_unit", ["_useInsignia", true]];
    private _data = getUnitLoadout _unit;
    _data pushBack ([_unit, _useInsignia] call aceax_gearinfo_fnc_getTextureOptions);
    _data
};
aceax_gearinfo_fnc_setUnitLoadout = {
    params ["_unit", "_data", ["_useInsignia", true]];
    if (count _data == 10) exitWith {_unit setUnitLoadout _data};
    if (count _data == 11) then {
        _unit setUnitLoadout (_data select [0, 10]);
        [_unit, _data select 10, _useInsignia] call aceax_gearinfo_fnc_setTextureOptions;
    };
};

// --------------------------------------------------------------------------------------------- arsenal
aceax_arsenal_fnc_leftPanelConfig = {
    private _i = axr_meta findIf {(_x select 0) == (missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1])};
    if (_i != -1) then {axr_meta select _i} else {[-1, -1, -1, -1, "", "Unknown"]}
};
aceax_arsenal_fnc_refreshCheckboxes = {if (!isNil {axr_ars get "left"}) then {["left"] call axr_fnc_uiRefresh}};
aceax_arsenal_fnc_generateOptionsUI = {if (!isNil {axr_ars get "left"}) then {["left"] call axr_fnc_uiBuild}};
aceax_arsenal_fnc_toggleUI = {
    params [["_show", true, [true]]];
    private _left = axr_ars get "left";
    if (isNil "_left") exitWith {};
    // shown through the layout (it keeps folded values hidden, a plain ctrlShow on the group would not)
    if (_show) then {["left"] call axr_fnc_uiLayout} else {(_left get "group") ctrlShow false};
};
aceax_arsenal_fnc_onValueButton = {
    params ["", "_control"];
    [_control] call axr_fnc_uiClick;
};
aceax_arsenal_fnc_changeCurrentConfig = {
    params ["_display", "_data"];
    _data params ["_optionIndex", "", "", "_valueName", ["_type", "options"]];
    if (_type == "") then {_type = "options"};
    private _left = axr_ars get "left";
    if (isNil "_left") exitWith {};
    {
        if ((_y select 0) == _optionIndex && {(_y select 3) isEqualTo _valueName} && {(_y select 4) == _type}) exitWith {
            [_display displayCtrl (_x + 2)] call axr_fnc_uiClick;
        };
    } forEach (_left get "cfgOf");
};
aceax_arsenal_fnc_onTextChange = {
    params ["_control"];
    (_control getVariable ["aceax_arsenal_config", []]) params ["", ["_optionName", ""]];
    [ace_arsenal_center, aceax_arsenal_currentModel, _optionName, ctrlText _control] call aceax_gearinfo_fnc_setTextureOption;
};
aceax_arsenal_fnc_onSelChangedLeft = {
    _this call ace_arsenal_fnc_onSelChangedLeft;
    private _left = axr_ars get "left";
    if (!isNil "_left") then {_left set ["sig", ""]};
};
aceax_arsenal_fnc_sortPanel = {
    _this call ace_arsenal_fnc_sortPanel;
    if (!isNil "axr_ars") then {axr_ars set ["decorate", true]};
};
aceax_arsenal_fnc_onLeftPanelFilled = {_this call axr_fnc_leftFilled};
aceax_arsenal_fnc_filterVirtualItems = {[false] call axr_fnc_filterVirtual};
aceax_arsenal_fnc_onArsenalClose = {_this call ace_arsenal_fnc_onArsenalClose};

// ---------------------------------------------------------------------------------------------- ingame
aceax_ingame_fnc_aceSelfActions = {_this call axr_fnc_ingameActions};
aceax_ingame_fnc_generateActions = {_this call axr_fnc_ingameChildren};
aceax_ingame_fnc_changeGear = {_this call axr_fnc_ingameChange};
