// Moves our sort entry directly behind ACE "Sort by mod" in every tab. Idempotent.
// ACE sort IDs are <configClass><L|R><2-digit tab>, e.g. "ACE_modL03".
private _fnc_class = {
    private _id = _this param [0, ""];
    if (_id isEqualType "" && {count _id > 3}) then {_id select [0, count _id - 3]} else {""}
};

{
    private _tabs = missionNamespace getVariable [_x, []];
    if !(_tabs isEqualType []) then {continue};
    {
        if !(_x isEqualType []) then {continue};
        private _list = _x;
        private _own = _list findIf {_x isEqualType [] && {(_x call _fnc_class) == axr_cl_sortClass}};
        private _mod = _list findIf {_x isEqualType [] && {(_x call _fnc_class) == "ACE_mod"}};
        if (_own == -1 || {_mod == -1} || {_own == _mod + 1}) then {continue};
        private _entry = _list deleteAt _own;
        if (_own < _mod) then {_mod = _mod - 1};
        _list insert [_mod + 1, [_entry]];
    } forEach _tabs;
} forEach ["ace_arsenal_sortListLeftPanel", "ace_arsenal_sortListRightPanel"];
