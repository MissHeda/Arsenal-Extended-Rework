/*
 * axr_fnc_catState - what an item put on or in changes around the tiles of the catalogue: the free space of the container
 * (words and bar on the right, a thin bar on the tabs of uniform, vest and backpack) and which tabs of the right side ACE offers.
 */
private _cat = axr_cat;
if (count _cat == 0) exitWith {};
private _parent = axr_ars getOrDefault ["display", displayNull];
private _unit = missionNamespace getVariable ["ace_arsenal_center", objNull];
if (isNull _parent || {isNull _unit}) exitWith {};
{
    _x params ["_idc", "_hit", "_icon", "_name"];
    private _tab = _parent displayCtrl _idc;
    private _on = ctrlShown _tab && {ctrlEnabled _tab};
    if (ctrlEnabled _hit isNotEqualTo _on) then {
        _hit ctrlEnable _on;
        {_x ctrlSetTextColor [1, 1, 1, [0.3, 1] select _on]} forEach [_icon, _name];
    };
} forEach (_cat get "navRight");

if (_cat get "cargo") then {
    private _open = (_cat get "panels") select 0;
    {
        _x params ["_idc", "_hit", "_track", "_bar", "_title"];
        private _container = [uniformContainer _unit, vestContainer _unit, backpackContainer _unit] select _forEachIndex;
        private _part = [loadUniform _unit, loadVest _unit, loadBackpack _unit] select _forEachIndex;
        private _max = if (isNull _container) then {0} else {maxLoad _container};
        if (!finite _part) then {_part = 0};
        _part = (_part max 0) min 1;
        private _fnc_text = {((round (10 * _this)) / 10) call {if (_this == round _this) then {str round _this} else {_this toFixed 1}}};
        private _free = format [localize "STR_axr_cat_free", (_max * (1 - _part)) call _fnc_text];
        private _fnc_bar = {
            params ["_all", "_fill"];
            (ctrlPosition _all) params ["_x0", "_y0", "_w", "_h"];
            _fill ctrlSetPosition [_x0, _y0, _w * _part, _h];
            _fill ctrlCommit 0;
        };
        [_track, _bar] call _fnc_bar;
        {_x ctrlShow (_max > 0)} forEach [_track, _bar];
        _hit ctrlSetTooltip ([_title, _title + endl + _free] select (_max > 0));
        if (_idc == _open) then {
            (_cat get "load") params ["_words", "_value", "_all", "_fill"];
            _words ctrlSetText format ["%1 %2 / %3 (%4%5)", localize "STR_axr_load", (_max * _part) call _fnc_text, _max call _fnc_text, round (100 * _part), "%"];
            _value ctrlSetText _free;
            [_all, _fill] call _fnc_bar;
        };
    } forEach (_cat get "navLoad");
};
