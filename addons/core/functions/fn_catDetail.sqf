/*
 * axr_fnc_catDetail - the right side of the catalogue: large picture, name (class in the tooltip), author, mod with its logo, right
 * below them the options of the marked item (side "cat" of the option panels, the same classes allowed as in the Arsenal's own
 * panels), its stats, for contents the free space, "Back" and "Select" or - amount +.
 */
private _cat = axr_cat;
if (count _cat == 0) exitWith {};
private _entries = _cat get "entries";
private _mark = _cat get "mark";
private _cls = _cat get "cls";
private _u = _cat get "unit";
private _entry = if (_mark < 0) then {["", "", "", "", "", false, "", "", false, 0]} else {(_cat get "own") getOrDefault [_mark, _entries select _mark]};
_entry params ["", "_name", "_picture", "", "_mod", "", "", "_root"];

private _big = _cat get "big";
private _file = [_picture] call axr_fnc_catPicture;
_big ctrlShow (_file != "" && {_cat get "picH" > 0});
if (_file != "") then {_big ctrlSetText _file};
private _title = _cat get "bigName";
(ctrlPosition _title) params ["", "_ty", "_tw"];
private _lines = [_name, _tw, 5.5 * _u * pixelH, 2] call axr_fnc_catWrap;
_title ctrlSetText (_lines joinString endl);
(_cat get "bigHit") ctrlSetTooltip (([_name, _cls] select {_x != ""}) joinString endl);

private _cfg = switch (_root) do {
    case "": {configNull};
    case "CfgFaces": {
        configFile >> _root >> (((missionNamespace getVariable ["ace_arsenal_faceCache", createHashMap]) getOrDefault [_cls, []]) param [2, "Man_A3"]) >> _cls
    };
    case "CfgUnitInsignia": {
        private _own = [missionConfigFile, campaignConfigFile, configFile] apply {_x >> _root >> _cls};
        _own param [_own findIf {isClass _x}, configNull]
    };
    default {configFile >> _root >> _cls};
};
private _by = getText (_cfg >> "author");
private _y = _ty + round ((6 * count _lines + 1) * _u) * pixelH;   // right below the name
private _lineH = round (5.5 * _u) * pixelH;
private _size = 4.5 * _u * pixelH;
private _author = _cat get "author";
private _modText = _cat get "modText";
private _modLogo = _cat get "modLogo";
(ctrlPosition _author) params ["_ax", "", "_aw"];
_author ctrlSetPosition [_ax, _y, _aw, _lineH];
_author ctrlCommit 0;
_author ctrlSetTextColor [0.6, 0.6, 0.6, 1];
_author ctrlSetText "";
if (_by != "") then {
    _author ctrlSetText (([format [localize "STR_axr_cat_author", _by], _aw, _size, 1] call axr_fnc_catWrap) select 0);
    _y = _y + _lineH;
};
{_x ctrlShow (_mod != "")} forEach [_modText, _modLogo];
if (_mod != "") then {
    private _logo = ((uiNamespace getVariable ["axr_catLogos", axr_emptyMap]) getOrDefault [_entry select 3, ["", ""]]) select 1;
    _modText ctrlSetText (([format [localize "STR_axr_cat_mod", _mod], _aw - round (10 * _u) * pixelW, _size, 1] call axr_fnc_catWrap) select 0);
    _modText ctrlSetPosition [_ax, _y, _aw, _lineH];
    _modText ctrlCommit 0;
    _modLogo ctrlShow (_logo != "");
    if (_logo != "") then {
        _modLogo ctrlSetText _logo;
        _modLogo ctrlSetPosition [_ax + (ctrlTextWidth _modText) + round _u * pixelW, _y + round (-0.15 * _u) * pixelH, round (7 * _u) * pixelW, round (7 * _u) * pixelH];   // its middle on the middle of the letters
        _modLogo ctrlCommit 0;
    };
    _y = _y + _lineH;
};
// options and stats begin right below
private _room = _cat get "statRoom";
private _bottom = _cat get "statBottom";
_y = _y + round (1.5 * _u) * pixelH;
_room set [1, _y];
_room set [3, _bottom - _y];

