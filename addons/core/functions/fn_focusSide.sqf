/*
 * axr_fnc_focusSide - which item list a control belongs to: the list itself, or one of our buttons (option panel,
 * header bar, symbol in a row).
 * Arguments: 0: control <CONTROL>
 * Return: "left" / "right", "" for anything else (ACE's other controls, text boxes)
 */
params [["_ctrl", controlNull, [controlNull]]];
if (isNull _ctrl || {ctrlType _ctrl == 2}) exitWith {""};   // CT_EDIT
private _idc = ctrlIDC _ctrl;
if (_idc == 13) exitWith {"left"};
if (_idc in [14, 15]) exitWith {"right"};
private _side = _ctrl getVariable ["axr_side", -1];
if (_side isEqualTo 0) exitWith {"left"};
if (_side isEqualTo 1) exitWith {"right"};
private _group = ctrlParentControlsGroup _ctrl;
private _found = "";
{
    private _st = axr_ars getOrDefault [_x, createHashMap];
    private _own = _st getOrDefault ["group", controlNull];
    if (!isNull _own && {_ctrl isEqualTo _own || {_group isEqualTo _own} || {_ctrl isEqualTo (_st getOrDefault ["headFold", controlNull])}}) exitWith {_found = _x};
} forEach ["left", "right"];
_found
