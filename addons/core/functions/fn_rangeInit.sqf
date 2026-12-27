/*
 * axr_fnc_rangeInit - more targets for the vehicles of the garage in ACE's test mission (Mia 2026-12-27): north of each place
 * (axr_garageSpots) the game's target vehicles, whose hit parts turn orange and red. The game has four of them: car, wheeled and tracked
 * armour, Darter. Planes start on a marked runway of 800 m, free on both sides, their targets stand east of it.
 * axr_fnc_targetWatch puts up again what is destroyed. Called once by axr_fnc_garageInit.
 */
axr_targets = [];
axr_garageSpots params ["_heli", "_plane", "_ground"];

for "_n" from 50 to 800 step 50 do {
    {
        private _mark = createVehicle ["VR_Area_01_square_2x2_yellow_F", [0, 0, 0], [], 0, "CAN_COLLIDE"];
        _mark setPos (_plane vectorAdd [_x, _n, 0]);
    } forEach [-20, 20];
};

{
    _x params ["_from", "_east", "_north"];
    {
        private _t = createHashMapFromArray [
            ["kind", "prop"], ["class", _x], ["pos", _from vectorAdd [_east + 15 * (_forEachIndex - 1.5), _north, 0]], ["dir", 180]
        ];
        [_t] call axr_fnc_targetNew;
        axr_targets pushBack _t;
    } forEach ["Land_VR_Target_MRAP_01_F", "Land_VR_Target_APC_Wheeled_01_F", "Land_VR_Target_MBT_01_cannon_F", "Land_VR_Target_Dart_01_F"];
    private _marker = createMarkerLocal [format ["axr_range_%1", _forEachIndex], _from vectorAdd [_east, _north, 0]];
    _marker setMarkerTypeLocal "mil_dot";
    _marker setMarkerColorLocal "ColorOrange";
    _marker setMarkerTextLocal format ["%1 m", round vectorMagnitude [_east, _north, 0]];
} forEach [
    [_ground, 0, 60], [_ground, 0, 120], [_ground, 0, 200], [_ground, 0, 300],
    [_heli, 0, 150], [_heli, 0, 300], [_heli, 0, 450],
    [_plane, 90, 300], [_plane, 90, 600]
];
