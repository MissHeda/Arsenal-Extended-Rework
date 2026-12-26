/*
 * axr_fnc_garageNote - remembers the vehicle as it stands in the garage: class, paint, attachments, who sits where. Called when
 * the garage closes, before anybody drives it; axr_fnc_garageFresh makes it anew from this.
 */
private _vehicle = missionNamespace getVariable ["BIS_fnc_garage_center", objNull];
if (isNull _vehicle || {!(_vehicle isKindOf "AllVehicles")} || {_vehicle isKindOf "CAManBase"}) exitWith {};
private _crew = (fullCrew _vehicle) select {!isPlayer (_x select 0)};
axr_garageCar = createHashMapFromArray [
    ["class", typeOf _vehicle],
    ["dir", getDir _vehicle],
    ["custom", _vehicle call BIS_fnc_getVehicleCustomization],
    ["textures", getObjectTextures _vehicle],
    ["tab", _vehicle getVariable ["bis_fnc_arsenal_idc", -1]],
    ["crew", _crew apply {[typeOf (_x select 0), toLower (_x select 1), _x select 2, _x select 3]}],
    // they may get out or die outside: to be removed with the vehicle
    ["units", _crew apply {_x select 0}],
    ["groups", (_crew apply {group (_x select 0)}) select {!isNull _x}]
];
