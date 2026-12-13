// Sets the checkbox pictures of the open side's checklist (axr_cl_listSide): setting rows (fn_fillList: lbValue
// -3 .. -6) and every mod row (0); check all / uncheck all and the separator have none.
params ["_list"];
private _side = 0 max (missionNamespace getVariable ["axr_cl_listSide", 0]) min 1;
private _pictures = [
    "\a3\ui_f\data\GUI\RscCommon\RscCheckBox\CheckBox_checked_ca.paa",
    "\a3\ui_f\data\GUI\RscCommon\RscCheckBox\CheckBox_unchecked_ca.paa"
];
private _unchecked = axr_cl_unchecked select _side;
for "_i" from 0 to (lbSize _list) - 1 do {
    switch (_list lbValue _i) do {
        case -3: {_list lbSetPicture [_i, _pictures select !(axr_cl_grouped select _side)]};
        case -4: {_list lbSetPicture [_i, _pictures select !(axr_cl_ascending select _side)]};
        case -5: {_list lbSetPicture [_i, _pictures select !(axr_cl_favorites select _side)]};
        case -6: {_list lbSetPicture [_i, _pictures select !axr_cl_sync]};
        case 0: {_list lbSetPicture [_i, _pictures select ((_list lbData _i) in _unchecked)]};
    };
};
