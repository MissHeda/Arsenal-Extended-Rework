/*
 * axr_fnc_rowCargo - the symbol for "has options" in the list of a uniform, vest or backpack (list 15). Its rows have a
 * free picture on the right, so the engine draws it there; the row's tooltip names the options. Only rows with a second
 * variant in this Arsenal: the others open no panel (axr_fnc_rightSync).
 */
private _right = axr_ars get "right";
if ((_right get "mode") != "cargo") exitWith {};
private _list = _right get "list15";
private _allowed = _right getOrDefault ["attAllowed", createHashMap];
for "_i" from 0 to ((lnbSize _list) select 0) - 1 do {
    private _cls = _list lnbData [_i, 0];
    if (_cls == "") then {continue};
    private _m = ["CfgWeapons", _cls, false] call axr_fnc_modelOf;
    private _tip = "";
    if (axr_rowIcon && {!isNil "_m"} && {count ((_allowed getOrDefault [(_m select 0) get "key", [0, []]]) select 1) > 1}) then {
        _tip = [_m select 0] call axr_fnc_rowTip;
    };
    private _picture = ["\axr_core\ui\adjust_ca.paa", ""] select (_tip == "");
    if ((_list lnbPictureRight [_i, 0]) isEqualTo _picture) then {continue};
    _list lnbSetPictureRight [[_i, 0], _picture];
    _list lnbSetTooltip [[_i, 0], (format ["%1\n%2", _list lnbText [_i, 1], _cls]) + (["\n" + _tip, ""] select (_tip == ""))];
};
