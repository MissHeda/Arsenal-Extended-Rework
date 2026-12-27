// Phase loadmiss: loadouts with parts that do not exist here or that the Arsenal does not offer (Mia 2026-12-26). They load as in
// ACE: the missing parts go, the rest is put on, ACE says so. Runs without the mod too (-NoAxr): the lines "LM key hash" must be the same.
private _axr = isClass (configFile >> "CfgPatches" >> "axr_core");
private _oldSaved = profileNamespace getVariable ["ace_arsenal_saved_loadouts", []];
private _oldCats = profileNamespace getVariable ["axr_loadouts", nil];
axrtest_loaded = [];
["ace_arsenal_onLoadoutLoad", {axrtest_loaded pushBack (_this select 1)}] call CBA_fnc_addEventHandler;
private _cfgCtrl = configFile >> "ace_arsenal_loadoutsDisplay" >> "controls" >> "centerBox" >> "controls";
private _dbl = getText (_cfgCtrl >> "contentPanel" >> "onLBDblClick");
private _btn = "";
{if (getNumber (_x >> "idc") == 305) then {_btn = getText (_x >> "onButtonClick")}} forEach (configProperties [configFile >> "ace_arsenal_loadoutsDisplay" >> "controls", "isClass _x"] + configProperties [_cfgCtrl, "isClass _x"]
    + configProperties [configFile >> "ace_arsenal_loadoutsDisplay" >> "controls" >> "buttonBar" >> "controls", "isClass _x"]);
