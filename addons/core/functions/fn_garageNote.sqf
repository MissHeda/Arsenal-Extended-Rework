/*
 * axr_fnc_garageNote - remembers the vehicle that was chosen: axr_fnc_garageFresh makes it anew from this, however it was driven or damaged.
 * Arguments: 0: record of the vehicle <HASHMAP> (axr_veh_fnc_read)
 */
params [["_record", createHashMap, [createHashMap]]];
if (_record isEqualTo createHashMap) exitWith {};
axr_garageCar = createHashMapFromArray [
    ["class", _record get "class"],
    ["record", _record],
    // the crew of the vehicle that stands outside: they may get out or die there and are removed with it
    ["units", axr_garageCar getOrDefault ["units", []]],
    ["groups", axr_garageCar getOrDefault ["groups", []]]
];
