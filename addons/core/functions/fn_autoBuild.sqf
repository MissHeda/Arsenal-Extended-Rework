/*
 * axr_fnc_autoBuild - finds families of classes that have no XtdGear data and differ only in one
 * colour / camouflage token of their class name (ACE_Flag_Green / ACE_Flag_Red, H_HelmetB / H_HelmetB_black).
 * Runs once at XEH preStart and stores plain data in uiNamespace (variable axr_auto); the settings
 * (on / off, blacklists) are applied later by axr_fnc_autoApply.
 *
 * Two classes are only put together when
 *  - both are visible in the Arsenal (scope 2), have no XtdGear data and did not opt out (axr_autoDetect = 0),
 *  - their names, split at "_", are equal except at one position (or one of them lacks that token);
 *    a variant word at the end of a token counts as a token of its own when it starts with a capital after a
 *    small letter or digit (ACE_ChalkRed -> ace, chalk, red; Titan is not "ti" + "tan"),
 *  - every token at that position is a known variant word (CfgAxrTokens, mods can add words),
 *  - they are the same item otherwise: same item type, armour, capacity, magazines and muzzles.
 *    Model file and mass may differ: most mods ship one p3d per colour, and the mass of a colour is now and
 *    then typed differently (measured on BWSK Weapons: with "same model file" not one of its 118 colour
 *    families was found, see tools/verify/auto_check.py).
 * A class belongs to one family at most; larger families and tokens further right win.
 *
 * Stored: Array of [root, key, label, [[class, token, token label, display name], ...]] in config order.
 */
private _t0 = diag_tickTime;
private _index = uiNamespace getVariable "axr_index";
private _log = uiNamespace getVariable "axr_fnc_log";
private _validWeapon = uiNamespace getVariable "axr_fnc_validWeapon";
if (isNil "_index") exitWith {uiNamespace setVariable ["axr_auto", []]};
private _classSeq = _index get "classSeq";

private _tokens = createHashMap;
{
    private _label = getText (_x >> "label");
    _tokens set [toLowerANSI configName _x, [_label, configName _x] select (_label == "")];
} forEach ("true" configClasses (configFile >> "CfgAxrTokens"));
private _baseLabel = localize "STR_axr_tok_base";
if (_baseLabel == "") then {_baseLabel = "Standard"};

private _fnc_identity = {
    params ["_root", "_cfg"];
    private _info = _cfg >> "ItemInfo";
    private _parts = [getNumber (_cfg >> "type")];
    if (_root == "CfgWeapons") then {
        _parts append [
            getNumber (_info >> "type"), getText (_info >> "containerClass"), getArray (_cfg >> "magazines"),
            getArray (_cfg >> "muzzles"), getNumber (_info >> "armor")
        ];
    };
    if (_root == "CfgVehicles") then {_parts append [getNumber (_cfg >> "maximumLoad"), getText (_cfg >> "vehicleClass")]};
    if (_root == "CfgMagazines") then {
        // the same rounds, the same weight, the same ammunition: only a colour differs, of the magazine, the tracers or the light
        // (ammunition of its own per colour: its name without the colour and what it does count). Smoke and chemlights: its kind
        // and how long it burns; from an hour on that makes no difference (chemlights 8 or 12 hours, by colour)
        private _ammo = getText (_cfg >> "ammo");
        private _ammoCfg = configFile >> "CfgAmmo" >> _ammo;
        private _kind = toLowerANSI getText (_ammoCfg >> "simulation");
        _ammo = if (["smoke", "illum"] findIf {_x in _kind} != -1) then {
            _kind + str ((getNumber (_ammoCfg >> "timeToLive")) min 3600)
        } else {
            str [(((toLowerANSI _ammo) splitString "_") select {!(_x in _tokens)}) joinString "_", _kind,
                getNumber (_ammoCfg >> "hit"), getNumber (_ammoCfg >> "indirectHit"), getNumber (_ammoCfg >> "caliber")]
        };
        _parts append [
            getNumber (_cfg >> "count"), getNumber (_cfg >> "mass"), _ammo,
            getNumber (_cfg >> "tracersEvery"), getNumber (_cfg >> "lastRoundsTracer"), getNumber (_cfg >> "initSpeed")
        ];
    };
    toLowerANSI str _parts
};