[_dbl != "", "ACE's double click is still in the config", _dbl] call axrtest_check;
[_btn != "", "ACE's button too", _btn] call axrtest_check;
private _fnc_dress = {
    removeAllWeapons player; removeAllItems player; removeAllAssignedItems player;
    removeUniform player; removeVest player; removeBackpack player; removeHeadgear player; removeGoggles player;
    player forceAddUniform "U_B_CombatUniform_mcam"; player addVest "V_PlateCarrier1_rgr"; player addBackpack "B_AssaultPack_mcamo";
    player addHeadgear "H_HelmetB"; player addWeapon "arifle_MX_F"; player addPrimaryWeaponItem "optic_Aco"; player addPrimaryWeaponItem "30Rnd_65x39_caseless_mag";
    player addWeapon "hgun_P07_F";
    {player addItemToUniform _x} forEach ["FirstAidKit", "SmokeShell"];
    {player addItemToVest _x} forEach ["30Rnd_65x39_caseless_mag", "HandGrenade"];
    {player addItemToBackpack _x} forEach ["FirstAidKit", "SmokeShellGreen", "30Rnd_65x39_caseless_mag"];
};
call _fnc_dress;
private _base = player call CBA_fnc_getLoadout;
// what is put in, seen from the loadout: [name, [path, class that does not exist, class the box does not offer] ...]
private _parts = [
    ["uniform", [3, 0], "U_B_CombatUniform_mcam_tshirt"], ["vest", [4, 0], "V_TacVest_oli"], ["backpack", [5, 0], "B_Kitbag_cbr"], ["helmet", [6], "H_Cap_red"],
    ["weapon", [0, 0], "arifle_Katiba_F"], ["optic", [0, 3], "optic_Hamr"], ["magazine", [0, 4, 0], "30Rnd_65x39_caseless_green"], ["item in the backpack", [5, 1, 0, 0], "Medikit"]
];
private _fnc_put = {   // class at a path of nested arrays
    params ["_in", "_path", "_class"];
    for "_i" from 0 to count _path - 2 do {_in = _in select (_path select _i)};
    _in set [_path select -1, _class];
};
private _made = [["whole", +_base]];
{
    private _red = _x;
    private _all = +_base;
    {
        _x params ["_name", "_path", "_grey"];
        private _class = [_grey, format ["axrtest_gone_%1", _forEachIndex]] select _red;
        private _one = +_base;
        {[_x select 0, _path, _class] call _fnc_put} forEach [_one, _all];
        _made pushBack [format ["%1 %2", ["grey", "red"] select _red, _name], _one];
    } forEach _parts;
    if (_red) then {
        {
            private _one = +_base;
            (_one select 1) set ["ace_arsenal_" + _x, "axrtest_gone"];
            (_all select 1) set ["ace_arsenal_" + _x, "axrtest_gone"];
            _made pushBack ["red " + _x, _one];
        } forEach ["face", "voice", "insignia"];
    };
    _made pushBack [["grey everything", "red everything"] select _red, _all];
} forEach [true, false];
private _names = _made apply {_x select 0};
private _offers = ["U_B_CombatUniform_mcam", "V_PlateCarrier1_rgr", "B_AssaultPack_mcamo", "H_HelmetB", "arifle_MX_F", "optic_Aco", "hgun_P07_F", "30Rnd_65x39_caseless_mag", "FirstAidKit", "SmokeShell", "SmokeShellGreen", "HandGrenade"];
private _box = "Box_NATO_Ammo_F" createVehicle (getPosATL player vectorAdd [3, 0, 0]);
[_box, _offers] call ace_arsenal_fnc_initBox;
private _d = displayNull;
private _o = displayNull;
private _list = controlNull;
private _aceMission = missionName == "Arsenal";   // there the Arsenal is open already, and closing it ends the mission
private _fnc_screen = {
    params ["_limited"];
    if (!_aceMission) then {call axrtest_close};
    call _fnc_dress;
    if (_aceMission) then {isNil {[true] call ace_arsenal_fnc_refresh}} else {if (_limited) then {[_box, player] call ace_arsenal_fnc_openBox} else {[player, player, true] call ace_arsenal_fnc_openBox}};
    private _t0 = diag_tickTime;
    waitUntil {!isNull (call axrtest_display) || {diag_tickTime - _t0 > 90}};
    sleep 2;
    _d = call axrtest_display;
    createDialog "ace_arsenal_loadoutsDisplay";
    sleep 1.2;
    _o = findDisplay 1127002;
    _list = _o displayCtrl 302;
};
private _fnc_row = {
    private _r = -1;
    for "_i" from 0 to ((lnbSize _list) select 0) - 1 do {if ((_list lnbText [_i, 1]) == _this) exitWith {_r = _i}};
    _r
};
// loads one from other clothes, says what came of it
private _fnc_load = {
    params ["_name", "_how", ["_dress", true]];
    if (_dress) then {isNil {
        player setUnitLoadout [[], [], [], ["U_C_Poloshirt_blue", []], [], [], "H_Cap_blk", "", [], ["", "", "", "", "", ""]];
        [true] call ace_arsenal_fnc_refresh;
    }};
    axrtest_loaded = [];
    private _row = _name call _fnc_row;
    if (_row < 0) exitWith {["no row"]};
    _list lnbSetCurSelRow _row;
    isNil {
        [_list, _row] call compile getText (_cfgCtrl >> "contentPanel" >> "onLBSelChanged");
        if (_axr) then {[] call axr_fnc_loSync};
    };
    sleep 0.05;
    private _on = ctrlEnabled (_o displayCtrl 305);
    if (_how == "double") then {isNil {[_list, _row] call compile _dbl}} else {isNil {[_o displayCtrl 305] call compile _btn}};
    sleep 0.1;
    private _said = (allControls _d) findIf {_name in ctrlText _x} >= 0;
    [_on, _said, axrtest_loaded isEqualTo [_name], getUnitLoadout player]
};
profileNamespace setVariable ["ace_arsenal_saved_loadouts", +_made];
private _results = createHashMap;
{
    private _ours = _x;   // our screen, ACE's own
    if (_axr) then {axr_enableLoadouts = _ours};
    {
        private _limited = _x;
        profileNamespace setVariable ["axr_loadouts", [1, ["Cat"], _names apply {[_x, "Cat"]}]];
        [_limited] call _fnc_screen;
        private _saved = str ((profileNamespace getVariable "ace_arsenal_saved_loadouts") apply {[_x select 0, _x select 1 select 0, str (_x select 1 select 1)]});
        private _ways = [["mine double", 402, "*", "", "double"], ["mine button", 402, "*", "", "button"], ["default double", 404, "*", "", "double"], ["shared double", 406, "*", "", "double"]];
        if (_ours && _axr) then {_ways append [["category double", 402, "Cat", "", "double"], ["search double", 402, "*", "e", "double"]]};
        {
            _x params ["_way", "_tab", "_view", "_text", "_how"];
            if (_tab == 404) then {ace_arsenal_defaultLoadoutsList = +_made};
            if (_tab == 406) then {
                {ace_arsenal_sharedLoadoutsNamespace setVariable [name player + (_x select 0), [name player, _x select 0, +(_x select 1)]]} forEach _made;
                ace_arsenal_sharedLoadoutsNamespace setVariable ["ace_arsenal_sharedLoadoutsVars", _made apply {name player + (_x select 0)}];
            };
            (_o displayCtrl _tab) ctrlEnable true;
            isNil {[_o, _o displayCtrl _tab] call ace_arsenal_fnc_loadoutsChangeTab};
            sleep 0.5;
            if (_view != "*") then {axr_lo set ["view", _view]; isNil {[] call axr_fnc_loCats; [] call axr_fnc_loFill}; sleep 0.5};
            if (_text != "") then {(_o displayCtrl 309) ctrlSetText _text; isNil {[_o, _o displayCtrl 309] call ace_arsenal_fnc_handleLoadoutsSearchbar}; sleep 0.5};
            private _bad = [];
            private _differ = [];
            {
                private _r = [_x, _how] call _fnc_load;
                private _key = format ["%1|%2|%3", _limited, _tab, _x];
                if !(_r param [0, false] isEqualTo true && {_r param [1, false]} && {_r param [2, false]}) then {_bad pushBack [_x, _r select [0, 3]]};
                if (_ours) then {
                    if (_key in _results && {(_results get _key) isNotEqualTo (_r select -1)}) then {_differ pushBack _x};
                    _results set [_key, _r select -1];
                    if (_how == "double" && {_view == "*"} && {_text == ""}) then {format ["LM %1 %2", _key, hashValue (_r select -1)] call axrtest_log};
                } else {
                    if ((_results getOrDefault [_key, []]) isNotEqualTo (_r select -1)) then {_differ pushBack _x};
                };
            } forEach (if (_tab == 406) then {_names select {(_x select [0, 4]) != "red "}} else {_names});   // ACE puts shared ones on unchecked: the game stops with a message box for classes that do not exist, without the mod too
            private _head = format ["%1, %2, %3: ", ["ACE's screen", "our screen"] select _ours, ["full", "limited"] select _limited, _way];
            [_bad isEqualTo [], _head + "every loadout loads, ACE says so", str _bad] call axrtest_check;
            [_differ isEqualTo [], _head + "the same comes of it", str _differ] call axrtest_check;
            if (_text != "") then {(_o displayCtrl 309) ctrlSetText ""; isNil {[_o, _o displayCtrl 309] call ace_arsenal_fnc_handleLoadoutsSearchbar}};
        } forEach _ways;
        private _now = str ((profileNamespace getVariable "ace_arsenal_saved_loadouts") apply {[_x select 0, _x select 1 select 0, str (_x select 1 select 1)]});
        [_now isEqualTo _saved, "the saved loadouts stay as they were"] call axrtest_check;
        if (_ours && {!_limited}) then {"90_lm_red" call axrtest_shot};
        if (_ours && {_limited}) then {"91_lm_grey" call axrtest_shot};
        _o closeDisplay 2;
        sleep 0.8;
        // load, close: the Arsenal fills its lists again, what was loaded has to stay on
        private _lost = [];
        {
            createDialog "ace_arsenal_loadoutsDisplay";
            sleep 0.7;
            _o = findDisplay 1127002;
            _list = _o displayCtrl 302;
            private _r = [_x, "double"] call _fnc_load;
            _o closeDisplay 2;
            sleep 0.7;
            private _worn = getUnitLoadout player;
            format ["LM closed|%1|%2 %3", _limited, _x, hashValue _worn] call axrtest_log;
            if (_worn isNotEqualTo (_r select -1)) then {
                private _was = _r select -1;
                _lost pushBack [_x, (_worn apply {str _x}) select {!(_x in (_was apply {str _x}))}];
            };
        } forEach _names;
        [_lost isEqualTo [], format ["%1, %2: it stays on after the screen closed", _ours, _limited], str _lost] call axrtest_check;
    } forEach ([[false, true], [false]] select _aceMission);
} forEach ([[[true], [true, false]] select _axr, []] select (count _oldSaved > 0));
// loadouts of a real profile, when the runner put one there
if (count _oldSaved > 0) then {
    profileNamespace setVariable ["ace_arsenal_saved_loadouts", _oldSaved];
    if (!isNil "_oldCats") then {profileNamespace setVariable ["axr_loadouts", _oldCats]};
    private _real = createHashMap;
    {
        private _ours = _x;
        if (_axr) then {axr_enableLoadouts = _ours};
        [false] call _fnc_screen;
        sleep 2;
        private _n = 0; private _bad = []; private _differ = []; private _gaps = 0;
        {
            _x params ["_name"];
            private _info = _list getVariable (_name + "402");
            if (isNil "_info") then {_bad pushBack [_forEachIndex, "not checked by ACE"]; continue};
            private _r = [_name, "double"] call _fnc_load;
            _n = _n + 1;
            if ((_info select 1) isNotEqualTo [] || {(_info select 2) isNotEqualTo []}) then {_gaps = _gaps + 1};
            if !(_r param [0, false] isEqualTo true && {_r param [2, false]}) then {_bad pushBack [_forEachIndex, _r select [0, 3], count (_x select 1), (_info select [1, 3]) apply {count _x}]};
            if (_ours && {_forEachIndex < 6}) then {   // what was missing, what is worn now
                format ["REAL %1 missing %2 not offered %3", _forEachIndex, _info select 1, _info select 2] call axrtest_log;
                format ["REAL %1 worn %2", _forEachIndex, [primaryWeapon player, handgunWeapon player, secondaryWeapon player, uniform player, vest player, backpack player, headgear player, goggles player]] call axrtest_log;
            };
            if (_ours) then {_real set [_forEachIndex, _r select -1]; format ["LM real|%1 %2", _forEachIndex, hashValue (_r select -1)] call axrtest_log}
            else {if ((_real get _forEachIndex) isNotEqualTo (_r select -1)) then {
                private _was = (_real get _forEachIndex) apply {str _x};
                _differ pushBack [_forEachIndex, ((_r select -1) apply {str _x}) select {!(_x in _was)}, _was select {!(_x in ((_r select -1) apply {str _x}))}];
            }};
        } forEach _oldSaved;
        format ["real loadouts %1, with gaps %2, rows %3", _n, _gaps, lnbSize _list] call axrtest_log;
        [_bad isEqualTo [], "real loadouts load, our screen: " + str _ours, str _bad] call axrtest_check;
        [_differ isEqualTo [], "the same comes of them", str _differ] call axrtest_check;
        _o closeDisplay 2;
        sleep 0.8;
        private _lost = [];
        {
            _x params ["_name"];
            if (_forEachIndex > 15) then {continue};
            createDialog "ace_arsenal_loadoutsDisplay";
            sleep 1.5;
            _o = findDisplay 1127002;
            _list = _o displayCtrl 302;
            private _r = [_name, "double"] call _fnc_load;
            _o closeDisplay 2;
            sleep 0.8;
            format ["LM realclosed|%1 %2", _forEachIndex, hashValue getUnitLoadout player] call axrtest_log;
            if ((getUnitLoadout player) isNotEqualTo (_r select -1)) then {
                private _was = (_r select -1) apply {str _x};
                _lost pushBack [_forEachIndex, ((getUnitLoadout player) apply {str _x}) select {!(_x in _was)}];
            };
        } forEach _oldSaved;
        [_lost isEqualTo [], format ["%1: real ones stay on after the screen closed", _ours], str _lost] call axrtest_check;
    } forEach [true, false];
};
if (!_aceMission) then {call axrtest_close};
if (_axr) then {axr_enableLoadouts = true};
profileNamespace setVariable ["ace_arsenal_saved_loadouts", _oldSaved];
profileNamespace setVariable ["axr_loadouts", if (isNil "_oldCats") then {nil} else {_oldCats}];
