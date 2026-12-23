/*
 * axr_fnc_loClean - checks the stored loadout categories and returns valid ones. Pure.
 * Format (profileNamespace "axr_loadouts"): [1, categories <ARRAY of STRING>, [[loadout name, category], ...]]
 * Wrong parts are dropped, the rest is kept; a loadout in a category that does not exist has none.
 * Arguments: 0: stored value <ANY>
 * Return: <ARRAY> in that format
 */
params [["_raw", []]];
if !(_raw isEqualType [] && {count _raw == 3} && {(_raw param [0, 0]) isEqualTo 1}) exitWith {[1, [], []]};
_raw params ["", ["_catsIn", []], ["_pairsIn", []]];
private _cats = [];
if (_catsIn isEqualType []) then {
    {
        if (isNil "_x" || {!(_x isEqualType "")}) then {continue};
        private _name = [_x] call axr_fnc_loCatName;
        if (_name != "" && {count _cats < 100} && {_cats findIf {(toLower _x) isEqualTo (toLower _name)} == -1}) then {_cats pushBack _name};
    } forEach _catsIn;
};
private _pairs = [];
private _seen = createHashMap;
if (_pairsIn isEqualType []) then {
    {
        if (isNil "_x" || {!(_x isEqualType [])} || {count _x != 2} || {!(_x isEqualTypeAll "")}) then {continue};
        _x params ["_loadout", "_cat"];
        private _i = _cats findIf {(toLower _x) isEqualTo (toLower _cat)};
        if (_loadout == "" || {_i < 0} || {(toLower _loadout) in _seen}) then {continue};
        _seen set [toLower _loadout, true];
        _pairs pushBack [_loadout, _cats select _i];
    } forEach _pairsIn;
};
[1, _cats, _pairs]
