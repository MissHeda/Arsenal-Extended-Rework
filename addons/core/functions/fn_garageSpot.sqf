/*
 * axr_fnc_garageSpot - where a vehicle of the garage stands outside, facing north (Mia 2026-12-27): everything on the
 * ground next to the Arsenal, then helicopters, then planes on their runway. Drones go by what they are, too.
 * Arguments: 0: class <STRING>
 * Return: position ATL <ARRAY>
 */
params [["_class", "", [""]]];
axr_garageSpots select (switch (true) do {
    case (_class isKindOf "Helicopter"): {0};
    case (_class isKindOf "Plane"): {1};
    default {2};
})
