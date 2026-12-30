/*
 * axr_veh_fnc_onlyPaint - whether a class is nothing but another paint of a vehicle: the list of paints has it already, a variant of its own would be the
 * same twice. Not when it differs in weapons, parts or values as well.
 * Arguments: 0: class <STRING>  1: class of the vehicle whose paints are listed <STRING>
 * Return: <BOOL>
 */
params ["_class", "_of"];
private _cache = uiNamespace getVariable "axr_veh_onlyPaint";
if (isNil "_cache") then {_cache = createHashMap; uiNamespace setVariable ["axr_veh_onlyPaint", _cache]};
// (call: getOrDefaultCall loses what exitWith returns)
_cache getOrDefaultCall [toLowerANSI (_class + "|" + _of), {call {
    private _a = configFile >> "CfgVehicles" >> _class;
    private _b = configFile >> "CfgVehicles" >> _of;
    private _one = [_class] call axr_veh_fnc_info;
    private _two = [_of] call axr_veh_fnc_info;
    private _paints = _two get "paints";
    if (_paints isEqualTo [] || {["weapons", "values", "parts"] findIf {(_one get _x) isNotEqualTo (_two get _x)} >= 0}
        || {getArray (_a >> "animationList") isNotEqualTo getArray (_b >> "animationList")}) exitWith {false};
    // the paints it can come in are named ...
    private _names = _paints apply {toLowerANSI (_x select 0)};
    private _own = (getArray (_a >> "textureList")) select {_x isEqualType ""};
    if (_own isNotEqualTo [] && {_own findIf {!((toLowerANSI _x) in _names)} < 0}) exitWith {true};
    // ... or its textures are those of a paint
    private _fnc_files = {
        (_this select {_x isEqualType ""}) apply {
            private _file = toLowerANSI _x;
            if ((_file select [0, 1]) == "\") then {_file select [1]} else {_file}
        }
    };
    private _files = (getArray (_a >> "hiddenSelectionsTextures")) call _fnc_files;
    _paints findIf {
        private _paint = (getArray (_b >> "textureSources" >> (_x select 0) >> "textures")) call _fnc_files;
        private _n = (count _paint) min (count _files);
        _n > 0 && {(_paint select [0, _n]) isEqualTo (_files select [0, _n])}
    } >= 0
}}, true]