// ----- options: record and allowed classes as in axr_fnc_leftSync / axr_fnc_rightSync -----
private _ars = axr_ars;
private _show = [];
private _isVeh = (_cat get "side") == "veh";
if (_isVeh && {_cls != ""}) then {
    private _rec = [_cls] call axr_veh_fnc_versions;
    if (_rec isEqualTo createHashMap) exitWith {};
    private _members = _rec get "members";
    _show = ["cat", _rec, _cls, [2, createHashMapFromArray (_members apply {[_x, true]}), _members], _rec get "key"];
};
if (_cls != "" && {!_isVeh}) then {
    if ((_cat get "side") == "left") then {
        private _tab = _ars get ("tab" + str ((_cat get "panels") select 0));
        if (isNil "_tab" || {!axr_enableArsenal}) exitWith {};
        _tab params ["_tabRoot", "_cur", "_source", "_cfgTab", "", "", "_allowed", "_full"];
        private _m = [_tabRoot, if (_cur in [0, 1, 2, 9]) then {_cls call ace_arsenal_fnc_baseWeapon} else {_cls}] call axr_fnc_modelOf;
        if (isNil "_m") exitWith {};
        private _rec = _m select 0;
        _show = ["cat", _rec, _cls, [1, _cfgTab, _source, _allowed getOrDefault [_rec get "key", []], _full], format ["left|%1|%2", _cur, _ars getOrDefault ["fgen", 0]]];
    } else {
        private _st = _ars get "right";
        if ((_st get "mode") == "") exitWith {};
        private _m = [_st getOrDefault ["root", "CfgWeapons"], _cls] call axr_fnc_modelOf;
        if (isNil "_m") exitWith {};
        private _allowed = (_st getOrDefault ["attAllowed", createHashMap]) get ((_m select 0) get "key");
        if (isNil "_allowed" || {count (_allowed select 1) < 2}) exitWith {};
        _show = ["cat", _m select 0, _cls, [2, _allowed select 0, _allowed select 1], format ["%1|%2", _st get "mode", _st get "gen"]];
    };
};
if (_show isNotEqualTo [] && {((_show select 1) get "options") isEqualTo []}) then {_show = []};
// the options first with all of the room, that tells their height; the stats get what they leave
private _st = _ars get "cat";
_st set ["orig", +_room];
private _high = 0;
if (_show isEqualTo []) then {["cat"] call axr_fnc_uiShow} else {
    _show call axr_fnc_uiShow;
    ["cat"] call axr_fnc_uiLayout;
    _high = (_st getOrDefault ["height", 0]) * pixelH * pixelGridNoUIScale * 0.25;
};
if ([_cfg, _high] call axr_fnc_catStats) then {["cat"] call axr_fnc_uiLayout};

// ----- buttons -----
private _buttons = _cat get "buttons";
if (_cat get "cargo") then {
    _buttons params ["_minus", "_number", "_plus"];
    private _at = _entries findIf {(_x select 0) == _cls};
    private _amount = if (_at < 0) then {0} else {(_entries select _at) select 9};
    _number ctrlSetText (["", str _amount] select (_mark >= 0));
    _minus ctrlEnable (_mark >= 0 && {_amount > 0});
    // as ACE's own +: off without space and for what is carried but not offered by this Arsenal
    _plus ctrlEnable (_mark >= 0 && {_cls in ace_arsenal_virtualItemsFlat} && {!((_entries select ([_at, _mark] select (_at < 0))) select 8)});
} else {
    // what is worn already says so
    private _worn = _cat get "wornCls";
    private _on = _mark >= 0 && {!isNil "_worn"} && {_cls == _worn};
    (_buttons select 0) ctrlSetText localize (["STR_axr_cat_select", ["STR_axr_cat_worn", "STR_axr_veh_cat_chosen"] select _isVeh] select _on);
    (_buttons select 0) ctrlEnable (_mark >= 0 && {!_on});
};
[] call axr_fnc_catState;
