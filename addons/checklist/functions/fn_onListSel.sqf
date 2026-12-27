// LBSelChanged of the checklist: toggle one mod or setting, or check/uncheck all listed mods, for the side whose
// checklist is open (axr_cl_listSide); with "Sync left and right panel" on for both sides. The selection is
// cleared afterwards, so the next click on the same row fires again.
// Check/uncheck all only touch the mods of this arsenal; saved states of other mods stay.
// Sync switched on: the side where it was ticked becomes the shared state (fn_copySide); switched off, both sides
// keep that state and go separate ways from there.
// One toggle per mouse press: dragging across rows changes the selection again; that is ignored until
// the button is released (axr_cl_dragLock = tick time of the toggle, -1 = free; cleared in fn_onFrame).
params ["_list", "_index"];
if (missionNamespace getVariable ["axr_cl_ignoreSel", false]) exitWith {};
private _side = missionNamespace getVariable ["axr_cl_listSide", -1];
private _value = _list lbValue _index;
if (_index < 0 || {isNil "axr_cl_mods"} || {!(_side in [0, 1])}) exitWith {};
// drag lock active, or the separator row: only clear the selection
if ((missionNamespace getVariable ["axr_cl_dragLock", -1]) >= 0 || {_value == -9}) exitWith {
    axr_cl_ignoreSel = true;
    _list lbSetCurSel -1;
    axr_cl_ignoreSel = false;
};
axr_cl_dragLock = diag_tickTime;

private _sides = [[_side], [0, 1]] select axr_cl_sync;
private _fnc_dropSortCache = {
    // ACE caches sort values per sort + item (ace_arsenal_sortCache): drop ours so the panels sort again
    private _cache = uiNamespace getVariable ["ace_arsenal_sortCache", createHashMap];
    if (_cache isEqualType createHashMap) then {
        {
            if ((_x find axr_cl_sortClass) == 0) then {_cache deleteAt _x};
        } forEach keys _cache;
    };
};

private _keys = axr_cl_mods apply {_x select 0};
switch (_value) do {
    case -1: {
        {
            private _unchecked = axr_cl_unchecked select _x;
            {_unchecked deleteAt _x} forEach _keys;
        } forEach _sides;
    };
    case -2: {
        {
            private _unchecked = axr_cl_unchecked select _x;
            {_unchecked set [_x, true]} forEach _keys;
        } forEach _sides;
    };
    case -3: {
        private _new = !(axr_cl_grouped select _side);
        {axr_cl_grouped set [_x, _new]} forEach _sides;
        call _fnc_dropSortCache;
    };
    case -4: {
        private _new = !(axr_cl_ascending select _side);
        {axr_cl_ascending set [_x, _new]} forEach _sides;
        call axr_cl_fnc_applyDirection; // the refill below sorts with it (fnc_fillSort reads ACE's last direction)
    };
    case -5: {
        private _new = !(axr_cl_favorites select _side);
        {axr_cl_favorites set [_x, _new]} forEach _sides;
    };
    case -6: {
        axr_cl_sync = !axr_cl_sync;
        if (axr_cl_sync) then {
            [_side] call axr_cl_fnc_copySide;
            _sides = [0, 1];
            call _fnc_dropSortCache; // "Sort mods together" of the other side may have changed
            call axr_cl_fnc_applyDirection;
        } else {
            _sides = []; // nothing changed, no refill
        };
    };
    default {
        private _key = _list lbData _index;
        {
            private _unchecked = axr_cl_unchecked select _x;
            if (_key in _unchecked) then {_unchecked deleteAt _key} else {_unchecked set [_key, true]};
        } forEach _sides;
    };
};

axr_cl_ignoreSel = true;
[_list] call axr_cl_fnc_updatePictures;
_list lbSetCurSel -1;
axr_cl_ignoreSel = false;
[ctrlParent _list] call axr_cl_fnc_updateButtons;
if (_sides isEqualTo []) exitWith {};
// the checklist of the catalogue: its tiles follow, the lists of the Arsenal when it closes
if (count axr_cat > 0 && {(axr_cat get "display") isEqualTo ctrlParent _list}) exitWith {["changed", _sides] call axr_fnc_catChecks};

// Refill the changed sides in checklist mode, at most once per frame (sides of several clicks are merged)
private _pending = missionNamespace getVariable ["axr_cl_refreshSides", []];
{_pending pushBackUnique _x} forEach _sides;
axr_cl_refreshSides = _pending;
if (missionNamespace getVariable ["axr_cl_refreshPending", false]) exitWith {};
axr_cl_refreshPending = true;
axr_cl_queue pushBack [{
    axr_cl_refreshPending = false;
    private _sides = missionNamespace getVariable ["axr_cl_refreshSides", []];
    axr_cl_refreshSides = [];
    private _display = ctrlParent _this;
    // a left refill also refills the right panel (ACE re-selects the equipped item)
    private _left = 0 in _sides && {[0] call axr_cl_fnc_isActive};
    if (_left) then {[_display, 0] call axr_cl_fnc_refreshSide};
    if (!_left && {1 in _sides} && {[1] call axr_cl_fnc_isActive}) then {[_display, 1] call axr_cl_fnc_refreshSide};
    if (axr_cl_listSide != -1) then {ctrlSetFocus _this}; // the refill may move the focus
}, _list];
