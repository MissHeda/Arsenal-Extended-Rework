/*
 * axr_fnc_rowTip - what can be changed on an item: "Customize: Colour, Sight" (tooltip of the symbol in its row).
 * Arguments: 0: record <HASHMAP>
 * Return: <STRING>, "" when the model has no options
 */
params ["_rec"];
_rec getOrDefaultCall ["rowTip", {
    private _names = ([_rec, "options"] call axr_fnc_modelDef) apply {_x select 1};
    if (!(_rec get "auto")) then {_names append (([_rec, "textureoptions"] call axr_fnc_modelDef) apply {_x select 1})};
    _names = _names select {_x != ""};
    if ((_rec get "options") isEqualTo []) then {""} else {format [localize "STR_axr_customize", _names joinString ", "]}
}, true]
