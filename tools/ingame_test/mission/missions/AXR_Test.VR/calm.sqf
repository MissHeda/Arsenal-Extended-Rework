// Phase calm: a click on a row must not show lists, squares, bright bar and panels in wrong places for a frame (Mia 2026-12-26)
private _rifle = ["bwsk_mcc_HK416A8_556_11_BLK_HK", "arifle_MX_F"] select {isClass (configFile >> "CfgWeapons" >> _x)} select 0;
removeAllWeapons player;
player addWeapon _rifle;
axr_showIcon = true;
profileNamespace setVariable ["axr_layout", [1, [], [false, false], [-1, -1], [-1, -1]]];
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
// a click on a row: nothing jumps for a frame. Handler after ours, so it sees what is drawn
private _fnc_calm = {
    params ["_name", "_idc"];
    private _l = _d displayCtrl _idc;
    private _count = lbSize _l;
    private _bad = [];
    private _done = 0;
    for "_n" from 1 to 6 do {
        private _i = round (_n * (_count - 1) / 7);
        if (_i == lbCurSel _l) then {continue};
        axrtest_calm = [];
        private _eh = addMissionEventHandler ["Draw3D", {
            _thisArgs params ["_l", "_idc"];
            private _p = ctrlPosition _l;
            // squares and bright bar below their list, a panel over its list: on both sides
            private _out = 0;
            {
                _x params ["_id", "_side"];
                private _q = ctrlPosition (ctrlParent _l displayCtrl _id);
                private _low = (_q select 1) + (_q select 3);
                if (ctrlShown (ctrlParent _l displayCtrl _id)) then {
                    _out = _out + ({ctrlShown _x && {((ctrlPosition _x) select 1) > _low}} count (((axr_ars get "marks") getOrDefault [_id, []]) + [(axr_ars get "strips") getOrDefault [_id, controlNull]]));
                    private _plate = ((axr_ars get _side) getOrDefault ["chrome", []]) param [0, controlNull];
                    if (ctrlShown _plate && {((ctrlPosition _plate) select 1) < _low - 2 * pixelH}) then {_out = _out + 100};
                };
            } forEach [[13, "left"], [14, "right"]];
            axrtest_calm pushBack [round ((_p select 2) / pixelW), ([_l] call axr_fnc_listView) select 4, _out];
        }, [_l, _idc]];
        _l lbSetCurSel _i;
        sleep 0.6;
        removeMissionEventHandler ["Draw3D", _eh];
        _done = _done + 1;
        private _full = round ((((axr_ars get (["right", "left"] select (_idc == 13))) get (["orig14", "orig"] select (_idc == 13))) select 2) / pixelW - (([_idc] call axr_fnc_iconInset) select 0) / pixelW);
        {
            _x params ["_w", "_more", "_out"];
            private _want = [_full, _full - ([] call axr_fnc_barWidth) / pixelW] select (_more == 0);
            if (_out > 0 || {abs (_w - _want) > 1.1}) then {_bad pushBack [_i, _forEachIndex, _w, _want, _out]};
        } forEach axrtest_calm;
    };
    [_done > 0 && {_bad isEqualTo []}, format ["nothing jumps on a click: %1 (%2 clicks)", _name, _done], str (_bad select [0, 6])] call axrtest_check;
};
{
    _x params ["_tab", "_idc", "_name"];
    [_tab] call _fnc_tab;
    if (_idc == 14) then {
        isNil {[_d, _d displayCtrl 24] call ace_arsenal_fnc_fillRightPanel};
        sleep 1;
    };
    if (lbSize (_d displayCtrl _idc) > 2) then {[_name, _idc] call _fnc_calm} else {format ["feedback calm %1: too few rows", _name] call axrtest_log};
} forEach [[2002, 14, "attachments"], [2024, 13, "short left list"], [2002, 13, "weapons"]];
call axrtest_close;
profileNamespace setVariable ["axr_layout", nil];
