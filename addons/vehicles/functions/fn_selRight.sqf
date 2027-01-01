/*
 * axr_veh_fnc_selRight - a row of the right list was clicked: does what "rightRows" says for it. The mark goes at once, so that the same row
 * can be clicked again.
 * Arguments: 0: list <CONTROL>  1: row <NUMBER>
 */
params ["_list", "_row"];
if (isNil "axr_veh_s" || {axr_veh_s get "filling"} || {_row < 0}) exitWith {};
private _s = axr_veh_s;
private _click = (_s get "rightRows") param [_row, []];
switch (_click param [0, ""]) do {
    case "": {};   // a heading
    case "open": {
        _s set ["open", _click select 1];
        ["fillRight"] call axr_veh_fnc_later;
    };
    // a seat: its box fills or empties it, the rest of the row marks who sits there (axr_veh_fnc_equip)
    case "person": {
        _click params ["", "_seat", ["_sits", true]];
        private _box = (([14] call axr_fnc_listMetrics) select 2) / pixelH * pixelW * 1.15;
        private _x0 = (ctrlPosition _list) select 0;
        private _mx = getMousePosition select 0;
        private _onBox = _mx >= _x0 && {_mx < _x0 + _box};   // elsewhere: the arrow keys
        if (!_sits) then {_s set ["equipOf", _seat]};
        if (_onBox || !_sits) then {["pick", ["seat", [""] + _seat]] call axr_veh_fnc_later} else {["equip", ["mark", _seat]] call axr_veh_fnc_later};
    };
    case "mirror": {
        _s set ["mirror", !(_s get "mirror")];
        ["fillRight"] call axr_veh_fnc_later;
    };
    case "pylon": {
        ["pick", _click] call axr_veh_fnc_later;
        if (_s get "mirror") then {
            _click params ["", "_pylon", "_magazine", "_turret"];
            private _v = _s get "preview";
            // config: the pylon on the left side names the one on the right it is the mirror image of, counted from 1
            private _pylons = configProperties [configOf _v >> "Components" >> "TransportPylonsComponent" >> "Pylons", "isClass _x", true] apply {getNumber (_x >> "mirroredMissilePos")};
            private _others = [];
            if ((_pylons param [_pylon, 0]) > 0) then {_others pushBackUnique ((_pylons select _pylon) - 1)};
            {if (_x == _pylon + 1) then {_others pushBackUnique _forEachIndex}} forEach _pylons;
            {
                if (_x != _pylon && {_magazine == "" || {_magazine in (_v getCompatiblePylonMagazines (_x + 1))}}) then {["pick", ["pylon", _x, _magazine, _turret]] call axr_veh_fnc_later};
            } forEach _others;
        };
    };
    case "pylonAll": {
        private _magazine = _click select 1;
        private _v = _s get "preview";
        {
            if (_magazine == "" || {_magazine in (_v getCompatiblePylonMagazines (_forEachIndex + 1))}) then {["pick", ["pylon", _forEachIndex, _magazine, _x select 1]] call axr_veh_fnc_later};
        } forEach (_s get "record" get "pylons");
    };
    default {["pick", _click] call axr_veh_fnc_later};
};
private _was = _s get "filling";
_s set ["filling", true];
// without a selection the engine goes to the top of the list: axr_veh_fnc_tick puts it back
if !("keepTop" in _s) then {_s set ["keepTop", [([_list] call axr_fnc_listView) select 0, 4]]};
_list lbSetCurSel -1;
_s set ["filling", _was];
