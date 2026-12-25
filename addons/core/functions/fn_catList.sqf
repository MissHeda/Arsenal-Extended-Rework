/*
 * axr_fnc_catList - works out which tiles there are (tab, search, sorting, "Only with options") and shows them.
 * Arguments: 0: where to scroll <STRING> "top" | "mark" (the marked tile in the middle) | "keep"
 */
params [["_where", "top", [""]]];
private _cat = axr_cat;
if (count _cat == 0) exitWith {};
private _entries = _cat get "entries";
private _shown = [_entries, _cat get "mod", _cat get "text", _cat get "onlyOptions", _cat get "sort", _cat get "up"] call axr_fnc_catFilter;
_cat set ["shown", _shown];
private _count = {((_entries select _x) select 0) != ""} count _shown;   // "Empty" is no item
(_cat get "count") ctrlSetText format [localize (["STR_axr_cat_items", "STR_axr_cat_item"] select (_count == 1)), _count];
(_cat get "none") ctrlShow (_shown isEqualTo []);

private _rowH = _cat get "rowH";
private _viewH = _cat get "viewH";
private _all = ceil (count _shown / (_cat get "cols")) * _rowH - (_cat get "gap");
_cat set ["max", (_all - _viewH) max 0];
// scroll bar: the thumb never gets too small to catch
private _bar = (_cat get "barPos") select 3;
_cat set ["thumbH", if (_all <= _viewH) then {0} else {(_bar * _viewH / _all) max (8 * (_cat get "unit") * pixelH)}];
private _to = 0;
if (_where == "keep") then {_to = _cat get "target"};
if (_where == "mark") then {
    private _k = _shown find (_cat get "mark");
    if (_k >= 0) then {_to = floor (_k / (_cat get "cols")) * _rowH - 0.5 * (_viewH - _rowH)};
};
_to = round ((_to min (_cat get "max")) max 0);
_cat set ["target", _to];
_cat set ["scroll", _to];
[true] call axr_fnc_catDraw;
