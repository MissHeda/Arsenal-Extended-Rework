/*
 * axr_fnc_rangeInit - the range for the vehicles of the garage in ACE's test mission (Mia 2026-12-27), north of the soldiers' range:
 * a marked runway of 1500 m to the north, free on both sides, and east of it targets from 200 m to 2800 m:
 *  - the game's target vehicles, their hit parts turn orange and red
 *  - real vehicles with a driver and the engine on, without ammunition: sensors and guided weapons find them
 *  - soldiers
 * axr_fnc_targetWatch puts up again what is destroyed. Called once by axr_fnc_garageInit.
 */
axr_targets = [];
private _fnc_at = {axr_garagePos vectorAdd [_this select 0, _this select 1, 0]};

for "_n" from 0 to 1500 step 50 do {
    {
        private _mark = createVehicle ["VR_Area_01_square_2x2_yellow_F", [0, 0, 0], [], 0, "CAN_COLLIDE"];
        _mark setPos ([_x, _n] call _fnc_at);
    } forEach [-25, 25];
};
private _marker = createMarkerLocal ["axr_range_start", axr_garagePos];
_marker setMarkerTypeLocal "mil_start";
_marker setMarkerTextLocal localize "STR_A3_Garage";

private _props = ["Land_VR_Target_MRAP_01_F", "Land_VR_Target_APC_Wheeled_01_F", "Land_VR_Target_MBT_01_cannon_F"];
private _cars = ["O_MRAP_02_F", "O_Truck_03_transport_F", "O_APC_Wheeled_02_rcws_v2_F", "O_MBT_02_cannon_F"];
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
            if !(isClass (configFile >> "CfgVehicles" >> _x)) then {continue};
            private _t = createHashMapFromArray [
                ["kind", _kind], ["class", _x], ["pos", [_east + 30 * _forEachIndex, _north] call _fnc_at], ["dir", [180, 225] select (_kind == "car")]
            ];
            [_t] call axr_fnc_targetNew;
            axr_targets pushBack _t;
        } forEach ([_props, _cars] select (_kind == "car"));
    };
    _marker = createMarkerLocal [format ["axr_range_%1", _forEachIndex], [_east, _north] call _fnc_at];
    _marker setMarkerTypeLocal "mil_dot";
    _marker setMarkerColorLocal "ColorOrange";
    _marker setMarkerTextLocal format ["%1 m", round (([_east, _north] call _fnc_at) distance2D axr_garagePos)];
} forEach [
    ["prop", 150, 130], ["man", 120, 300], ["car", 350, 350], ["prop", 250, 550], ["man", 200, 750], ["prop", 300, 1000],
    ["car", 500, 1300], ["man", 250, 1500], ["prop", 400, 1800], ["car", 600, 2300], ["prop", 500, 2750]
];

// drivers are not in allMissionObjects: ACE and axr_fnc_garageInit hide the vehicles, this what sits in them
axr_rangeHide = {
    private _hide = _this;
    {
        if ((_x get "kind") == "car") then {
            {_x hideObject _hide; _x enableSimulation !_hide} forEach (crew (_x get "object") - [player]);
        };
    } forEach axr_targets;
};
["ace_arsenal_displayOpened", {true call axr_rangeHide}] call CBA_fnc_addEventHandler;
["ace_arsenal_displayClosed", {false call axr_rangeHide}] call CBA_fnc_addEventHandler;
