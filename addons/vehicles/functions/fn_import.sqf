/*
 * axr_veh_fnc_import - a vehicle from the clipboard. The text is only read, never run.
 * Arguments: 0: text <STRING> (default: the clipboard)
 */
params [["_text", "", [""]]];
if (isNil "axr_veh_s") exitWith {};
if (_text == "") then {_text = copyFromClipboard};
if (_text == "" && {isMultiplayer}) exitWith {[localize "STR_axr_veh_import_mp"] call axr_veh_fnc_message};
_text = trim _text;
private _record = createHashMap;
// a cut text would make the game report a script error
private _chars = toArray _text;
if (_text select [0, 2] == "[[" && {_text select [count _text - 2] == "]]"} && {({_x == 91} count _chars) == ({_x == 93} count _chars)}) then {
    private _data = parseSimpleArray _text;
    if (!isNil "_data" && {_data isEqualType []}) then {_record = [_data] call axr_veh_fnc_check};
};
if (_record isEqualTo createHashMap) exitWith {[localize "STR_axr_veh_import_bad"] call axr_veh_fnc_message};
["take", _record] call axr_veh_fnc_loadouts;
