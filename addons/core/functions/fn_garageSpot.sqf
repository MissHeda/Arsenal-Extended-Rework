/*
 * axr_fnc_garageSpot - where a vehicle of the garage stands outside, facing north (Mia 2026-12-27): helicopters on their own pad in the
 * west, planes on the runway, everything else in the east before the target vehicles. Drones go by what they are, too.
 * Arguments: 0: class <STRING>
 * Return: position ATL <ARRAY>
 */
params [["_class", "", [""]]];
axr_garageSpots select (switch (true) do {
    case (_class isKindOf "Helicopter"): {0};
    case (_class isKindOf "Plane"): {1};
    default {2};
})
