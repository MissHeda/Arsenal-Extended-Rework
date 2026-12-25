/*
 * axr_fnc_catSelect - takes the marked item. Weapons, gear and attachments: put on, the catalogue closes. Contents of a uniform, vest or
 * backpack: one more or one less (five with Shift, as in the list), the catalogue stays open.
 * Arguments: 0: amount <NUMBER> 1 or -1
 */
params [["_amount", 1, [0]]];
private _cat = axr_cat;
if (count _cat == 0) exitWith {};
private _mark = _cat get "mark";
if (_mark < 0) exitWith {};
private _cls = _cat get "cls";
private _side = _cat get "side";
private _cargo = _cat get "cargo";
if (_cargo && {_cat get "shift"}) then {_amount = 5 * _amount};
private _done = [_side, _cls, _amount] call axr_fnc_catTake;
if (count axr_cat == 0) exitWith {};
if (!_cargo && {_done}) exitWith {[] call axr_fnc_catClose};
if (_cargo) then {
    if (_done && {(_cat get "entries") findIf {(_x select 0) == _cls} < 0}) then {
        // a variant got a row of its own: it is an entry now
        private _entries = [_side] call axr_fnc_catRead;
        _cat set ["entries", _entries];
        _cat set ["own", createHashMap];
        _cat set ["mark", _entries findIf {(_x select 0) == _cls}];
        ["new"] call axr_fnc_catTabs;
        ["show"] call axr_fnc_catTabs;
        ["keep"] call axr_fnc_catList;
        [_cat get "mark", true] call axr_fnc_catMark;
    } else {
        [true] call axr_fnc_catDraw;   // amounts, and what no longer fits
        [] call axr_fnc_catDetail;
    };
};
if (!_done) then {
    private _author = _cat get "author";
    _author ctrlSetText localize "STR_axr_cat_failed";
    _author ctrlSetTextColor [1, 0.72, 0.2, 1];
};
