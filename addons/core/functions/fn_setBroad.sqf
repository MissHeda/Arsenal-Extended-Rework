/*
 * axr_fnc_setBroad - about how many grouped classes of the largest tab a "never group" pattern would give a row of
 * their own. Only tabs of more than 10,000 classes are looked at, each through an even sample of about 2,000
 * classes (one regexMatch each).
 * Arguments: 0: patterns <STRING>  Return: estimated classes <NUMBER>
 */
params [["_text", "", [""]]];
private _rx = [_text] call axr_fnc_wild;
if (_rx == "") exitWith {0};
private _most = 0;
{
    private _tab = axr_ars get ("tab" + str (_x select 0));
    if (isNil "_tab") then {continue};
    _tab params ["_root", "", "_source"];
    private _n = count _source;
    if (_n <= 10000) then {continue};
    private _seqMap = axr_classSeq getOrDefault [_root, createHashMap];
    private _all = keys _source;
    private _step = (floor (_n / 2000)) max 1;
    private _tried = 0;
    private _hits = 0;
    for "_i" from 0 to _n - 1 step _step do {
        private _cls = toLowerANSI (_all select _i);
        _tried = _tried + 1;
        // only a class that is grouped now gets a row of its own
        if ((_cls in _seqMap || {(_root + "/" + _cls) in axr_autoActive}) && {_cls regexMatch _rx}) then {_hits = _hits + 1};
    };
    _most = _most max round (_n * _hits / (_tried max 1));
} forEach axr_meta;
_most
