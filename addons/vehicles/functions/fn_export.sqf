/*
 * axr_veh_fnc_export - the vehicle into the clipboard. With Shift: as script lines that make it in a mission.
 */
if (isNil "axr_veh_s") exitWith {};
private _s = axr_veh_s;
private _record = _s get "record";
private _text = "";
if (_s get "shift") then {
    private _br = toString [13, 10];
    private _class = _record get "class";
    private _lines = [
        format ["_vehicle = createVehicle [%1, position player, [], 5, ""NONE""];", str _class]
    ];
    private _parts = [];
    {_parts append _x} forEach (_record get "parts");
    private _paint = _record get "paint";
    _lines pushBack format ["[_vehicle, %1, %2] call BIS_fnc_initVehicle;", [[_paint, 1], false] select (_paint == ""), [_parts, false] select (_parts isEqualTo [])];
    if (_paint == "") then {{_lines pushBack format ["_vehicle setObjectTextureGlobal [%1, %2];", _forEachIndex, str _x]} forEach (_record get "textures")};
    {_lines pushBack format ["_vehicle setPylonLoadout [%1, %2, true, %3];", _forEachIndex + 1, str (_x select 0), _x select 1]} forEach (_record get "pylons");
    _lines pushBack "clearWeaponCargoGlobal _vehicle; clearMagazineCargoGlobal _vehicle; clearItemCargoGlobal _vehicle; clearBackpackCargoGlobal _vehicle;";
    {
        private _command = ["addWeaponCargoGlobal", "addMagazineCargoGlobal", "addItemCargoGlobal", "addBackpackCargoGlobal"] select _forEachIndex;
        private _amounts = _x select 1;
        {_lines pushBack format ["_vehicle %1 [%2, %3];", _command, str _x, _amounts select _forEachIndex]} forEach (_x select 0);
    } forEach (_record get "cargo");
    if (_record get "crew" isNotEqualTo []) then {
        _lines pushBack "createVehicleCrew _vehicle;";
        {
            _lines pushBack format ["{if ([toLower (_x select 1), _x select 2, _x select 3] isEqualTo %1) then {(_x select 0) setUnitLoadout %2}} forEach fullCrew _vehicle;", _x select 0, _x select 1];
        } forEach ((_record getOrDefault ["gear", []]) select {private _seat = _x select 0; (_record get "crew") findIf {(_x select [1, 3]) isEqualTo _seat} >= 0});
    };
    _text = _lines joinString _br;
} else {
    _text = str (["class", "paint", "textures", "parts", "pylons", "crew", "gear", "cargo"] apply {[_x, _record get _x]});
};
// ACE's way: the game's own command does nothing for clients in multiplayer and cuts long texts
{"ace" callExtension ["clipboard:append", [_x]]} forEach (_text regexFind ["[\s\S]{1,4000}/g"] apply {_x select 0 select 0});
"ace" callExtension ["clipboard:complete", []];
[localize "STR_axr_veh_exported"] call axr_veh_fnc_message;
