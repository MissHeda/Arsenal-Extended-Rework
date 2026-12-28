/*
 * axr_fnc_setBroad - about how many grouped classes of the largest gear tab a blacklist pattern would give a row of
 * their own. Measured on everything ACE can list (ace_arsenal_configItems), not on the open Arsenal: a restricted
 * box is small, the next full Arsenal is not. Only tabs of more than 10,000 classes are looked at, each through an
 * even sample of about 2,000 classes (one regexMatch each).
 * Arguments: 0: patterns <STRING>  1: auto-detected families only <BOOL> (blacklist "exclude from auto-detection")
 * Return: estimated classes <NUMBER>
 */
params [["_text", "", [""]], ["_autoOnly", false, [false]]];
private _rx = [_text] call axr_fnc_wild;
private _cfg = uiNamespace getVariable "ace_arsenal_configItems";
if (_rx == "" || {isNil "_cfg"}) exitWith {0};
private _empty = createHashMap;
private _most = 0;
{
    _x params ["", "_virt", "_sub", "", "_root"];
    private _tab = _cfg getOrDefault [_virt, _empty];
    if (_sub != -1) then {_tab = _tab getOrDefault [_sub, _empty]};
    private _n = count _tab;
    if (_n <= 10000) then {continue};
    private _seqMap = axr_classSeq getOrDefault [_root, _empty];
    private _all = keys _tab;
    private _step = (floor (_n / 2000)) max 1;
    private _tried = 0;
    private _hits = 0;
    for "_i" from 0 to _n - 1 step _step do {
        private _cls = toLowerANSI (_all select _i);
        _tried = _tried + 1;
        // only a class that is grouped now gets a row of its own
        if (
            ((!_autoOnly && {_cls in _seqMap}) || {
                // (a group of the whitelist is no detected family)
                private _m = axr_autoActive get (_root + "/" + _cls);
                !isNil "_m" && {!_autoOnly || {!((_m select 0) get "forced")}}
            })
            && {_cls regexMatch _rx}
        ) then {_hits = _hits + 1};
    };
    _most = _most max round (_n * _hits / (_tried max 1));
} forEach axr_meta;
_most
