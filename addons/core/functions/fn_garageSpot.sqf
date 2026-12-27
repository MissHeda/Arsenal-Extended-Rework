/*
 * axr_fnc_garageSpot - direction a vehicle of the garage looks in outside (Mia 2026-12-27): planes east, where nothing stands in the way of
 * the take-off, everything else north, to the targets. All stand at axr_garagePos. Drones go by what they are, too.
 * Arguments: 0: class <STRING>
 * Return: direction <NUMBER>
 */
params [["_class", "", [""]]];
[0, 90] select (_class isKindOf "Plane")
