/*
 * axr_fnc_loNames - names of the player's own saved loadouts as ACE stores them.
 * Return: <ARRAY of STRING>
 */
private _saved = profileNamespace getVariable ["ace_arsenal_saved_loadouts", []];
if !(_saved isEqualType []) exitWith {[]};
(_saved select {!isNil "_x" && {_x isEqualType []} && {(_x param [0, 0]) isEqualType ""}}) apply {_x select 0}
