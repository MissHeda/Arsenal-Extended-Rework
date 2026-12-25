// Phase limited: an Arsenal that offers one variant of a model while the player carries another one of it. ACE marks the carried
// one as unique (value 1 in column 2: no + for it). The mark has to go with the class, whichever row the variant takes over.
axr_enableContainerGroups = true;
private _box = "Box_NATO_Ammo_F" createVehicle (getPosATL player vectorAdd [3, 0, 0]);
private _d = displayNull;
private _t = controlNull;
private _fnc_open = {
    params ["_offers"];
    call axrtest_close;
    [_box, true] call ace_arsenal_fnc_removeBox;
    [_box, _offers] call ace_arsenal_fnc_initBox;
    [_box, player] call ace_arsenal_fnc_openBox;
    private _t0 = diag_tickTime;
    waitUntil {!isNull (call axrtest_display) || {diag_tickTime - _t0 > 90}};
    waitUntil {!isNil "axr_ars" && {!isNull (axr_ars getOrDefault ["display", displayNull])} || {diag_tickTime - _t0 > 90}};
    sleep 2;
    _d = call axrtest_display;
    _t = _d displayCtrl 15;
    2010 call axrtest_tab;
    sleep 1;
    isNil {[_d, _d displayCtrl 32] call ace_arsenal_fnc_fillRightPanel};
    sleep 1;
};
private _fnc_count = {private _c = _this; {_x == _c} count uniformItems player};
private _fnc_row = {
    private _r = -1;
    for "_i" from 0 to ((lnbSize _t) select 0) - 1 do {if ((_t lnbData [_i, 0]) == _this) exitWith {_r = _i}};
    _r
};
private _fnc_plus = {isNil {[_d, 1] call ace_arsenal_fnc_buttonCargo}; sleep 0.4};
private _white = "3Rnd_UGL_FlareWhite_F";
private _green = "3Rnd_UGL_FlareGreen_F";
{
    _x params ["_mine", "_foreign", "_where"];
    private _name = format ["%1 offered, %2 carried in the %3", _mine select [9], _foreign select [9], _where];
    private _fnc_wear = {
        removeAllWeapons player;
        removeUniform player;
        removeVest player;
        removeBackpack player;
        player forceAddUniform "U_B_CombatUniform_mcam";
        player addVest "V_PlateCarrier1_rgr";
        if (_where == "vest") then {player addItemToVest _foreign} else {player addItemToUniform _foreign};
        sleep 0.5;
    };
    private _start = [0, 1] select (_where == "uniform");
    private _offers = [_mine, "U_B_CombatUniform_mcam", "V_PlateCarrier1_rgr", "SmokeShell"];

    // ----- option panel beside the list -----
    call _fnc_wear;
    [_offers] call _fnc_open;
    private _rows = [_mine, _foreign] apply {_x call _fnc_row};
    format ["limited %1: rows %2 values %3, offered %4", _name, _rows, _rows apply {if (_x < 0) then {-1} else {_t lnbValue [_x, 2]}},
        [_mine, _foreign] apply {_x in ace_arsenal_virtualItemsFlat}] call axrtest_log;
    [_mine in ace_arsenal_virtualItemsFlat && {!(_foreign in ace_arsenal_virtualItemsFlat)} && {selectMax _rows >= 0}, "set up: " + _name, str _rows] call axrtest_check;
    if (_where == "uniform") then {   // the carried one goes out first, its row is the one that stays
        _t lnbSetCurSelRow (_foreign call _fnc_row);
        sleep 0.6;
        isNil {[_d, -1] call ace_arsenal_fnc_buttonCargo};
        sleep 0.4;
        _start = 0;
        [_foreign call _fnc_count == 0, "taken out: " + _name] call axrtest_check;
    } else {
        _t lnbSetCurSelRow (selectMax _rows);
        sleep 0.8;
    };
    axrtest_class = _foreign;
    isNil {["right", axrtest_class] call axr_fnc_uiPick};
    sleep 0.8;
    [(_t lnbData [lnbCurSelRow _t, 0]) == _foreign, "panel: carried one picked: " + _name] call axrtest_check;
    [!ctrlEnabled (_d displayCtrl 102), "panel: + off for the carried one: " + _name] call axrtest_check;
    call _fnc_plus;
    [_foreign call _fnc_count == _start, "panel: + adds none of the carried one: " + _name, str (_foreign call _fnc_count)] call axrtest_check;
    axrtest_class = _mine;
    isNil {["right", axrtest_class] call axr_fnc_uiPick};
    sleep 0.8;
    [ctrlEnabled (_d displayCtrl 102), "panel: + on for the offered one: " + _name] call axrtest_check;
    call _fnc_plus;
    [_mine call _fnc_count == 1, "panel: + adds the offered one: " + _name, str (_mine call _fnc_count)] call axrtest_check;

    // ----- catalogue -----
    call _fnc_wear;
    [_offers] call _fnc_open;
    isNil {["right"] call axr_fnc_catOpen};
    sleep 1;
    axrtest_class = _foreign;
    private _before = [_foreign call _fnc_count, _mine call _fnc_count];
    isNil {
        private _entries = axr_cat get "entries";
        private _at = _entries findIf {(_x select 0) in [_mine, _foreign]};
        [_at, true] call axr_fnc_catMark;
        [axrtest_class] call axr_fnc_catVariant;
    };
    sleep 0.5;
    [(axr_cat get "cls") == _foreign, "catalogue: carried one marked: " + _name, axr_cat get "cls"] call axrtest_check;
    [!ctrlEnabled ((axr_cat get "buttons") select 2), "catalogue: + off for the carried one: " + _name] call axrtest_check;
    isNil {axrtest_took = ["right", axrtest_class, 1] call axr_fnc_catTake};
    sleep 0.5;
    [!axrtest_took && {_foreign call _fnc_count == _before select 0}, "catalogue: none of the carried one: " + _name, str [axrtest_took, _foreign call _fnc_count, _before]] call axrtest_check;
    axrtest_class = _mine;
    isNil {[axrtest_class] call axr_fnc_catVariant};
    sleep 0.5;
    [ctrlEnabled ((axr_cat get "buttons") select 2), "catalogue: + on for the offered one: " + _name] call axrtest_check;
    isNil {axrtest_took = ["right", axrtest_class, 1] call axr_fnc_catTake};
    sleep 0.5;
    [axrtest_took && {_mine call _fnc_count == (_before select 1) + 1}, "catalogue: offered one added: " + _name, str [axrtest_took, _mine call _fnc_count, _before]] call axrtest_check;
    isNil {[] call axr_fnc_catClose};
    sleep 0.5;

    // ----- search brings a variant back as a row -----
    if (_where == "vest") then {
        call _fnc_wear;
        [_offers] call _fnc_open;
        private _sb = _d displayCtrl 19;
        axrtest_text = getText (configFile >> "CfgMagazines" >> _foreign >> "displayName");
        _sb ctrlSetText axrtest_text;
        isNil {[_d, _d displayCtrl 19, false] call ace_arsenal_fnc_handleSearchbar};
        sleep 1;
        private _r = _foreign call _fnc_row;
        if (_r < 0) then {("search row: " + _name) call axrtest_skip} else {
            [(_t lnbValue [_r, 2]) == 1, "search: carried one stays without +: " + _name, str (_t lnbValue [_r, 2])] call axrtest_check;
        };
    };
} forEach [[_white, _green, "vest"], [_green, _white, "vest"], [_white, _green, "uniform"], [_green, _white, "uniform"]];
call axrtest_close;
