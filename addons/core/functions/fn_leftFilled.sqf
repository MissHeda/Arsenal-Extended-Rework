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
    // ACE's view of the favourites: one that shares its row with other variants gets a row of its own there
    if (missionNamespace getVariable ["ace_arsenal_favoritesOnly", false]) then {
        private _list = _display displayCtrl 13;
        private _shown = createHashMap;
        for "_i" from 0 to (lbSize _list) - 1 do {_shown set [_list lbData _i, true]};
        {
            private _class = configName (configFile >> _root >> _x);
            if (_class != "" && {_class in _source} && {!(_class in _shown)}) then {[_root, _class, _list] call ace_arsenal_fnc_addListBoxItem};
        } forEach (missionNamespace getVariable ["ace_arsenal_favorites", createHashMap]);
    };
    private _worn = ace_arsenal_currentItems param [_cur, ""];
    if (_worn isEqualType "" && {_worn != ""}) then {
        if (_cur in [0, 1, 2, 9]) then {_worn = _worn call ace_arsenal_fnc_baseWeapon};
        private _m = [_root, _worn] call axr_fnc_modelOf;
        if (!isNil "_m") then {
            private _key = (_m select 0) get "key";
            private _shown = _rep getOrDefault [_key, ""];
            if (_shown != "" && {_shown != _worn} && {_worn in _source}) then {
                private _list = _display displayCtrl 13;
                private _rowShown = -1;
                private _rowWorn = -1;
                for "_i" from 0 to (lbSize _list) - 1 do {
                    private _data = _list lbData _i;
                    if (_data == _shown) then {_rowShown = _i};
                    if (_data == _worn) then {_rowWorn = _i};
                };
                if (_rowShown >= 0) then {
                    if (_rowWorn >= 0) then {
                        // ACE listed the worn class itself (unique item after a refresh): one row is enough
                        _list lbDelete _rowShown;
                    } else {
                        private _cfg = configFile >> _root >> _worn;
                        private _name = getText (_cfg >> "displayName");
                        _list lbSetData [_rowShown, _worn];
                        _list lbSetText [_rowShown, _name];
                        _list lbSetTooltip [_rowShown, format ["%1\n%2", _name, _worn]];
                        _list lbSetPicture [_rowShown, getText (_cfg >> "picture")];
                    };
                };
                _collapsed deleteAt _shown;
                private _value = _source get _worn;
                if (isNil "_value") then {_collapsed set [_worn, nil]} else {_collapsed set [_worn, _value]};
                _rep set [_key, _worn];
            };
        };
    };
};
_ars set ["decorate", true];
(_ars get "left") set ["sig", ""];
