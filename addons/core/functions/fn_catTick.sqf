/*
 * axr_fnc_catTick - every frame while the Arsenal is open (axr_fnc_tick): closes the catalogue when something else took over
 * (other category, loadout screen, hidden interface), runs the search a moment after the last letter, moves the tiles.
 */
private _ars = axr_ars;
private _parent = _ars getOrDefault ["display", displayNull];
if (isNull _parent) exitWith {};
private _free = ctrlShown (_parent displayCtrl 10) && {!(_ars getOrDefault ["loadouts", false])};
private _cat = axr_cat;
if (count _cat == 0) exitWith {
    private _side = _ars get "catBack";
    if (!isNil "_side" && {_free}) then {
        _ars deleteAt "catBack";
        [_side, true] call axr_fnc_catSearch;
        // an item taken has to be in the list: a text in ACE's search bar that does not find it goes
        private _taken = _ars getOrDefault ["catTaken", ""];
        _ars deleteAt "catTaken";
        if (_taken != "" && {ctrlText (_parent displayCtrl ([18, 19] select (_side == "right"))) != ""} && {!(([_side, _taken] call axr_fnc_catRow) select 1)}
            // weapons and attachments: ACE's row can carry the base class
            && {!((missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1]) in [2002, 2004, 2006, 2020]) || {!(([_side, _taken call ace_arsenal_fnc_baseWeapon] call axr_fnc_catRow) select 1)}}) then {
            [_side] call axr_fnc_catSearch;
            _ars deleteAt ("catText" + _side);
            [_side, true] call axr_fnc_catSearch;
        };
        // the arrow keys go to the list the catalogue belongs to (axr_fnc_focus let go of it). "listAt": the click that
        // closed the window is not one of the player into the Arsenal
        private _cargo = (missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1]) in [2010, 2012, 2014];
        private _list = _parent displayCtrl (if (_side == "left") then {13} else {[14, 15] select _cargo});
        if (ctrlShown _list) then {
            _ars set ["keyList", _list];
            _ars set ["listAt", diag_tickTime];
            ctrlSetFocus _list;
        };
    };
};
private _display = _cat get "display";
private _panels = [missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1], missionNamespace getVariable ["ace_arsenal_currentRightPanel", -1]];
if (isNull _display) exitWith {[] call axr_fnc_catClosed};
// the right tab only matters to the right side: a weapon or "Empty" picked on the left can change it
private _n = [1, 2] select ((_cat get "side") == "right");
if (!_free || {(_panels select [0, _n]) isNotEqualTo ((_cat get "panels") select [0, _n])}) exitWith {[] call axr_fnc_catClose};

// a double click: with the button up, after 0.4 s at the latest (whether inputMouse knows the button here is not sure)
private _takeAt = _cat get "takeAt";
if (!isNil "_takeAt" && {(inputMouse 0) == 0 && {diag_tickTime - _takeAt > 0.15} || {diag_tickTime - _takeAt > 0.4}}) exitWith {
    _cat deleteAt "takeAt";
    [1] call axr_fnc_catSelect;
};

// a category picked in the row at the top: now, not inside the click of a button that goes with it
private _goto = _cat getOrDefault ["goto", -1];
if (_goto >= 0) exitWith {
    _cat set ["goto", -1];
    [_goto] call axr_fnc_catGoto;
};

// search: 0.25 s after the last change
private _text = ctrlText (_cat get "edit");
private _hint = _cat get "hint";
if (ctrlShown _hint isNotEqualTo (_text == "")) then {_hint ctrlShow (_text == "")};
if (_text isNotEqualTo (_cat get "typed")) then {
    _cat set ["typed", _text];
    _cat set ["typedAt", diag_tickTime];
};
if (_text isNotEqualTo (_cat get "text") && {diag_tickTime - (_cat get "typedAt") >= 0.25}) then {
    _cat set ["text", _text];
    ["top"] call axr_fnc_catList;
};
// names of the variants for it: 5 ms per frame, then the tiles they add
if (_cat get "reading" && {[_cat get "side", 0.005] call axr_fnc_catNames}) then {["keep"] call axr_fnc_catList};

// contents: what no longer fits after a + or fits again after a -
if (_cat get "cargo" && {call axr_fnc_catGrey}) then {
    [true] call axr_fnc_catDraw;
    [] call axr_fnc_catDetail;
};

// a sort field keeps the keyboard after a pick, the arrow keys belong to the tiles
private _focus = _cat get "focus";
if (_focus >= 0 && {diag_frameNo >= _focus}) then {
    _cat set ["focus", -1];
    ctrlSetFocus (_cat get "park");
};

// a button let go outside the window reports nothing. Whether inputMouse knows the button here shows at the press
private _drag = _cat get "drag";
if (_drag isNotEqualTo []) then {
    if ((inputMouse 0) > 0) then {_drag set [1, true]} else {if (_drag select 1) then {_cat set ["drag", []]}};
    if ((_cat get "drag") isNotEqualTo []) then {["move"] call axr_fnc_catMouse};
};

// the row below the edge is more than the group holds: the engine must not scroll it by itself
private _group = _cat get "group";
if ((ctrlScrollValues _group) findIf {_x > 0} >= 0) then {_group ctrlSetScrollValues [0, 0]};

private _scroll = _cat get "scroll";
private _off = (_cat get "target") - _scroll;
if (_off == 0) exitWith {};
// a third of the way per frame at 60 fps, the same speed at any frame rate
private _part = 1 - (0.66 ^ ((diag_deltaTime * 60) max 0.1 min 6));
_cat set ["scroll", if (abs _off < 1.5) then {_cat get "target"} else {_scroll + _off * _part}];
[] call axr_fnc_catDraw;
