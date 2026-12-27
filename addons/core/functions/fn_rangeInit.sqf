/*
 * axr_fnc_rangeInit - more targets for the vehicles of the garage in ACE's test mission (Mia 2026-12-27), right beside the soldiers' range:
 * from the vehicle's place a marked runway of 1200 m leads north, free on both sides; east of it stand the game's target vehicles, whose
 * hit parts turn orange and red, from 60 m to 1200 m, and some soldiers. axr_fnc_targetWatch puts up again what is destroyed.
 * Called once by axr_fnc_garageInit.
 */
axr_targets = [];
private _fnc_at = {axr_garagePos vectorAdd [_this select 0, _this select 1, 0]};

for "_n" from 0 to 1200 step 50 do {
    {
        private _mark = createVehicle ["VR_Area_01_square_2x2_yellow_F", [0, 0, 0], [], 0, "CAN_COLLIDE"];
        _mark setPos ([_x, _n] call _fnc_at);
    } forEach [-20, 20];
};
private _marker = createMarkerLocal ["axr_range_start", axr_garagePos];
_marker setMarkerTypeLocal "mil_start";
_marker setMarkerTextLocal localize "STR_A3_Garage";

private _props = ["Land_VR_Target_MRAP_01_F", "Land_VR_Target_APC_Wheeled_01_F", "Land_VR_Target_MBT_01_cannon_F"];
{
    _x params ["_kind", "_east", "_north"];
    if (_kind == "man") then {
        for "_i" from 0 to 4 do {
            private _pos = [_east + 4 * _i, _north + 3 * (_i mod 2)] call _fnc_at;
            private _unit = ["O_Soldier_VR_F", _pos] call ace_arsenal_fnc_createTarget;
            private _t = createHashMapFromArray [
                ["kind", "man"], ["name", vehicleVarName _unit], ["class", "O_Soldier_VR_F"], ["pos", _pos], ["dir", _pos getDir axr_garagePos],
                ["stance", "up"], ["patrol", false]
            ];
            [_t, _unit, true] call axr_fnc_targetSetup;
            axr_targets pushBack _t;
        };
    } else {
        {
            private _t = createHashMapFromArray [
                ["kind", "prop"], ["class", _x], ["pos", [_east + 15 * _forEachIndex, _north] call _fnc_at], ["dir", 180]
            ];
            [_t] call axr_fnc_targetNew;
            axr_targets pushBack _t;
        } forEach _props;
    };
    _marker = createMarkerLocal [format ["axr_range_%1", _forEachIndex], [_east, _north] call _fnc_at];
    _marker setMarkerTypeLocal "mil_dot";
    _marker setMarkerColorLocal "ColorOrange";
    _marker setMarkerTextLocal format ["%1 m", round (([_east, _north] call _fnc_at) distance2D axr_garagePos)];
} forEach [
    ["prop", 40, 60], ["prop", 40, 110], ["man", 45, 160], ["prop", 50, 220], ["prop", 60, 350], ["man", 60, 450],
    ["prop", 80, 550], ["prop", 100, 850], ["prop", 120, 1200]
];
