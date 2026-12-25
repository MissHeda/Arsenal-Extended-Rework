/*
 * axr_fnc_catNames - reads the names and classes of the variants grouped into the entries, for the search (axr_fnc_catFilter).
 * Reading all of them takes a while the first time, so axr_fnc_catTick does it a few milliseconds per frame. The texts are kept
 * for the game, one per model, as long as the Arsenal offers the same classes of it.
 * Arguments: 0: side <STRING> "left" / "right"  1: seconds to spend <NUMBER> (default -1: until done; 0: only ask)
 * Return: whether all are read <BOOL>
 */
params [["_side", "left", [""]], ["_budget", -1, [0]]];
private _ars = axr_ars;
private _data = _ars get ("catData" + _side);
if (isNil "_data" || {isNil {_data get "next"}}) exitWith {true};   // nothing searched yet
private _entries = _data get "entries";
private _variants = _data get "variants";
private _next = _data get "next";
private _count = count _entries;
if (_next >= _count) exitWith {true};
if (_budget == 0) exitWith {false};

private _until = diag_tickTime + _budget;
private _root = _data get "optRoot";
private _line = toString [10];
private _names = uiNamespace getVariable "axr_nameCache";   // shared with axr_fnc_searchVariants
if (isNil "_names") then {
    _names = createHashMap;
    uiNamespace setVariable ["axr_nameCache", _names];
};
private _kept = uiNamespace getVariable "axr_catVariants";
if (isNil "_kept") then {
    _kept = createHashMap;
    uiNamespace setVariable ["axr_catVariants", _kept];
};
private _isRight = _side == "right";
private _offered = (_ars getOrDefault ["right", axr_emptyMap]) getOrDefault ["attAllowed", axr_emptyMap];
private _tab = if (_isRight) then {[]} else {_ars getOrDefault ["tab" + str (_data get "panel"), []]};
private _source = _tab param [2, axr_emptyMap];
// what the Arsenal offers, as a short text: another one makes the kept texts invalid
private _stamp = _data get "sourceStamp";
if (isNil "_stamp") then {
    _stamp = if (_isRight) then {""} else {
        if (_tab param [7, false]) then {"full|" + axr_cacheStamp} else {
            private _all = keys _source;
            _all sort true;
            hashValue _all
        }
    };
    _data set ["sourceStamp", _stamp];
};

private _from = _next;
for "_i" from _from to _count - 1 do {
    // at least ten per call: after days of play the clock is coarser than the budget
    if (_budget > 0 && {_i - _from >= 10} && {diag_tickTime >= _until}) exitWith {};
    _next = _i + 1;
    private _entry = _entries select _i;
    if (_entry select 5) then {
        private _m = [_root, _entry select 0, false] call axr_fnc_modelOf;
        if (!isNil "_m") then {
            private _rec = _m select 0;
            private _key = _rec get "key";
            private _classes = if (_isRight) then {(_offered getOrDefault [_key, [0, []]]) select 1} else {[]};
            private _sign = if (_isRight) then {hashValue _classes} else {_stamp};
            private _id = format ["%1|%2|%3", _side, _root, _key];
            (_kept getOrDefault [_id, ["", ""]]) params ["_was", "_text"];
            if (_was isNotEqualTo _sign) then {
                if (!_isRight) then {_classes = (values (_rec get "byTuple")) select {_x in _source}};
                private _parts = createHashMap;   // many variants share a name
                {
                    private _cls = _x;
                    _parts set [_cls, true];
                    _parts set [_names getOrDefaultCall [_root + _cls, {getText (configFile >> _root >> _cls >> "displayName")}, true], true];
                } forEach _classes;
                _text = toLower ((keys _parts) joinString _line);
                _kept set [_id, [_sign, _text]];
            };
            _variants set [_i, _text];
        };
    };
};
_data set ["next", _next];
_next >= _count
