/*
 * axr_fnc_catSelect - takes the marked item. Weapons, gear and attachments: put on. Contents of a uniform, vest or
 * backpack: one more or one less (five with Shift, as in the list). The catalogue
 * stays open (Mia 2026-12-26), "Back", the X and Esc close it.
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
private _why = "STR_axr_cat_failed";
private _done = if (_side == "veh") then {
    private _no = ["take", _cls] call axr_veh_fnc_catalog;
    if (_no != "") then {_why = _no};
    _no == ""
} else {[_side, _cls, _amount] call axr_fnc_catTake};
if (count axr_cat == 0) exitWith {};
if (!_cargo && {_done}) exitWith {
    _cat set ["wornCls", _cls];
    [true] call axr_fnc_catDraw;
    [] call axr_fnc_catDetail;
};
if (_cargo) then {
    if (_done && {(_cat get "entries") findIf {(_x select 0) == _cls} < 0}) then {
        // a variant got a row of its own: it is an entry now
        private _old = _cat get "entries";
        private _entries = [_side] call axr_fnc_catRead;
        _cat set ["entries", _entries];
        // the variants picked on other tiles stay, the places of the entries have changed
        private _own = createHashMap;
        {
            private _was = (_old select _x) select 0;
            private _at = _entries findIf {(_x select 0) == _was};
            if (_at >= 0 && {(_y select 0) != _cls}) then {_own set [_at, _y]};
        } forEach (_cat get "own");
        _cat set ["own", _own];
        if (trim (_cat get "text") != "" && {!(_cat get "reading")}) then {   // all kept: no tiles gone for a few frames
            [_entries, "", _cat get "text"] call axr_fnc_catFilter;
        };
        _cat set ["mark", _entries findIf {(_x select 0) == _cls}];
        ["new"] call axr_fnc_catTabs;
        ["show"] call axr_fnc_catTabs;
        ["keep"] call axr_fnc_catList;
        [_cat get "mark", true] call axr_fnc_catMark;
    } else {
        // a tile that stands for a variant whose own tile is hidden: its amount is a copy
        private _entries = _cat get "entries";
        private _at = _entries findIf {(_x select 0) == _cls};
        private _copy = (_cat get "own") get _mark;
        if (_at >= 0 && {!isNil "_copy"}) then {_copy set [9, (_entries select _at) select 9]};
        [true] call axr_fnc_catDraw;   // amounts, and what no longer fits
        [] call axr_fnc_catDetail;
    };
};
if (!_done) then {
    private _author = _cat get "author";
    _author ctrlSetText localize _why;
    _author ctrlSetTextColor [1, 0.72, 0.2, 1];
};
