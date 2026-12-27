// Unattended test of Arsenal Extended Rework in the ACE Arsenal (tools\ingame_test\run_test.ps1).
// Lines for the runner go to the RPT and start with AXRTEST:
//   PASS / FAIL <name> <detail>   one check
//   SKIPPED <name>                a check that found nothing to work with
//   SHOT <name>                   the runner saves a picture of the window
//   FRONT / BACK                  the runner brings the window to the front for real mouse input / gives it back
//   INPUT <op> <dx> <dy>          the runner presses the real left mouse button where the game's cursor is:
//                                 CLICK, DBL (two clicks 90 ms apart), DRAG (hold, move dx/dy pixels, let go)
//   DONE                          the run is over
// Phase (uiNamespace axrtest_phase, set by -init): "main" (first start: everything, saves a layout),
// "reopen" (second start on the same profile: the saved layout is back, broken stored values, the BWSK
// attachments), "shape" (other resolution / interface size: the lists stay on the screen).
if (isServer && {isMultiplayer}) then {   // phase mp: a box every client sees
    axrtest_box = "Box_NATO_Ammo_F" createVehicle [4099, 4096, 0];
    [axrtest_box, ["U_B_CombatUniform_mcam", "U_B_CombatUniform_mcam_tshirt", "V_PlateCarrier1_rgr", "arifle_MX_F", "optic_Aco", "30Rnd_65x39_caseless_mag", "FirstAidKit"], true] call ace_arsenal_fnc_initBox;
    publicVariable "axrtest_box";
    diag_log text format ["AXRTEST server ready, axr_active %1, index built %2", missionNamespace getVariable ["axr_active", "-"], !isNil {uiNamespace getVariable "axr_index"}];
};
if (!hasInterface) exitWith {};

axrtest_pass = 0;
axrtest_fail = 0;
axrtest_check = {
    params ["_ok", "_name", ["_detail", ""]];
    if (_ok) then {axrtest_pass = axrtest_pass + 1} else {axrtest_fail = axrtest_fail + 1};
    diag_log text format ["AXRTEST %1 %2 %3", ["FAIL", "PASS"] select _ok, _name, _detail];
};
// an optic for the test rifle that has options: BWSK Weapons 1.6.0 (2026-12-23) removed bwsk_ZO4x30I_Black
axrtest_optic = {
    private _rifle = ["bwsk_mcc_HK416A8_556_11_BLK_HK", "arifle_MX_F"] select {isClass (configFile >> "CfgWeapons" >> _x)} select 0;
    private _all = (compatibleItems _rifle) select {
        private _cfg = configFile >> "CfgWeapons" >> _x;
        getNumber (_cfg >> "ItemInfo" >> "type") == 201 && {getNumber (_cfg >> "scope") == 2} && {
            private _m = ["CfgWeapons", _x, false] call axr_fnc_modelOf;
            !isNil "_m" && {((_m select 0) get "options") isNotEqualTo []}
        }
    };
    if ("bwsk_ZO4x30I_Black" in _all) exitWith {"bwsk_ZO4x30I_Black"};
    _all sort true;
    _all param [0, "optic_Aco"]
};
axrtest_skip = {diag_log text format ["AXRTEST SKIPPED %1", _this]};   // a check that could not run here
axrtest_log = {diag_log text format ["AXRTEST %1", _this]};
axrtest_shot = {
    sleep 0.8;
    diag_log text format ["AXRTEST SHOT %1", _this];
    sleep (missionNamespace getVariable ["axrtest_shotWait", 1.7]);   // the picture is taken from outside, a little later
};
axrtest_display = {
    private _d = uiNamespace getVariable ["ace_arsenal_display", displayNull];
    if (isNull _d) then {_d = findDisplay 1127001};
    _d
};
axrtest_open = {
    private _t0 = diag_tickTime;
    [player, player, true] call ace_arsenal_fnc_openBox;
    waitUntil {!isNull (call axrtest_display) || {diag_tickTime - _t0 > 90}};
    if (isClass (configFile >> "CfgPatches" >> "axr_core")) then {
        waitUntil {!isNil "axr_ars" && {!isNull (axr_ars getOrDefault ["display", displayNull])} || {diag_tickTime - _t0 > 90}};
    };
    sleep 2;
    format ["arsenal open after %1 s", (diag_tickTime - _t0) toFixed 1] call axrtest_log;
    !isNull (call axrtest_display)
};
axrtest_close = {
    private _d = call axrtest_display;
    if (!isNull _d) then {
        _d closeDisplay 2;
        private _t0 = diag_tickTime;
        waitUntil {isNull (call axrtest_display) || {diag_tickTime - _t0 > 20}};
    };
    sleep 1;
};
// a click on a tab: runs the code of its onButtonClick (ctrlActivate does not reach ACE's tabs reliably)
axrtest_tab = {
    private _idc = _this;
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
    private _ctrl = (call axrtest_display) displayCtrl _idc;
    isNil {[_ctrl] call compile _code};
};
axrtest_default = [1, [], [false, false], [-1, -1], [-1, -1]];

