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
    };
};
private _display = _cat get "display";
private _panels = [missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1], missionNamespace getVariable ["ace_arsenal_currentRightPanel", -1]];
if (isNull _display) exitWith {[] call axr_fnc_catClosed};
// the right tab only matters to the right side: a weapon or "Empty" picked on the left can change it
private _n = [1, 2] select ((_cat get "side") == "right");
if (!_free || {(_panels select [0, _n]) isNotEqualTo ((_cat get "panels") select [0, _n])}) exitWith {[] call axr_fnc_catClose};

// search: 0.25 s after the last change. The first one reads the names of all variants, not at every letter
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
