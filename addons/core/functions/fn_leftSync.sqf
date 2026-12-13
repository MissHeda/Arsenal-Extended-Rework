/*
 * axr_fnc_leftSync - shows the option panel that belongs to the worn item of the open left tab.
 * Called by the frame handler when tab, worn class or selection changed, and after a click.
 * Arguments: 0: worn class of the open tab <STRING>
 */
params [["_worn", "", [""]]];
private _ars = axr_ars;
private _tab = _ars get ("tab" + str (missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1]));
if (isNil "_tab" || {_worn == ""}) exitWith {["left"] call axr_fnc_uiShow};
_tab params ["_root", "_cur", "_source", "_cfgTab", "", "", "_allowed", "_full"];
private _cls = if (_cur in [0, 1, 2, 9]) then {_worn call ace_arsenal_fnc_baseWeapon} else {_worn};
private _m = [_root, _cls] call axr_fnc_modelOf;
if (isNil "_m") exitWith {["left"] call axr_fnc_uiShow};
private _rec = _m select 0;
private _key = _rec get "key";
["left", _rec, _cls, [1, _cfgTab, _source, _allowed getOrDefault [_key, []], _full], format ["%1|%2", _cur, _ars getOrDefault ["fgen", 0]]] call axr_fnc_uiShow;

if (axr_rememberVariant && {_cls in _source}) then {
    private _last = profileNamespace getVariable ["axr_lastVariant", createHashMap];
    if !(_last isEqualType createHashMap) then {_last = createHashMap};
    _last set [_key, _cls];
    profileNamespace setVariable ["axr_lastVariant", _last];
};
[ace_arsenal_center] call aceax_gearinfo_fnc_applyTextureOptions;
