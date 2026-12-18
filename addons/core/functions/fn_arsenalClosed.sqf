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
        if (_textureOptions isNotEqualTo []) then {
            aceax_arsenal_edenEntity set3DENAttribute ["aceax_textureOptions", format ["%1", _textureOptions]];
        } else {
            aceax_arsenal_edenEntity clear3DENAttribute "aceax_textureOptions";
        };
        // ACE applies the loadout to the entity while closing, which resets the textures: apply after that
        [aceax_arsenal_edenEntity, _textureOptions] spawn {
            params ["_entity", "_textureOptions"];
            uiSleep 0.1;
            if (!isNull _entity) then {[_entity, _textureOptions, false] call aceax_gearinfo_fnc_setTextureOptions};
        };
    };
};

call axr_fnc_setFlush;   // the settings window closes with the Arsenal: CBA gets its changes
// the layout goes to the profile once, not on every step of a drag
if (_ars getOrDefault ["layoutDirty", false]) then {
    profileNamespace setVariable ["axr_layout", axr_layout];
    saveProfileNamespace;
};
private _tick = _ars get "tick";
if (!isNil "_tick") then {removeMissionEventHandler ["Draw3D", _tick]};
axr_ars = createHashMap;
aceax_arsenal_currentModel = "";
aceax_arsenal_currentConfig = "";
aceax_arsenal_currentModelOptions = [];
aceax_arsenal_valuesIdc = [];
