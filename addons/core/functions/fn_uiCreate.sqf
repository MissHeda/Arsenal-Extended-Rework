/*
 * axr_fnc_uiCreate - an empty option panel for a list: its surface, header bar and controls group, and the state axr_fnc_uiShow works with.
 * Arguments: 0: display <DISPLAY>  1: side <STRING>  2: IDC of the group  3: IDC of the list  4: first IDC of the titles  5: of the values
 *            6: of values that do not fit the scheme (axr_fnc_uiBuild)
 * Return: state <HASHMAP>
 */
params ["_display", "_side", "_idcGroup", "_idcList", "_titleBase", "_valueBase", "_overflowBase"];
private _list = _display displayCtrl _idcList;
// the panel's surface first: drawn below its scrolling content
private _plate = _display ctrlCreate ["axr_ui_plate", -1];
private _group = _display ctrlCreate ["RscControlsGroupNoHScrollbars", _idcGroup];
_group ctrlSetPosition [0, 0, 0, 0];
_group ctrlShow false;
_group ctrlCommit 0;
// label and author keep their IDCs for scripts written for Arsenal Extended; the header bar shows them
{(_display ctrlCreate [_x, _idcGroup + 1 + _forEachIndex, _group]) ctrlShow false} forEach ["axr_ui_label", "axr_ui_author"];
// header bar on the display (it does not scroll): name, author, fold arrow; axr_fnc_uiLayout places it
private _chrome = [_plate] + (["axr_ui_bar", "axr_ui_barTitle", "axr_ui_barAuthor", "axr_ui_barArrow"] apply {_display ctrlCreate [_x, -1]});
{
    _x ctrlShow false;
    _x ctrlEnable false;
} forEach _chrome;
// a click on the header bar folds the whole panel (axr_fnc_uiFold)
private _headFold = _display ctrlCreate ["axr_ui_fold", -1];
_headFold ctrlShow false;
_headFold setVariable ["axr_fold", [_side, ""]];
_headFold ctrlSetTooltip localize "STR_axr_fold_panel_tip";
_headFold ctrlAddEventHandler ["ButtonClick", {[_this select 0] call axr_fnc_uiFold}];
createHashMapFromArray [
    ["side", _side], ["group", _group], ["list", _list], ["orig", ctrlPosition _list], ["idcGroup", _idcGroup],
    ["headFold", _headFold], ["chrome", _chrome],
    ["titleBase", _titleBase], ["valueBase", _valueBase], ["overflowBase", _overflowBase],
    ["ctrls", []], ["blocks", []], ["cells", []], ["cfgOf", createHashMap], ["sig", ""], ["mode", ""],
    ["stamp", ""], ["gen", 0], ["height", 0]
]
