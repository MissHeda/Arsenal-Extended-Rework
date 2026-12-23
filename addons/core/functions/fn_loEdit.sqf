/*
 * axr_fnc_loEdit - new, rename, delete a category. The name comes from the text box below the column. Deleting asks
 * once (a second click within four seconds) and keeps the loadouts: they have no category then.
 * Arguments: 0: "new" / "rename" / "delete" <STRING>
 */
params ["_what"];
private _lo = axr_lo;
if (isNull (_lo getOrDefault ["display", displayNull])) exitWith {};
private _cats = _lo get "cats";
private _of = _lo get "of";
private _view = _lo get "view";
private _title = _lo get "title";
private _own = !(_view in ["*", ""]);
private _fnc_say = {
    _title ctrlSetText _this;
    _title ctrlSetTextColor [0.96, 0.65, 0.14, 1];
    _lo set ["sayUntil", diag_tickTime + 4];
    [] spawn {
        disableSerialization;
        uiSleep 4.1;
        if (diag_tickTime < (axr_lo getOrDefault ["sayUntil", 1e9])) exitWith {};
        private _title = axr_lo getOrDefault ["title", controlNull];
        _title ctrlSetText localize "STR_axr_lo_categories";
        _title ctrlSetTextColor [1, 1, 1, 1];
    };
};
if (_what == "delete") exitWith {
    if (!_own) exitWith {};
    if ((_lo getOrDefault ["sureOf", ""]) isNotEqualTo _view || {diag_tickTime > (_lo get "sure")}) exitWith {
        _lo set ["sureOf", _view];
        _lo set ["sure", diag_tickTime + 4];
        (localize "STR_axr_lo_sure") call _fnc_say;
    };
    _lo set ["sure", -1];
    {if ((_y select 1) isEqualTo _view) then {_of deleteAt _x}} forEach +_of;
    _cats deleteAt (_cats find _view);
    _lo set ["dirty", true];
    _lo set ["view", "*"];
    [] call axr_fnc_loCats;
    [] call axr_fnc_loFill;
};
private _edit = _lo get "edit";
private _name = [ctrlText _edit] call axr_fnc_loCatName;
if (_name in ["", "*"]) exitWith {
    (localize "STR_axr_lo_noname") call _fnc_say;
    ctrlSetFocus _edit;
};
private _same = _cats findIf {(toLower _x) isEqualTo (toLower _name)};
if (_what == "rename") then {
    if (!_own) exitWith {};
    if (_same >= 0 && {(_cats select _same) isNotEqualTo _view}) exitWith {(localize "STR_axr_lo_exists") call _fnc_say};
    _cats set [_cats find _view, _name];
    {if ((_y select 1) isEqualTo _view) then {_y set [1, _name]}} forEach _of;
    _lo set ["dirty", true];
    _lo set ["view", _name];
    _edit ctrlSetText "";
    [] call axr_fnc_loCats;
} else {
    if (_same >= 0) exitWith {(localize "STR_axr_lo_exists") call _fnc_say};
    if (count _cats >= 100) exitWith {(localize "STR_axr_lo_full") call _fnc_say};
    _cats pushBack _name;
    _lo set ["dirty", true];
    _edit ctrlSetText "";
    [] call axr_fnc_loCats;
};
