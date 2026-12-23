/*
 * axr_fnc_loSync - compares ACE's saved loadouts with the names seen last: a renamed loadout keeps its category, a
 * deleted one gives it up, a new one gets the category that stands in the field. ACE raises no event for renaming, so this runs at every selection and button instead.
 */
private _lo = axr_lo;
if (isNull (_lo getOrDefault ["display", displayNull])) exitWith {};
private _old = _lo get "names";
private _now = call axr_fnc_loNames;
if (_old isNotEqualTo _now) then {
    private _was = _old apply {toLower _x};
    private _is = _now apply {toLower _x};
    private _gone = _was - _is;
    private _added = _now select {!((toLower _x) in _was)};
    private _of = _lo get "of";
    if (count _gone == 1 && {count _added == 1}) then {
        private _entry = _of get (_gone select 0);
        if (!isNil "_entry") then {_of set [toLower (_added select 0), [_added select 0, _entry select 1]]; _lo set ["dirty", true]};
    };
    private _cat = _lo getOrDefault ["comboCat", ""];
    if (_gone isEqualTo [] && {count _added == 1} && {_cat != ""} && {(missionNamespace getVariable ["ace_arsenal_currentLoadoutsTab", -1]) == 402}) then {
        _of set [toLower (_added select 0), [_added select 0, _cat]];
        _lo set ["dirty", true];
    };
    {
        if (_x in _of) then {
            _of deleteAt _x;
            _lo set ["dirty", true];
        };
    } forEach _gone;
    _lo set ["names", _now];
    [] call axr_fnc_loCats;
} else {
    [] call axr_fnc_loCombo;
};
