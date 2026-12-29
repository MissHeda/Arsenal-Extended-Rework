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
        ((_s get "display") displayCtrl 10 controlsGroupCtrl 1006) ctrlSetText localize (["STR_axr_veh_fav_all", "STR_axr_veh_fav_only"] select (_s get "favOnly"));
    };
};
