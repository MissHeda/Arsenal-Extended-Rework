/*
 * axr_fnc_catKey - keys of the catalogue. Arrows, page up and down, Home and End move the mark and keep it in view, Enter takes the
 * item, Ctrl+F goes to the search box, Esc closes the window alone. The search box keeps left, right, Home, End.
 * Arguments: as KeyDown gives them - 0: display  1: DIK code  2: Shift  3: Ctrl  4: Alt
 * Return: true when the key was used <BOOL>
 */
params ["_display", ["_key", -1, [0]], ["_shift", false], ["_ctrl", false]];
private _cat = axr_cat;
if (count _cat == 0) exitWith {false};
_cat set ["shift", _shift];
// the open checklist: Esc closes it alone, the other keys are its own
if ((missionNamespace getVariable ["axr_cl_listSide", -1]) >= 0) exitWith {
    if (_key == 1) then {["close"] call axr_fnc_catChecks; ctrlSetFocus (_cat get "park")};
    _key == 1
};
if (_key == 1) exitWith {[] call axr_fnc_catClose; true};
if (_key == 33 && {_ctrl}) exitWith {ctrlSetFocus (_cat get "edit"); true};
private _type = ctrlType focusedCtrl _display;
if (_type == 4) exitWith {false};   // CT_COMBO
private _typing = _type == 2;       // CT_EDIT
if (_key in [28, 156]) exitWith {
    if (_typing) then {
        ctrlSetFocus (_cat get "park");   // done with typing: the arrows go to the tiles
    } else {
        [1] call axr_fnc_catSelect;
    };
    true
};
private _cols = _cat get "cols";
private _page = _cols * ((floor ((_cat get "viewH") / (_cat get "rowH"))) max 1);
private _by = switch (_key) do {
    case 200: {-_cols};
    case 208: {_cols};
    case 201: {-_page};
    case 209: {_page};
    case 203: {[-1, 0] select _typing};
    case 205: {[1, 0] select _typing};
    case 199: {[-1e6, 0] select _typing};
    case 207: {[1e6, 0] select _typing};
    default {0};
};
if (_by == 0) exitWith {false};
private _shown = _cat get "shown";
if (_shown isEqualTo []) exitWith {true};
private _k = _shown find (_cat get "mark");
// the marked item is not among these tiles: start at the first one in view
_k = if (_k < 0) then {floor ((_cat get "target") / (_cat get "rowH") + 0.5) * _cols} else {_k + _by};
[_shown select ((_k max 0) min (count _shown - 1)), true] call axr_fnc_catMark;
true
