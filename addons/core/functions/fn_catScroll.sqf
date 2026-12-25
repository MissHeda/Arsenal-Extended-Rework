/*
 * axr_fnc_catScroll - scrolls the tiles.
 * Arguments: 0: pixels from the top <NUMBER>  1: at once <BOOL> (default false: glides there, axr_fnc_catTick)
 */
params [["_to", 0, [0]], ["_atOnce", false, [false]]];
private _cat = axr_cat;
if (count _cat == 0) exitWith {};
_to = round ((_to min (_cat get "max")) max 0);
_cat set ["target", _to];
if (_atOnce && {_to != (_cat get "scroll")}) then {
    _cat set ["scroll", _to];
    [] call axr_fnc_catDraw;
};
