/*
 * axr_fnc_garagePause - pause menu of ACE's test mission. ACE's button there opens the Arsenal, but only for a player on
 * foot; in a vehicle it leads to the garage instead.
 * Arguments: 0: pause menu <DISPLAY>
 */
params [["_display", displayNull, [displayNull]]];
if (!(missionNamespace getVariable ["axr_garage", false]) || {isNull objectParent player}) exitWith {};
// ACE names the button after this and time may stand still: the first move of the mouse, or the next frame, sets the name
private _fnc_name = {
    params ["_display"];
    if (isNull objectParent player) exitWith {};
    private _button = _display displayCtrl 104;
    _button ctrlSetText localize "STR_A3_Garage";
    _button ctrlSetTooltip "";
};
_display displayAddEventHandler ["MouseMoving", _fnc_name];
[_fnc_name, [_display]] call CBA_fnc_execNextFrame;
(_display displayCtrl 104) ctrlAddEventHandler ["ButtonClick", {
    if (!isNull objectParent player) then {
        (ctrlParent (_this select 0)) closeDisplay 2;
        [{call axr_fnc_garageOpen}] call CBA_fnc_execNextFrame;
    };
    true
}];
