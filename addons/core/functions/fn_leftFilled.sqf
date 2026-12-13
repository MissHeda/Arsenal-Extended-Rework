/*
 * ace_arsenal_leftPanelFilled (ACE raises it after creating the rows, before sorting and selecting).
 * - ACE replaced its item list (ace_arsenal_fnc_refresh with new box content): collapse again, fill again.
 * - The row of the worn item's model must show the worn class (loadout loaded, import, ...).
 * - 3DEN: restore the texture options of the edited entity (Arsenal Extended does this here as well).
 * Arguments: 0: Arsenal display <DISPLAY>
 */
params [["_display", displayNull, [displayNull]]];
if (!axr_active) exitWith {};
private _ars = axr_ars;
if (isNil {_ars get "display"}) exitWith {};

if (is3DEN && {!isNil "aceax_arsenal_textureOptions"} && {aceax_arsenal_textureOptions isNotEqualTo ""}) then {
    [ace_arsenal_center, aceax_arsenal_textureOptions, false] call aceax_gearinfo_fnc_setTextureOptions;
    aceax_arsenal_textureOptions = "";
};
if (!axr_enableArsenal || {isNil {_ars get "filtered"}} || {_ars get "loadouts"}) exitWith {};

if !(ace_arsenal_virtualItems isEqualRef (_ars get "filtered")) exitWith {
    if (_ars getOrDefault ["refilling", false]) exitWith {};
    _ars set ["refilling", true];
    [false] call axr_fnc_filterVirtual;
    [_display, _display displayCtrl ace_arsenal_currentLeftPanel] call ace_arsenal_fnc_fillLeftPanel;
    _ars set ["refilling", false];
};

private _tab = _ars get ("tab" + str ace_arsenal_currentLeftPanel);
if (!isNil "_tab") then {
    _tab params ["_root", "_cur", "_source", "", "_collapsed", "_rep"];
    private _worn = ace_arsenal_currentItems param [_cur, ""];
    if (_worn isEqualType "" && {_worn != ""}) then {
        if (_cur in [0, 1, 2, 9]) then {_worn = _worn call ace_arsenal_fnc_baseWeapon};
        private _m = [_root, _worn] call axr_fnc_modelOf;
        if (!isNil "_m") then {
            private _key = (_m select 0) get "key";
            private _shown = _rep getOrDefault [_key, ""];
            if (_shown != "" && {_shown != _worn} && {_worn in _source}) then {
                private _list = _display displayCtrl 13;
                for "_i" from 0 to (lbSize _list) - 1 do {
                    if ((_list lbData _i) == _shown) exitWith {
                        private _cfg = configFile >> _root >> _worn;
                        private _name = getText (_cfg >> "displayName");
                        _list lbSetData [_i, _worn];
                        _list lbSetText [_i, _name];
                        _list lbSetTooltip [_i, format ["%1\n%2", _name, _worn]];
                        _list lbSetPicture [_i, getText (_cfg >> "picture")];
                    };
                };
                _collapsed deleteAt _shown;
                _collapsed set [_worn, nil];
                _rep set [_key, _worn];
            };
        };
    };
};
_ars set ["decorate", true];
(_ars get "left") set ["sig", ""];
