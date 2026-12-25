/*
 * axr_fnc_uiShow - shows the option panel of one side for a class, or removes it.
 * Rebuilds the controls only when the model or the allowed set changed; otherwise only the states.
 *
 * Arguments:
 *   0: side <STRING> "left" | "right" | "cat" (catalogue window: a pick only changes the marked class)
 *   1: record <HASHMAP> (omit to remove the panel)
 *   2: class <STRING>
 *   3: allowed <ARRAY> see axr_fnc_find; left: [1, configItems, virtualItems, list, full Arsenal <BOOL>]
 *   4: stamp <STRING> changes when the allowed set changed
 */
params ["_side", "_rec", ["_cls", ""], ["_allowed", []], ["_stamp", ""]];
private _st = axr_ars get _side;
if (isNil "_st") exitWith {};
if (isNil "_rec") exitWith {
    if (!isNil {_st get "rec"}) then {
        _st deleteAt "rec";
        [_side] call axr_fnc_uiBuild;
    };
    if (_side == "left") then {
        aceax_arsenal_currentModel = "";
        aceax_arsenal_currentConfig = "";
        aceax_arsenal_currentModelOptions = [];
    };
};
private _old = _st get "rec";
private _rebuild = isNil "_old" || {(_old get "key") isNotEqualTo (_rec get "key")} || {(_st get "stamp") isNotEqualTo _stamp};
([_rec, _cls] call axr_fnc_tupleOf) params ["_values", "_ids"];
_st set ["rec", _rec];
_st set ["cls", _cls];
_st set ["allowed", _allowed];
_st set ["stamp", _stamp];
_st set ["values", _values];
_st set ["ids", _ids];
if (_side == "left") then {
    aceax_arsenal_currentModel = _rec get "name";
    aceax_arsenal_currentConfig = _rec get "root";
    aceax_arsenal_currentModelOptions = +_values;
};
if (_rebuild) then {[_side] call axr_fnc_uiBuild};
[_side] call axr_fnc_uiRefresh;
