// Phase names: the name of an item always comes before the model name at the end of the row (Orchestrator 2026-12-24, 1024 x 768)
player addWeapon "bwsk_mcc_HK416A8_556_11_BLK_HK";
profileNamespace setVariable ["axr_layout", [1, [], [false, false], [-1, -1], [-1, -1]]];
axr_showLabel = true;
axr_showIcon = false;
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
private _l = _d displayCtrl 13;
[2002] call _fnc_tab;
{
    axr_showIcon = _x;
    sleep 1;
    private _font = ([13] call axr_fnc_listMetrics) select 0;
    private _size = ctrlFontHeight _l;
    format ["names squares %1: pixelW %2 grid %3 list %4 font %5 size %6 rowH %7", _x, pixelW, pixelGridNoUIScale, ctrlPosition _l, _font, _size, ([13] call axr_fnc_listMetrics) select 2] call axrtest_log;
    for "_i" from 0 to (lbSize _l) - 1 do {
        if ("bwsk" in toLowerANSI (_l lbData _i)) then {
            format ["names row %1 '%2' px %3 label '%4' px %5 icon %6 sel %7", _i, _l lbText _i, ((_l lbText _i) getTextWidth [_font, _size]) / pixelW, _l lbTextRight _i, ("Konfig." getTextWidth [_font, _size]) / pixelW, (_l lbPictureRight _i) != "", lbCurSel _l == _i] call axrtest_log;
        };
    };
    // room between the start of the name and the end of the label, less the gap, measured in the pictures of 2026-12-24
    private _room = [164, 106] select ((getResolution select 0) == 1024);
    if (_x) then {_room = _room - 5};
    private _bad = [];
    private _labels = 0;
    for "_i" from 0 to (lbSize _l) - 1 do {
        private _label = _l lbTextRight _i;
        if (_label != "") then {
            _labels = _labels + 1;
            private _need = (((_l lbText _i) getTextWidth [_font, _size]) + (_label getTextWidth [_font, _size])) / pixelW;
            if (_need > _room) then {_bad pushBack [_l lbText _i, _need]};
        };
    };
    [_bad isEqualTo [] && {_labels > 0}, format ["no name cut off by its model name, squares %1 (%2 model names)", _x, _labels], str _bad] call axrtest_check;
    (format ["90_nm_%1", parseNumber _x]) call axrtest_shot;
} forEach [false, true];
call axrtest_close;
