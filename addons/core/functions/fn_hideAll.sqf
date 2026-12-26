/*
 * axr_fnc_hideAll - hides everything of ours on the Arsenal (loadout screen: ACE hides its own controls there; shown
 * again by axr_fnc_tick when it closes).
 */
private _ctrls = [axr_ars getOrDefault ["gear", controlNull], axr_ars getOrDefault ["catButton", controlNull]] + (axr_ars getOrDefault ["space", []]);
{
    private _st = axr_ars getOrDefault [_x, createHashMap];
    _ctrls append [_st getOrDefault ["group", controlNull], _st getOrDefault ["headFold", controlNull]];
    _ctrls append (_st getOrDefault ["chrome", []]);
} forEach ["left", "right"];
{if (ctrlShown _x) then {_x ctrlShow false}} forEach _ctrls;
