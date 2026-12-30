/*
 * axr_veh_fnc_favorite - favourites, as in the ACE Arsenal: Shift + double click on a row, the button shows all or only them.
 * Arguments: 0: what <STRING> "row" (1: [list, row]), "toggle", "text"
 */
params ["_what", ["_args", []]];
if (isNil "axr_veh_s") exitWith {};
private _s = axr_veh_s;
switch (_what) do {
    case "row": {
        if !(_s get "shift") exitWith {};
        _args params ["_list", "_row"];
        private _class = toLowerANSI (_list lbData _row);
        if (_class == "") exitWith {};
        private _favorites = _s get "favorites";
        if (_class in _favorites) then {_favorites deleteAt (_favorites find _class)} else {_favorites pushBack _class};
        ["fillLeft"] call axr_veh_fnc_later;
    };
    case "toggle": {
        _s set ["favOnly", !(_s get "favOnly")];
        ["text"] call axr_veh_fnc_favorite;
        ["fillLeft"] call axr_veh_fnc_later;
    };
    case "text": {
        private _button = (_s get "display") displayCtrl 10 controlsGroupCtrl 1006;
        _button ctrlSetText toUpper localize (["STR_axr_veh_fav_all", "STR_axr_veh_fav_only"] select (_s get "favOnly"));   // drawn in capitals, measured as written
        // the longest of the texts: on a narrow screen its letters get smaller
        private _size = _button getVariable "axr_size";
        if (isNil "_size") then {_size = ctrlFontHeight _button; _button setVariable ["axr_size", _size]};
        _button ctrlSetFontHeight _size;
        private _wide = ctrlTextWidth _button;
        private _room = 0.94 * (ctrlPosition _button select 2);
        if (_wide > _room) then {_button ctrlSetFontHeight (_size * _room / _wide)};
    };
};
