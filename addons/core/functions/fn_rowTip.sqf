/*
 * axr_fnc_rowTip - tooltip of a row in the container list: name and class as ACE writes them, below it the space the item takes.
 * Arguments: 0: list <CONTROL>  1: row <NUMBER>, -1: every row
 */
params [["_list", controlNull, [controlNull]], ["_row", -1, [0]]];
private _count = (lnbSize _list) select 0;
private _from = [_row, 0] select (_row < 0);
private _to = [_row, _count - 1] select (_row < 0);
for "_i" from _from to _to do {
    private _cls = _list lnbData [_i, 0];
    if (_cls != "") then {
        _list lnbSetTooltip [[_i, 0], format ["%1\n%2\n%3: %4", _list lnbText [_i, 1], _cls, localize "STR_axr_stat_space", [_cls] call axr_fnc_itemMass]];
    };
};