// presses of the real left mouse button, counted every frame (the runner's clicks last about 100 ms)
axrtest_downs = 0;
axrtest_wasDown = false;
addMissionEventHandler ["EachFrame", {
    private _down = (inputMouse 0) > 0;
    if (_down && {!axrtest_wasDown}) then {axrtest_downs = axrtest_downs + 1};
    axrtest_wasDown = _down;
}];
// The user works or plays beside the test: keys and mouse of theirs reached a test Arma in the background (2026-12-22).
// No phase needs real input, so it is switched off, again every second in case a script switches it on. What still
// arrives is counted, without saying which key. axrtest_input / axrtest_toFrontReal would need axrtest_block = false.
axrtest_block = true;
axrtest_foreign = 0;
0 spawn {
    while {true} do {
        if (axrtest_block) then {disableUserInput true};
        {
            if (!isNull _x && {isNil {_x getVariable "axrtest_seen"}}) then {
                private _disp = _x;
                _disp setVariable ["axrtest_seen", true];
                {
                    _disp displayAddEventHandler [_x, {
                        axrtest_foreign = axrtest_foreign + 1;
                        format ["foreign input %1", axrtest_foreign] call axrtest_log;
                        false
                    }];
                } forEach ["KeyDown", "MouseButtonDown"];
            };
        } forEach [findDisplay 46, call axrtest_display];
        uiSleep 1;
    };
};
axrtest_front = false;
// no real input at all (Mia 2026-12-19: scripts in the background, never take over the mouse): the UI is driven
// through its handlers (axrtest_click); what only a real pointer shows is listed in the README
axrtest_toFront = {
    axrtest_front = false;
    "no real input: clicks and drags are scripted through the handlers" call axrtest_log;
    false
};
axrtest_toFrontReal = {
    "FRONT" call axrtest_log;
    private _t0 = diag_tickTime;
    waitUntil {isGameFocused || {diag_tickTime - _t0 > 200}};
    axrtest_front = isGameFocused;
    sleep 1;
    [axrtest_front, "input: the game window has the focus for real mouse input",
        ["", "(runner did not bring it to the front: somebody is using the PC, or Windows refused)"] select !axrtest_front] call axrtest_check;
    axrtest_front
};
axrtest_back = {};
// [cursor x, y], op, dx, dy (pixels) -> true when the presses arrived
axrtest_input = {
    params ["_pos", "_op", ["_dx", 0], ["_dy", 0]];
    // never used by the phases any more (no real input); kept for a run Mia asks for by hand
    if (!axrtest_front) exitWith {false};
    setMousePosition _pos;
    sleep 0.4;
    private _want = axrtest_downs + ([1, 2] select (_op == "DBL"));
    format ["INPUT %1 %2 %3", _op, _dx, _dy] call axrtest_log;
    private _t0 = diag_tickTime;
    private _drags = [];
    waitUntil {
        private _dr = axr_ars getOrDefault ["drag", []];
        if (_dr isNotEqualTo [] && {_drags isEqualTo []}) then {_drags = +_dr};
        (axrtest_downs >= _want && {(inputMouse 0) == 0}) || {diag_tickTime - _t0 > 20}
    };
    sleep 0.8;
    format ["input %1 at %2: presses %3 of %4, button now %5, focused %6, drag seen %7, cursor now %8", _op, _pos, axrtest_downs, _want,
        inputMouse 0, isGameFocused, _drags, getMousePosition] call axrtest_log;
    axrtest_downs >= _want
};
// a real click on a control (ctrlActivate does not run handlers added with ctrlAddEventHandler)
// a click without the mouse: what the control's ButtonClick handler runs (ctrlActivate does not run handlers added
// with ctrlAddEventHandler); fold buttons, the gear button
axrtest_click = {
    private _c = _this;
    switch (true) do {
        case (isNull _c): {false};
        case (!isNil {_c getVariable "axr_fold"}): {isNil {[_c] call axr_fnc_uiFold}; true};
        case (_c isEqualTo (axr_ars getOrDefault ["gear", controlNull])): {isNil {call axr_fnc_setOpen}; true};
        default {ctrlActivate _c; true};
    }
};
// what is still shown in a side's option panel (after a fold): idc, class, text, position
axrtest_shown = {
    private _group = (axr_ars get _this) get "group";
    private _shown = (allControls _group) select {ctrlShown _x};
    format ["shown in %1 panel: %2", _this, _shown apply {[ctrlIDC _x, ctrlClassName _x, ctrlText _x, ctrlPosition _x]}] call axrtest_log;
};
axrtest_center = {
    ctrlPosition _this params ["_x", "_y", "_w", "_h"];
    private _parent = ctrlParentControlsGroup _this;
    if (!isNull _parent) then {
        ctrlPosition _parent params ["_px", "_py"];
        _x = _x + _px;
        _y = _y + _py;
    };
    [_x + _w / 2, _y + _h / 2]
};

