// Is our sort selected in this ACE sort combo?
params ["_combo"];
private _index = lbCurSel _combo;
_index >= 0 && {((_combo lbData _index) find axr_cl_sortClass) == 0}
