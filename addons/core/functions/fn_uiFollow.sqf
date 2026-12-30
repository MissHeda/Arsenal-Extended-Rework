/*
 * axr_fnc_uiFollow - an option panel follows its list: hidden interface, weapon / container view, fades. Every frame.
 * Arguments: 0: state of the panel <HASHMAP>
 */
params ["_st"];
private _group = _st get "group";
private _list = _st get "list";
private _show = !isNil {_st get "rec"} && {ctrlShown _list} && {ctrlFade _list < 0.5};
// showing goes through the layout: ctrlShow true on the group would show folded values again
if ((ctrlShown _group) isNotEqualTo _show) then {if (_show) then {[_st get "side"] call axr_fnc_uiLayout} else {_group ctrlShow false}};
// the header bar and surface on the display follow the panel (axr_fnc_uiLayout shows them with it)
if (!ctrlShown _group) then {
    {if (ctrlShown _x) then {_x ctrlShow false}} forEach ((_st getOrDefault ["chrome", []]) + [_st getOrDefault ["headFold", controlNull]]);
};
