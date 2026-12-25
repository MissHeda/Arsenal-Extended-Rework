/*
 * axr_fnc_catGrey - which entries of the contents no longer fit, or fit again, after axr_fnc_catTake changed the free space.
 * ACE has greyed its rows already, this carries it over. Called by axr_fnc_catTick, so once per frame at most.
 * Return: whether an entry changed <BOOL>
 */
private _ars = axr_ars;
private _data = _ars get "catDataright";
if (isNil "_data" || {!("grey" in _data)}) exitWith {false};
_data deleteAt "grey";
private _display = _ars getOrDefault ["display", displayNull];
if (isNull _display) exitWith {false};
private _list = _display displayCtrl 15;
private _state = createHashMap;
for "_i" from 0 to ((lnbSize _list) select 0) - 1 do {
    _state set [_list lnbData [_i, 0], ((_list lnbColor [_i, 1]) param [3, 1]) < 0.5];
};
private _changed = false;
{
    private _grey = _state getOrDefault [_x select 0, _x select 8];
    if (_grey isNotEqualTo (_x select 8)) then {
        _x set [8, _grey];
        _changed = true;
    };
} forEach (_data get "entries");
_changed
