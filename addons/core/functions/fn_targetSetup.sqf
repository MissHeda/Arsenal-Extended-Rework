/*
 * axr_fnc_targetSetup - a soldier among the targets: looks the way it did at the start and stands, kneels or lies as it did there
 * (ACE's new one turned north), its hit parts turn red. ACE Medical keeps the damage of the game at 0, so the game's own
 * colouring (BIS_fnc_VRHitpart) never showed on soldiers; after 15 s without a hit that function blinks and clears them.
 * Arguments: 0: target <HASHMAP>  1: soldier <OBJECT>  2: just placed, leave the pose <BOOL> (default false)
 */
params ["_t", "_unit", ["_first", false]];
_t set ["object", _unit];
if (isNull _unit) exitWith {};
_t set ["group", group _unit];
_unit addEventHandler ["HitPart", {
    private _unit = (_this select 0) select 0;
    private _parts = _unit getVariable ["bis_fnc_VRHitParts_hitparts", []];
    private _places = _unit getVariable ["bis_fnc_VRHitParts_hitselections", []];
    private _hit = _unit getVariable ["axr_hit", []];
    if (time - (_unit getVariable ["axr_hitAt", -100]) > 15) then {_hit = []};
    {
        {
            private _place = _places param [_parts find toLower _x, -1];
            if (_place >= 0) then {_hit pushBackUnique _place};
        } forEach (_x select 5);
    } forEach _this;
    _unit setVariable ["axr_hit", _hit];
    _unit setVariable ["axr_hitAt", time];
    // after the game's function, which paints them grey
    [{
        params ["_unit", "_hit"];
        {_unit setObjectMaterial [_x, "\A3\Structures_F_Mark\VR\Targets\Data\VR_Target_MBT_01_cannon_OPFOR.rvmat"]} forEach _hit;
    }, [_unit, _hit], 0.2] call CBA_fnc_waitAndExecute;
}];

if (_t get "patrol") exitWith {
    private _group = group _unit;
    // both of the patrol were dead at once: their group went, and its way with it
    if (count waypoints _group < 2) then {
        {
            private _way = _group addWaypoint [_x, 0];
            if (_forEachIndex == 4) then {_way setWaypointType "CYCLE"};
        } forEach (_t get "way");
    };
    _unit enableAI "MOVE";
    _unit setSpeedMode "LIMITED";
};
private _dir = _t get "dir";
_unit disableAI "MOVE";   // turns to the direction of its group else
(group _unit) setFormDir _dir;
_unit setDir _dir;
_unit doWatch ((_t get "pos") getPos [100, _dir]);
if (_first) exitWith {};
private _i = 0 max (["up", "middle", "down"] find (_t get "stance"));
_unit switchMove (["amovpercmstpslowwrfldnon", "aidlpknlmstpslowwrfldnon_ai", "aidlppnemstpsraswrfldnon_ai"] select _i);
_unit setUnitPos (["UP", "MIDDLE", "DOWN"] select _i);
