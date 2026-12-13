// Opens the mod checklist below the sort combos of a side (0 left, 1 right).
params ["_display", "_side"];
private _list = _display getVariable ["axr_cl_list", controlNull];
if (isNull _list) exitWith {};

call axr_cl_fnc_buildModList; // fresh each time: virtual items can change while the arsenal is open
axr_cl_listSide = _side;
[_list] call axr_cl_fnc_fillList;
[_display] call axr_cl_fnc_updateButtons;

// From the left edge of the sort combo to the right edge of the (parked) direction combo
(ctrlPosition (_display displayCtrl ([16, 17] select _side))) params ["_sx", "_sy", "", "_sh"];
((_display getVariable ["axr_cl_dirPos", [[0, 0, 0, 0], [0, 0, 0, 0]]]) select _side) params ["_dx", "", "_dw"];
private _rowH = 6 * (pixelH * pixelGridNoUIScale * 0.25); // rowHeight of axr_checklist_list
private _maxH = ((ctrlPosition (_display displayCtrl 13)) select 3) * 0.7; // 70 % of the item list
_list ctrlSetPosition [_sx, _sy + _sh, (_dx + _dw) - _sx, ((lbSize _list + 0.5) * _rowH) min _maxH];
_list ctrlCommit 0;
_list ctrlShow true;
ctrlSetFocus _list;
