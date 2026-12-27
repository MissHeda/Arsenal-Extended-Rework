/*
 * ace_arsenal_displayClosed (raised at the start of ACE's close handler, the unit still exists).
 * Saves the texture options to the 3DEN attribute like Arsenal Extended, removes the frame handler.
 * Arguments: 0: exit code <NUMBER>
 */
params [["_exitCode", 0, [0]]];
private _ars = axr_ars;
if (isNil {_ars get "display"}) exitWith {};

if (is3DEN && {!isNil "ace_arsenal_center"} && {!isNil "aceax_arsenal_edenEntity"}) then {
    private _textureOptions = [ace_arsenal_center, false] call aceax_gearinfo_fnc_getTextureOptions;
    if (_exitCode == 1 && {!isNull aceax_arsenal_edenEntity}) then {
        // ACE gives the loadout to every selected unit
        private _units = (get3DENSelected "object") select {_x isKindOf "CAManBase"};
        _units pushBackUnique aceax_arsenal_edenEntity;
        {
            if (_textureOptions isNotEqualTo []) then {
                _x set3DENAttribute ["aceax_textureOptions", format ["%1", _textureOptions]];
            } else {
                _x clear3DENAttribute "aceax_textureOptions";
            };
        } forEach _units;
        // it does so while closing, which resets the textures: apply after that
        [_units, _textureOptions] spawn {
            params ["_units", "_textureOptions"];
            uiSleep 0.1;
            {if (!isNull _x) then {[_x, _textureOptions, false] call aceax_gearinfo_fnc_setTextureOptions}} forEach _units;
        };
    };
};

[true] call axr_fnc_catClose;
[] call axr_fnc_setFlush;   // the settings window closes with the Arsenal: CBA gets its changes
private _tick = _ars get "tick";
if (!isNil "_tick") then {removeMissionEventHandler ["Draw3D", _tick]};
axr_ars = createHashMap;
aceax_arsenal_currentModel = "";
aceax_arsenal_currentConfig = "";
aceax_arsenal_currentModelOptions = [];
aceax_arsenal_valuesIdc = [];
