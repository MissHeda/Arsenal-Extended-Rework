/*
 * axr_fnc_catState - what an item put on or in changes around the tiles of the catalogue: whether there is a right side to
 * switch to, which containers or weapons are worn, the free space.
 */
private _cat = axr_cat;
if (count _cat == 0 || {(_cat get "side") == "veh"}) exitWith {};
private _unit = missionNamespace getVariable ["ace_arsenal_center", objNull];
if (isNull _unit) exitWith {};
private _isRight = (_cat get "side") == "right";
if (!_isRight) then {
    ((_cat get "switch") select 1) params ["_hit", "_name", "", "_note"];
    private _on = (_cat get "tabsRight") findIf {ctrlShown _x && {ctrlEnabled _x}} >= 0;
    _hit ctrlEnable _on;
    _name ctrlSetTextColor [1, 1, 1, [0.25, 1] select _on];
    _note ctrlSetTextColor [0.75, 0.75, 0.75, [0.25, 1] select _on];
} else {
    {   // ACE shows a tab for the second magazine only where there is one
        _x params ["_idc", "_hit", "_icon", "_name"];
        private _tab = (axr_ars getOrDefault ["display", displayNull]) displayCtrl _idc;
        private _on = ctrlShown _tab && {ctrlEnabled _tab};
        _hit ctrlEnable _on;
        {_x ctrlSetTextColor [1, 1, 1, [0.3, 1] select _on]} forEach [_icon, _name];
    } forEach (_cat get "nav");
};

private _fnc_text = {
    private _n = (round (10 * _this)) / 10;
    if (_n == round _n) then {str round _n} else {_n toFixed 1}
};
private _cargo = _cat get "cargo";
private _open = (_cat get "panels") select 0;
private _items = missionNamespace getVariable ["ace_arsenal_currentItems", []];
{
    _x params ["_idc", "_hit", "_name", "_freeText"];
    private _worn = _items param [(missionNamespace getVariable ["ace_arsenal_idxMap", axr_emptyMap]) getOrDefault [_idc, -1], ""];
    private _on = _worn isEqualType "" && {_worn != ""};
    _hit ctrlEnable (_on && {_idc != _open});
    _name ctrlSetTextColor [1, 1, 1, [0.25, 1] select _on];
    if (_cargo) then {
        private _i = [2010, 2012, 2014] find _idc;
        private _container = [uniformContainer _unit, vestContainer _unit, backpackContainer _unit] select _i;
        private _part = [loadUniform _unit, loadVest _unit, loadBackpack _unit] select _i;
        private _max = if (isNull _container) then {0} else {maxLoad _container};
        if (!finite _part) then {_part = 0};
        _part = (_part max 0) min 1;
        private _free = format [localize "STR_axr_cat_free", (_max * (1 - _part)) call _fnc_text];
        _freeText ctrlSetText ([localize "STR_axr_cat_not_worn", _free] select _on);
        _freeText ctrlSetTextColor [1, 1, 1, [0.25, 0.8] select _on];
        if (_idc == _open) then {
            (_cat get "load") params ["_words", "_value", "_track", "_bar"];
            _words ctrlSetText format ["%1 %2 / %3 (%4%5)", localize "STR_axr_load", (_max * _part) call _fnc_text, _max call _fnc_text, round (100 * _part), "%"];
            _value ctrlSetText _free;
            (ctrlPosition _track) params ["_x0", "_y0", "_w", "_h"];
            _bar ctrlSetPosition [_x0, _y0, _w * _part, _h];
            _bar ctrlCommit 0;
        };
    };
} forEach (_cat get "owner");
