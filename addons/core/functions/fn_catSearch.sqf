/*
 * axr_fnc_catSearch - the text in ACE's search bar must not thin the catalogue: takes it out (ACE fills the list again
 * without it) and puts it back when the catalogue closes. axr_fnc_catRead takes it out, the window puts it back.
 * Filling or searching a list makes ACE select the worn row again. For a weapon that swaps an attachment with a hidden
 * switch state (CBA accessory switching) for its base class (docs/design.md, section 6), so what the unit wears is
 * compared afterwards and put back.
 * The mods unticked in the checklist: while the catalogue is open its filter pauses, the lists hold every row (the catalogue
 * shows the ticked mods by itself, axr_fnc_catChecked, and takes items through these rows). Filled again only when needed.
 * Arguments: 0: side <STRING> "left" / "right"  1: put the text back <BOOL> (default false: take it out)
 *            2: the window stays open, for another category <BOOL> (default false): the checklist's filter stays paused
 * Return: whether the list was changed <BOOL>
 */
params [["_side", "left", [""]], ["_back", false, [false]], ["_stay", false, [false]]];
private _ars = axr_ars;
private _display = _ars getOrDefault ["display", displayNull];
private _unit = missionNamespace getVariable ["ace_arsenal_center", objNull];
if (isNull _display || {isNull _unit}) exitWith {false};
private _isRight = _side == "right";
private _left = missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1];
private _right = missionNamespace getVariable ["ace_arsenal_currentRightPanel", -1];
private _bar = _display displayCtrl ([18, 19] select _isRight);
private _key = "catText" + _side;
private _text = ctrlText _bar;
private _new = "";
if (_back) then {
    (_ars getOrDefault [_key, ["", []]]) params ["_stored", "_tabs"];
    _ars deleteAt _key;
    // not after a change of the tab: ACE empties its search bar then
    if (_text == "" && {_tabs isEqualTo ([[_left], [_left, _right]] select _isRight)}) then {_new = _stored};
};
// an empty bar is not enough: ACE's list can still be thinned by the last text (deleted without Enter)
private _last = missionNamespace getVariable [["ace_arsenal_lastSearchTextLeft", "ace_arsenal_lastSearchTextRight"] select _isRight, ""];
private _fill = -1;   // list to fill again for the checklist: 0 left (ACE fills the right one with it), 1 right
if (!isNil "axr_cl_paused") then {
    if (_back) then {
        if (_stay) exitWith {};
        axr_cl_paused = false;
        _fill = axr_cl_skipped find true;
        axr_cl_skipped = [false, false];
    } else {
        axr_cl_paused = true;
        if (axr_cl_thin select ([0, 1] select _isRight)) then {_fill = [0, 1] select _isRight};
    };
};
private _hasRight = _left in [2002, 2004, 2006, 2010, 2012, 2014, 2020];
if (_fill == 1 && {_right <= 0 || {!_hasRight}}) then {_fill = -1};
if (_fill < 0 && {([_text, _new] select _back) == ""} && {_back || {_last == ""}}) exitWith {false};
if (!_back && {_text != ""}) then {_ars set [_key, [_text, [[_left], [_left, _right]] select _isRight]]};

private _before = getUnitLoadout _unit;
private _items = +ace_arsenal_currentItems;
private _weapon = [2002, 2006, 2004, 2020] find _left;
private _itemsIdx = 18 + _weapon;
// ACE compares the row it selects with its own note of the slot: the base class there means "nothing new"
private _fnc_shield = {
    if (_weapon < 0) exitWith {};
    private _slots = +(ace_arsenal_currentItems select _itemsIdx);
    for "_i" from 0 to 3 do {
        private _cls = _slots param [_i, ""];
        if (_cls != "") then {_slots set [_i, _cls call ace_arsenal_fnc_baseWeapon]};
    };
    ace_arsenal_currentItems set [_itemsIdx, _slots];
};

call _fnc_shield;
_bar ctrlSetText _new;
if (_fill == 0) then {
    [_display, _display displayCtrl _left, false] call ace_arsenal_fnc_fillLeftPanel;
    if (_isRight && {ctrlText (_display displayCtrl 18) != ""}) then {
        call _fnc_shield;
        [_display, _display displayCtrl 18, false] call ace_arsenal_fnc_handleSearchbar;
    };
    call _fnc_shield;
};
if (_fill == 1) then {
    [_display, _display displayCtrl _right, false] call ace_arsenal_fnc_fillRightPanel;
    call _fnc_shield;
};
if (_fill < 0 || {_new != ""} || {_last != ""}) then {[_display, _bar, false] call ace_arsenal_fnc_handleSearchbar};
// the left row fills the right list again, without the text in the right search bar
if (!_isRight && {_right > 0} && {ctrlText (_display displayCtrl 19) != ""} && {_hasRight}) then {
    call _fnc_shield;
    [_display, _display displayCtrl 19, false] call ace_arsenal_fnc_handleSearchbar;
};

private _after = getUnitLoadout _unit;
private _fnc_worn = {
    // classes of the weapons, containers, headgear, goggles, binoculars, linked items
    _this apply {if (_x isEqualType []) then {if (count _x == 6) then {_x} else {_x param [0, ""]}} else {_x}}
};
if ((_before call _fnc_worn) isNotEqualTo (_after call _fnc_worn)) exitWith {
    [1, format ["catalogue: filling the list took something off, put back (tab %1)", _left]] call axr_fnc_log;
    _unit setUnitLoadout _before;
    ace_arsenal_currentItems = _items;
    true
};
if (_weapon >= 0) then {
    private _entry = [0, 1, 2, 8] select _weapon;
    private _old = _before select _entry;
    private _now = _after select _entry;
    if (_old isEqualTo []) exitWith {};
    {
        _x params ["_at", "_slot"];
        private _raw = _old select _at;
        if (_raw != "" && {_raw isNotEqualTo (_now select _at)}) then {_unit addWeaponItem [_old select 0, _raw, true]};
        // ACE's note as it was: its next fill leaves the state alone as well
        (ace_arsenal_currentItems select _itemsIdx) set [_slot, (_items select _itemsIdx) param [_slot, ""]];
    } forEach [[1, 0], [2, 1], [3, 2], [6, 3]];
};
true
