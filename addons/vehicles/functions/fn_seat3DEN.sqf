/*
 * axr_veh_fnc_seat3DEN - seats of the crew in the editor. The editor saves only seats that were given with the mouse or by itself, not those of
 * moveInDriver and the like: saved, loaded or played the unit would stand beside the vehicle. So two attributes keep them: the ID of the
 * vehicle on the vehicle, ID and seat on the unit. Read by axr_veh_fnc_seat when the mission starts.
 * Arguments: 0: "store", unit, vehicle, seat [class, role, index, turret]: seats a unit and notes it
 *               "load": everybody back into the noted seats (mission loaded, preview over, pasted)
 *               "check": whoever was taken out by hand loses the note
 */
params ["_mode", "_unit", "_vehicle", "_seat"];
if (isNil "axr_veh_seated") then {axr_veh_seated = []};   // units seated here since the editor made them
switch (_mode) do {
    case "store": {
        [_unit, _vehicle, _seat] call axr_veh_fnc_crew;
        private _id = (_vehicle get3DENAttribute "axr_veh_seatID") param [0, ""];
        if (_id == "") then {
            _id = str get3DENEntityID _vehicle;
            _vehicle set3DENAttribute ["axr_veh_seatID", _id];
        };
        _unit set3DENAttribute ["axr_veh_seat", str [_id, _seat]];
        axr_veh_seated pushBackUnique _unit;
    };
    case "load": {
        private _objects = all3DENEntities select 0;
        private _units = _objects select {_x isKindOf "CAManBase" && {!(objectParent _x in _objects) || {objectParent _x == _x}} && {!(((_x get3DENAttribute "axr_veh_seat") param [0, ""]) in ["", "[]"])}};
        if (_units isEqualTo []) exitWith {};
        private _vehicles = _objects select {!(_x isKindOf "CAManBase")} apply {[(_x get3DENAttribute "axr_veh_seatID") param [0, ""], _x]} select {(_x select 0) != ""};
        {
            private _unit = _x;
            (parseSimpleArray ((_unit get3DENAttribute "axr_veh_seat") select 0)) params [["_id", "", [""]], ["_seat", [], [[]]]];
            if (_seat isEqualTypeArray ["", "", 0, []]) then {
                private _all = _vehicles select {(_x select 0) == _id && {[_x select 1, _seat] call axr_veh_seatFree}} apply {[(_x select 1) distance _unit, _x select 1]};
                if (_all isEqualTo []) exitWith {};
                _all sort true;
                [_unit, _all select 0 select 1, _seat] call axr_veh_fnc_crew;
                axr_veh_seated pushBackUnique _unit;
            };
        } forEach _units;
    };
    case "check": {
        axr_veh_seated = axr_veh_seated select {!isNull _x};
        // deleted ones stay for Undo as objects with an ID, but are not in the list of the editor
        private _objects = all3DENEntities select 0;
        {
            private _unit = _x;
            if (_unit in _objects) then {
                private _note = (_unit get3DENAttribute "axr_veh_seat") param [0, ""];
                if (_note == "") exitWith {};
                // writes a step of its own for Undo, so only if it has to: another seat in the same vehicle is saved by the editor itself
                private _in = objectParent _unit;
                private _id = (parseSimpleArray _note) param [0, ""];
                if (isNull _in || {((_in get3DENAttribute "axr_veh_seatID") param [0, ""]) != _id}) then {_unit set3DENAttribute ["axr_veh_seat", ""]};
            };
        } forEach axr_veh_seated;
    };
};
