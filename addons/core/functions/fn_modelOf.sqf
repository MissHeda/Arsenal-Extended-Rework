/*
 * axr_fnc_modelOf - the model record a class is grouped under, or nil.
 * Explicit XtdGear data first, then a group of the whitelist "always group", then (setting) an auto-detected family. Classes that match the
 * "never group" blacklist have no model.
 * A class no Arsenal lists (scope below 2, not a hidden option) is not in the index but can still be worn:
 * its model is read from the config then, as Arsenal Extended does (skipped with deep = false).
 * Arguments: 0: root <STRING> "CfgWeapons" / "CfgVehicles" / "CfgGlasses"   1: class <STRING>
 *            2: deep <BOOL> (default true)
 * Return: [record <HASHMAP>, order <NUMBER>] or nil
 */
params [["_root", "", [""]], ["_cls", "", [""]], ["_deep", true, [true]]];
if (_cls == "") exitWith {nil};
if (axr_indexLazy) then {call axr_fnc_indexNeed};
private _lc = toLowerANSI _cls;
if (axr_groupRx != "" && {_lc regexMatch axr_groupRx}) exitWith {nil};
private _seq = (axr_classSeq getOrDefault [_root, axr_emptyMap]) get _lc;
if (!isNil "_seq") exitWith {[axr_seqRec select _seq, _seq]};
private _auto = axr_autoActive get (_root + "/" + _lc);
if (!isNil "_auto") exitWith {_auto};
if (!_deep) exitWith {nil};
private _class = configFile >> _root >> _cls;
if (!isClass _class || {getNumber (_class >> "axr_noGroup") == 1}) exitWith {nil};
private _model = getText (configFile >> "XtdGearInfos" >> _root >> _cls >> "model");
if (_model == "") then {_model = getText (_class >> "XtdGearInfo" >> "model")};
if (_model == "") exitWith {nil};
private _rec = axr_models get (_root + "/" + toLowerANSI _model);
if (isNil "_rec") exitWith {nil};
[_rec, 1e9]
