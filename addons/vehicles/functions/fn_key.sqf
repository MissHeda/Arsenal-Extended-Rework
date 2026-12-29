/*
 * axr_veh_fnc_key - the keys of the ACE Arsenal: Esc, Backspace (hide), Ctrl + C / V / F, night vision, arrows.
 * Arguments: of the display event KeyDown
 * Return: <BOOL> the game must not see the key
 */
params ["_display", "_key", "_shift", "_ctrl"];
if (isNil "axr_veh_s") exitWith {false};
private _s = axr_veh_s;
_s set ["shift", _shift];
private _typing = ctrlType (focusedCtrl _display) == 2;
switch (true) do {
    case (_key == 1): {
        if ((_s get "mode") == "mission" && {!_shift}) then {
            // as ACE's Arsenal there: leaves the mission after a question
            [_display] spawn {
                disableSerialization;
                params ["_display"];
                if ([localize "str_sure", localize "str_a3_rscdisplaymain_buttonexit", true, true, _display, false, true] call BIS_fnc_GUImessage) then {
                    _display closeDisplay 3;
                    findDisplay 46 closeDisplay 0;
                };
            };
        } else {
            _display closeDisplay 2;
        };
        true
    };
    case (_key == 33 && {_ctrl}): {
        ctrlSetFocus (_display displayCtrl ([18, 19] select (focusedCtrl _display == (_display displayCtrl 18))));
        true
    };
    case (_typing): {false};
    case (_key == 14): {call axr_veh_fnc_hide; true};
    case (_key == 46 && {_ctrl}): {call axr_veh_fnc_export; true};
    case (_key == 47 && {_ctrl}): {call axr_veh_fnc_import; true};
    case (_key in actionKeys "nightVision"): {
        private _mode = ((_s getOrDefault ["nv", 0]) + 1) mod 3;
        _s set ["nv", _mode];
        camUseNVG (_mode == 1);
        (_mode == 2) setCamUseTI 0;
        true
    };
    case (_key in [203, 205] && {ctrlShown (_display displayCtrl 15)} && {focusedCtrl _display == (_display displayCtrl 15)}): {[[-1, 1] select (_key == 205)] call axr_veh_fnc_amount; true};
    case (_key in [200, 208, 15, 28, 156, 201, 209, 199, 207]): {false};   // lists
    default {true};
}
