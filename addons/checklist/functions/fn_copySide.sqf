// Copies the checklist state of one panel side to the other (sync switched on, profile loaded with sync on).
// The unchecked keys get a new hashmap: the sides never share a reference.
// Params: 0: source side <NUMBER> 0 left / 1 right
params [["_from", 0, [0]]];
_from = 0 max _from min 1;
private _to = 1 - _from;

private _map = createHashMap;
{_map set [_x, true]} forEach keys (axr_cl_unchecked select _from);
axr_cl_unchecked set [_to, _map];
{
    _x set [_to, _x select _from];
} forEach [axr_cl_grouped, axr_cl_ascending, axr_cl_favorites];