// (the slash is written as \x2F: a "/" in a pattern starts its flags)
private _separator = "[\s\(\)\[\]\-,:\x2F+|]";
private _word = "[^\s\(\)\[\]\-,:\x2F+|]";
// stem and last capitalised word of a name token; the "/" at the end: no flags, so case matters
private _camel = "^(.+[a-z0-9])([A-Z][A-Z0-9]*[a-z0-9]*)$/";
private _families = [];
{
    private _root = _x;
    private _seqMap = _classSeq getOrDefault [_root, createHashMap];
    private _condition = "getNumber (_x >> 'scope') == 2 && {!isClass (_x >> 'XtdGearInfo')}";
    if (_root == "CfgVehicles") then {_condition = _condition + " && {getNumber (_x >> 'isBackpack') == 1}"};
    private _addonOut = createHashMap;   // addon -> opted out

    // candidates: [class, lower-case parts, config, order]
    private _candidates = [];
    private _byName = createHashMap;     // name parts joined with "_" (as the lookup below builds them) -> candidate index
    {
        private _cls = configName _x;
        private _lc = toLowerANSI _cls;
        if (_lc in _seqMap) then {continue};
        if (isNumber (_x >> "scopeArsenal") && {getNumber (_x >> "scopeArsenal") != 2}) then {continue};
        if (isNumber (_x >> "axr_autoDetect") && {getNumber (_x >> "axr_autoDetect") == 0}) then {continue};
        if (getNumber (_x >> "axr_noGroup") == 1) then {continue};
        private _parts = [];
        {
            private _part = toLowerANSI _x;
            // "ChalkRed": the last capitalised word, when it is a variant word and at least 2 characters stay (HiBlue)
            private _split = if (_part isEqualTo _x) then {[]} else {_x regexFind [_camel]};
            if (_split isNotEqualTo []) then {
                private _stem = ((_split select 0) select 1) select 0;
                private _tail = toLowerANSI (((_split select 0) select 2) select 0);
                if (count _stem >= 2 && {_tail in _tokens}) then {
                    _parts append [toLowerANSI _stem, _tail];
                } else {
                    _parts pushBack _part;
                };
            } else {
                _parts pushBack _part;
            };
        } forEach (_cls splitString "_");
        // ACE adds colours to items of the game: ACE_Chemlight_White beside Chemlight_Green
        if (count _parts > 2 && {(_parts select 0) == "ace"}) then {_parts deleteAt 0};
        _byName set [_parts joinString "_", count _candidates, true];
        _candidates pushBack [_cls, _parts, _x, count _candidates];
    } forEach (_condition configClasses (configFile >> _root));

    // buckets: name with one token position replaced by "*" -> [[candidate index, token], ...]
    private _buckets = createHashMap;
    {
        _x params ["", "_parts", "", "_ci"];
        for "_p" from 1 to (count _parts) - 1 do {
            if ((_parts select _p) in _tokens) then {
                private _pattern = +_parts;
                private _token = _pattern select _p;
                _pattern set [_p, "*"];
                private _key = _pattern joinString "_";
                private _bucket = _buckets getOrDefault [_key, [_p, []], true];
                (_bucket select 1) pushBack [_ci, _token];
                // the variant without the token: same name with that position removed
                if (count (_bucket select 1) == 1) then {
                    _pattern deleteAt _p;
                    private _base = _byName get (_pattern joinString "_");
                    if (!isNil "_base") then {(_bucket select 1) pushBack [_base, ""]};
                };
            };
        };
    } forEach _candidates;

    // split every bucket by identity, keep groups of two or more with distinct tokens
    private _found = [];   // [-size, -position, key, members]
    {
        _y params ["_position", "_members"];
        if (count _members < 2) then {continue};
        private _byIdentity = createHashMap;
        {
            _x params ["_ci", "_token"];
            private _candidate = _candidates select _ci;
            private _cfg = _candidate select 2;
            if (_root == "CfgWeapons" && {!([_cfg] call _validWeapon)}) then {continue};
            private _identity = [_root, _cfg] call _fnc_identity;
            private _group = _byIdentity getOrDefault [_identity, [createHashMap, []], true];
            if !((_group select 0) set [_token, true]) then {(_group select 1) pushBack [_ci, _token]};
        } forEach _members;
        private _pattern = _x;
        {
            private _list = _y select 1;
            if (count _list >= 2) then {_found pushBack [-(count _list), -_position, _pattern + "~" + (hashValue _x), _list]};
        } forEach _byIdentity;
    } forEach _buckets;
    _found sort true;

    private _taken = createHashMap;
    {
        _x params ["", "", "_key", "_list"];
        private _free = _list select {!((_x select 0) in _taken)};
        if (count _free < 2) then {continue};
        _free sort true;   // config order
        private _members = [];
        private _names = [];
        private _out = false;
        {
            _x params ["_ci", "_token"];
            (_candidates select _ci) params ["_cls", "", "_cfg"];
            // an addon can opt all its classes out in its CfgPatches entry
            {
                private _addon = _x;
                private _isOut = _addonOut getOrDefaultCall [_addon, {
                    private _patch = configFile >> "CfgPatches" >> _addon;
                    isNumber (_patch >> "axr_autoDetect") && {getNumber (_patch >> "axr_autoDetect") == 0}
                }, true];
                if (_isOut) exitWith {_out = true};
            } forEach (configSourceAddonList _cfg);
            private _name = getText (_cfg >> "displayName");
            _names pushBack _name;
            private _tokenLabel = [_tokens getOrDefault [_token, _token], _baseLabel] select (_token == "");
            // "1Rnd_Smoke_Grenade_shell" is called "Smoke Round (White)": the colour stands in the name
            if (_token == "" && {_root == "CfgMagazines"}) then {
                private _bracket = _name regexFind ["\(([^()]+)\)\s*$"];
                if (_bracket isNotEqualTo []) then {
                    // only a colour: "PMAG (NAS3)" names the round
                    private _word = ((_bracket select 0) select 1) select 0;
                    if ((toLower _word) in _tokens || {(values _tokens) findIf {_x == _word} != -1}) then {_tokenLabel = _word};
                };
            };
            _members pushBack [_cls, _token, _tokenLabel, _name];
        } forEach _free;
        if (_out) then {continue};
        {_taken set [_x select 0, true]} forEach _free;

        // family name: what the display names have in common at the start, cut back to whole words and
        // closed brackets ("EOTech XPS3 (Schwarz)" / "EOTech XPS3 (Sand)" -> "EOTech XPS3", not "EOTech XPS3 (S")
        forceUnicode 0;
        private _label = _names select 0;
        {
            private _n = (count _label) min (count _x);
            private _i = 0;
            while {_i < _n && {(_label select [_i, 1]) isEqualTo (_x select [_i, 1])}} do {_i = _i + 1};
            _label = _label select [0, _i];
        } forEach _names;
        private _n = count _label;
        private _inWord = false;
        if (_n > 0 && {!((_label select [_n - 1, 1]) regexMatch _separator)}) then {
            {if (count _x > _n && {!((_x select [_n, 1]) regexMatch _separator)}) exitWith {_inWord = true}} forEach _names;
        };
        if (_inWord) then {_label = _label regexReplace [_word + "+$", ""]};
        _label = _label regexReplace [_separator + "+$", ""];
        _label = _label regexReplace ["[\(\[][^\)\]]*$", ""];
        _label = _label regexReplace [_separator + "+$", ""];
        if (count _label < 3) then {_label = _names select 0};
        forceUnicode -1;
        _families pushBack [_root, _root + "/~" + _key, _label, _members];
    } forEach _found;
} forEach ["CfgWeapons", "CfgVehicles", "CfgGlasses", "CfgMagazines"];

uiNamespace setVariable ["axr_auto", _families];
private _classes = 0;
{_classes = _classes + count (_x select 3)} forEach _families;
[0, format ["auto-detection: %1 families with %2 classes, %3 ms (list: [] call axr_fnc_dumpAuto)",
    count _families, _classes, round ((diag_tickTime - _t0) * 1000)]] call _log;
_families
