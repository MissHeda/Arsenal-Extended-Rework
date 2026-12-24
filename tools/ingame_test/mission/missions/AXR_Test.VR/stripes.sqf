// Phase stripes: values that cannot be picked are dark and striped (Mia 2026-12-24). BWSK Gear: cap, headset around the neck
removeHeadgear player;
player addHeadgear "bwsk_Cap_Fleck";
profileNamespace setVariable ["axr_layout", [1, [], [false, false], [-1, -1], [-1, -1]]];
axr_showStripes = true;
call axrtest_open;
private _d = call axrtest_display;
private _fnc_tab = {
    params ["_idc"];
    private _code = "";
    private _walk = {
        params ["_cfg"];
        {
            if (getNumber (_x >> "idc") == _idc && {isText (_x >> "onButtonClick")}) exitWith {_code = getText (_x >> "onButtonClick")};
            if (isClass (_x >> "controls")) then {[_x >> "controls"] call _walk};
            if (_code != "") exitWith {};
        } forEach ("true" configClasses _cfg);
    };
    [configFile >> "ace_arsenal_display" >> "controls"] call _walk;
    private _ctrl = _d displayCtrl _idc;
    isNil {[_ctrl] call compile _code};
    sleep 1;
};
[2008] call _fnc_tab;
private _fnc_cells = {((axr_ars get "left") getOrDefault ["cells", []]) select {!isNull (_x select 6)}};
// blocked: no class for it (state 1). Striped exactly then, as large as the value, never on the chosen one
private _fnc_check = {
    params ["_name"];
    private _bad = [];
    private _blocked = 0;
    {
        _x params ["", "", "_oi", "", "_value", "_check", "_button"];
        (_button getVariable ["axr_stripes", []]) params [["_group", controlNull], ["_picture", controlNull]];
        private _is = (_button getVariable ["axr_state", 0]) == 1 && {!cbChecked _check};
        if (_is) then {_blocked = _blocked + 1};
        private _want = [[0, 0, 0, 0], ctrlPosition _button] select (_is && axr_showStripes);
        private _have = ctrlPosition _group;
        private _off = 0;
        {_off = _off max abs (_x - (_have select _forEachIndex))} forEach _want;
        if (isNull _group || {_off > 0.0001} || {(ctrlText _picture != "") isNotEqualTo (_is && axr_showStripes)}) then {_bad pushBack [_oi, _value, _is, _have]};
    } forEach call _fnc_cells;
    [_bad isEqualTo [], format ["stripes exactly on blocked values: %1 (%2 blocked)", _name, _blocked], str _bad] call axrtest_check;
    _blocked
};
private _fnc_click = {
    params ["_option", "_value"];
    private _opts = (axr_ars get "left") get "options";
    private _i = (call _fnc_cells) findIf {(_x select 4) == _value && {((_opts select (_x select 2)) select 0) == _option}};
    if (_i < 0) exitWith {[false, format ["value %1 of %2 found", _value, _option], str ((call _fnc_cells) apply {[_x select 2, _x select 4]})] call axrtest_check};
    [((call _fnc_cells) select _i) select 6] call axr_fnc_uiClick;
    sleep 0.6;
};
private _n = ["cap without headset"] call _fnc_check;
[_n > 0, "the cap has a blocked value", str _n] call axrtest_check;
"80_st_cap" call axrtest_shot;
axr_stripePicture = "\axr_core\ui\stripes_back_ca.paa";
["left"] call axr_fnc_uiRefresh;
"81_st_cap_back" call axrtest_shot;
axr_stripePicture = nil;
["left"] call axr_fnc_uiRefresh;
["peltors", "yes"] call _fnc_click;
private _n1 = ["with headset"] call _fnc_check;
[_n1 < _n, "picking the headset frees the value at once", str [_n, _n1]] call axrtest_check;
"82_st_cap_free" call axrtest_shot;
["peltors", "no"] call _fnc_click;
[(["headset off again"] call _fnc_check) == _n, "and blocks it again"] call axrtest_check;
axr_showStripes = false;
sleep 0.4;
["switched off"] call _fnc_check;
"83_st_off" call axrtest_shot;
axr_showStripes = true;
sleep 0.4;
["switched on"] call _fnc_check;
// every kind of ground: the helmet's values, all but the chosen one blocked by hand
private _fnc_force = {
    {
        _x params ["", "", "", "", "", "_check", "_button"];
        private _s = !cbChecked _check;
        [_button, _s] call axr_fnc_uiStripes;
        private _t = _button getVariable ["axr_text", controlNull];
        if (_s && {_t getVariable ["axr_light", false]}) then {_t ctrlSetTextColor [1, 1, 1, 0.85]; _t ctrlSetShadow 2};
    } forEach call _fnc_cells;
};
call axrtest_close;
{
    _x params ["_name", "_class", "_tab"];
    if (!isClass (configFile >> "CfgWeapons" >> _class)) then {continue};
    if (_tab == 2008) then {player addHeadgear _class} else {player addWeapon _class};
    call axrtest_open;
    _d = call axrtest_display;
    [_tab] call _fnc_tab;
    call _fnc_force;
    [((call _fnc_cells) findIf {cbChecked (_x select 5) && {((ctrlPosition ((_x select 6) getVariable "axr_stripes" select 0)) select 2) > 0}}) == -1, format ["no stripes on the chosen value, %1", _name]] call axrtest_check;
    (format ["84_st_%1", _name]) call axrtest_shot;
    if (_name == "helmet") then {
        axr_stripePicture = "\axr_core\ui\stripes_back_ca.paa";
        call _fnc_force;
        "85_st_helmet_back" call axrtest_shot;
        axr_stripePicture = nil;
        // snow: a white value under the stripes
        private _snow = (call _fnc_cells) findIf {(ctrlText (_x select 6)) == "Desert"};
        if (_snow >= 0) then {(((call _fnc_cells) select _snow) select 6 getVariable "axr_pic") ctrlSetText "#(argb,8,8,3)color(1,1,1,1)"};
        "87_st_snow" call axrtest_shot;
        {
            axr_imageScale = _x;
            sleep 0.6;
            call _fnc_force;
            (format ["86_st_size_%1", _x * 10]) call axrtest_shot;
        } forEach [0.7, 2];
        axr_imageScale = 1.2;
        sleep 0.6;
        // folded and opened again: no stripes left standing
        ["left"] call axr_fnc_uiRefresh;
        call axr_fnc_layoutApply;
        ["after a new layout"] call _fnc_check;
        // a hundred striped values more in one panel
        private _group = (axr_ars get "left") get "group";
        private _fps = {private _f = diag_frameNo; private _t = diag_tickTime; sleep 3; (diag_frameNo - _f) / (diag_tickTime - _t)};
        private _before = call _fps;
        private _made = [];
        private _t0 = diag_tickTime;
        isNil {
            for "_i" from 0 to 99 do {
                private _g = _d ctrlCreate ["axr_ui_stripesGroup", -1, _group];
                private _p = _d ctrlCreate ["axr_ui_stripes", -1, _g];
                private _b = _d ctrlCreate ["axr_ui_button", -1, _group];
                _b ctrlSetPosition [(_i % 20) * 0.012, (floor (_i / 20)) * 0.03, 0.09, 0.08];
                _b ctrlCommit 0;
                _b setVariable ["axr_stripes", [_g, _p]];
                [_b, true] call axr_fnc_uiStripes;
                _made append [_g, _b];
            };
        };
        private _ms = 1000 * (diag_tickTime - _t0);
        private _after = call _fps;
        [_ms < 30 && {_after > 0.85 * _before}, "100 striped values: built and drawn without a hitch", format ["%1 ms, fps %2 -> %3", _ms, _before, _after]] call axrtest_check;
        {ctrlDelete _x} forEach _made;
    };
    call axrtest_close;
} forEach [["helmet", "H_HelmetB", 2008], ["weapon", "bwsk_mcc_HK416A8_556_11_BLK_HK", 2002]];
profileNamespace setVariable ["axr_layout", nil];
