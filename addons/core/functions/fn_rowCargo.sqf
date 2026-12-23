/*
 * axr_fnc_rowCargo - the symbol for "has options" in the list of a uniform, vest or backpack (list 15). Its rows have a
 * free picture on the right, so the engine draws it there; the row's tooltip names the options.
 */
private _right = axr_ars get "right";
if ((_right get "mode") != "cargo") exitWith {};
private _list = _right get "list15";
for "_i" from 0 to ((lnbSize _list) select 0) - 1 do {
    private _cls = _list lnbData [_i, 0];
    private _tip = [true, "CfgWeapons", _cls] call axr_fnc_rowSymbol;
    private _picture = ["\axr_core\ui\adjustRow_ca.paa", ""] select (_tip == "");
    if (_tip == "" && {(_list lnbPictureRight [_i, 0]) == ""}) then {continue};
    _list lnbSetPictureRight [[_i, 0], _picture];
    _list lnbSetTooltip [[_i, 0], (format ["%1\n%2", _list lnbText [_i, 1], _cls]) + (["\n" + _tip, ""] select (_tip == ""))];
};