// a weapon whose built-in attachments all exist (BWSK rifles without BWMod link BWMod parts: a message box)
axrtest_linksOk = {
    private _cfg = configFile >> "CfgWeapons" >> _this;
    isClass _cfg && {("true" configClasses (_cfg >> "LinkedItems")) findIf {!isClass (configFile >> "CfgWeapons" >> getText (_x >> "item"))} < 0}
};
// a model with at least two options for the left panel, worn by the player: BWSK weapon and helmet if loaded
axrtest_findClass = {
    params ["_prefix", "_type"];
    private _found = "";
    {
        private _cls = configName _x;
        private _cfg = configFile >> "CfgWeapons" >> _cls;
        if (isClass _cfg && {getNumber (_cfg >> "scope") == 2} && {(toLowerANSI _cls) find _prefix == 0}
            && {_type < 0 || {getNumber (_cfg >> "ItemInfo" >> "type") == _type}}) exitWith {_found = _cls};
    } forEach ("true" configClasses (configFile >> "XtdGearInfos" >> "CfgWeapons"));
    _found
};

[] spawn {
    waitUntil {!isNull player && {time > 1}};
    private _phase = uiNamespace getVariable ["axrtest_phase", "main"];
    if (isMultiplayer) then {_phase = "mp"};
    format ["phase %1 res %2 safeZone %3 tick %4", _phase, getResolution, [safeZoneX, safeZoneY, safeZoneW, safeZoneH], diag_tickTime] call axrtest_log;
    if (_phase == "idle") exitWith {"DONE" call axrtest_log};
    if (_phase in ["bwsk158", "order", "loadmiss"] && {!isClass (configFile >> "CfgPatches" >> "axr_core")}) exitWith {
        call compile preprocessFileLineNumbers format ["\z\axr_test\missions\AXR_Test.VR\%1.sqf", _phase];
        format ["RESULT %1 passed, %2 failed", axrtest_pass, axrtest_fail] call axrtest_log;
        "DONE" call axrtest_log;
    };
    if (_phase in ["bench", "cmp", "title"]) exitWith {
        call compile preprocessFileLineNumbers format ["\z\axr_test\missions\AXR_Test.VR\%1.sqf", _phase];
        "DONE" call axrtest_log;
    };
    if (_phase == "vanilla") exitWith {
        call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\vanilla.sqf";
        "DONE" call axrtest_log;
    };
    if (_phase == "soak") exitWith {
        call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\soak.sqf";
        format ["RESULT %1 passed, %2 failed", axrtest_pass, axrtest_fail] call axrtest_log;
        "DONE" call axrtest_log;
    };
    waitUntil {!isNil "axr_active"};
    private _bwsk = isClass (configFile >> "CfgPatches" >> "bwsk_acex");
    format ["bwsk %1 ace %2 axr_active %3 stats %4", _bwsk, isClass (configFile >> "CfgPatches" >> "ace_arsenal"), axr_active,
        (uiNamespace getVariable ["axr_index", createHashMap]) getOrDefault ["stats", []]] call axrtest_log;

    // gear: BWSK HK416A8 with a TA31 and a BWSK helmet with options, else vanilla
    removeAllWeapons player;
    removeHeadgear player;
    private _weapon = "arifle_MX_F";
    {
        if (_x call axrtest_linksOk) exitWith {_weapon = _x};
    } forEach ["bwsk_mcc_HK416A8_556_11_BLK_HK", "bwsk_G27_Black", "bwsk_G36KA4_Black"];
    {
        private _bad = "true" configClasses (configFile >> "CfgWeapons" >> _x >> "LinkedItems") select {!isClass (configFile >> "CfgWeapons" >> getText (_x >> "item"))};
        if (_bad isNotEqualTo []) then {format ["broken built-in attachment: %1 links %2", _x, _bad apply {getText (_x >> "item")}] call axrtest_log};
    } forEach ((("true" configClasses (configFile >> "XtdGearInfos" >> "CfgWeapons")) apply {configName _x}) select {isClass (configFile >> "CfgWeapons" >> _x >> "LinkedItems")});
    player addWeapon _weapon;
    if (isClass (configFile >> "CfgWeapons" >> "bwsk_mcc_TA31_BLK")) then {player addPrimaryWeaponItem "bwsk_mcc_TA31_BLK"};
    private _helmet = ["bwsk", 605] call axrtest_findClass;
    if (_helmet == "") then {_helmet = "H_HelmetB"};
    player addHeadgear _helmet;
    format ["gear %1 %2 %3", _weapon, primaryWeaponItems player, _helmet] call axrtest_log;

    // "main" stores both switched off for "reopen": every other phase starts with the defaults, in whatever order they run
    if !(_phase in ["main", "reopen"]) then {axr_showLabel = true; axr_enableContainerGroups = true};
    switch (_phase) do {
        case "main": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\main.sqf"};
        case "reopen": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\reopen.sqf"};
        case "shape": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\shape.sqf"};
        case "conflict": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\conflict.sqf"};
        case "bwsk158": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\bwsk158.sqf"};
        case "gap": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\gap.sqf"};
        case "audit": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\audit.sqf"};
        case "feedback": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\feedback.sqf"};
        case "stripes": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\stripes.sqf"};
        case "catdata": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\catdata.sqf"};
        case "order": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\order.sqf"};
        case "catalog": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\catalog.sqf"};
        case "lastrow": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\lastrow.sqf"};
        case "cattime": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\cattime.sqf"};
        case "window": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\window.sqf"};
        case "limited": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\limited.sqf"};
        case "again": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\again.sqf"};
        case "searches": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\searches.sqf"};
        case "catcheck": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\catcheck.sqf"};
        case "preview": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\preview.sqf"};
        case "calm": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\calm.sqf"};
        case "head": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\head.sqf"};
        case "garage": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\garage.sqf"};
        case "zeus": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\zeus.sqf"};
        case "fresh": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\fresh.sqf"};
        case "empty";
        case "german";
        case "english";
        case "mp": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\visit.sqf"};
        case "fixes": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\fixes.sqf"};
        case "shots": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\shots.sqf"};
        case "shotsace": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\shotsace.sqf"};
        case "loadmissace";
        case "loadmiss": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\loadmiss.sqf"};
        case "scroll": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\scroll.sqf"};
        case "cargo": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\cargo.sqf"};
        case "names": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\names.sqf"};
        case "keys": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\keys.sqf"};
        case "probe2": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\probe2.sqf"};
        case "probe": {call compile preprocessFileLineNumbers "\z\axr_test\missions\AXR_Test.VR\probe.sqf"};
        case "idle": {"idle phase: only the start" call axrtest_log};
    };
    format ["RESULT %1 passed, %2 failed", axrtest_pass, axrtest_fail] call axrtest_log;
    "DONE" call axrtest_log;
};
