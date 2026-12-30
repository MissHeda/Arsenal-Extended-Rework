/*
 * axr_veh_fnc_zeus - double click on a vehicle in Zeus: a button for the Vehicle Arsenal in the window that opens. The game's own windows get theirs with
 * the display (Extended_DisplayLoad_EventHandlers), ZEN has windows of its own and takes buttons once at the start.
 * Arguments: 0: "init", "display" or "open"  1: window <DISPLAY> / entity <OBJECT>
 */
params ["_what", "_arg"];
private _fnc_vehicle = {
    if (isNil "_this" || {!(_this isEqualType objNull)}) exitWith {objNull};
    private _vehicle = [_this, objectParent _this] select (!isNull objectParent _this);
    if (alive _vehicle && {(toLowerANSI typeOf _vehicle) in ((call axr_veh_fnc_index) get "row")}) then {_vehicle} else {objNull}
};
switch (_what) do {
    case "init": {
        if (!hasInterface || {isNil "zen_attributes_fnc_addButton"}) exitWith {};
        [
            // (its buttons are narrow, "Vehicle Arsenal" would be cut off)
            "Object", ["V. Arsenal", localize "STR_axr_veh_zeus_tip"],
            {["open", _this] call axr_veh_fnc_zeus},
            {_this isEqualType objNull && {!((_this isKindOf "CAManBase") && {isNull objectParent _this})} && {alive _this}
                && {(toLowerANSI typeOf ([_this, objectParent _this] select (!isNull objectParent _this))) in ((call axr_veh_fnc_index) get "row")}},
            true
        ] call zen_attributes_fnc_addButton;
    };
    case "display": {
        // a frame later the game has placed its own buttons
        [{
            params ["_display", "_vehicle"];
            private _ok = _display displayCtrl 1;
            if (isNull _display || {isNull _ok} || {isNull _vehicle}) exitWith {};
            (ctrlPosition _ok) params ["_x", "_y", "_w", "_h"];
            private _u = _w / 5;
            private _button = _display ctrlCreate ["RscButtonMenu", -1];
            // between Cancel and the place of the third button
            _button ctrlSetPosition [_x - 14.2 * _u, _y, 9 * _u, _h];
            _button ctrlSetText toUpper localize "STR_axr_veh_title";
            _button ctrlSetTooltip localize "STR_axr_veh_zeus_tip";
            _button ctrlCommit 0;
            _button setVariable ["axr_vehicle", _vehicle];
            _button ctrlAddEventHandler ["ButtonClick", {
                params ["_ctrl"];
                private _of = _ctrl getVariable ["axr_vehicle", objNull];
                (ctrlParent _ctrl) closeDisplay 2;
                ["open", _of] call axr_veh_fnc_zeus;
            }];
        }, [_arg, (missionNamespace getVariable ["BIS_fnc_initCuratorAttributes_target", objNull]) call _fnc_vehicle]] call CBA_fnc_execNextFrame;
    };
    case "open": {
        private _vehicle = _arg call _fnc_vehicle;
        if (isNull _vehicle) exitWith {};
        [{!dialog}, {[_this, createHashMapFromArray [["filter", true]]] call axr_veh_fnc_open}, _vehicle, 3] call CBA_fnc_waitUntilAndExecute;
    };
};
