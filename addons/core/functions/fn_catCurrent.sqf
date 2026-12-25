/*
 * axr_fnc_catCurrent - the class to mark when the catalogue opens: worn, mounted (its base class, as ACE's row has it)
 * or, for contents, the selected row.
 * Arguments: 0: side <STRING> "left" / "right"
 *            1: the item itself <BOOL> (default false: when it has no row, the class shown for its model)
 * Return: class <STRING>, "" for none
 */
params [["_side", "left", [""]], ["_itself", false, [false]]];
private _ars = axr_ars;
private _display = _ars getOrDefault ["display", displayNull];
if (isNull _display) exitWith {""};
private _left = missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1];
private _items = missionNamespace getVariable ["ace_arsenal_currentItems", []];
private _class = "";
private _list = _display displayCtrl 13;
if (_side == "right") then {
    private _panel = missionNamespace getVariable ["ace_arsenal_currentRightPanel", -1];
    if (_left in [2010, 2012, 2014]) then {
        _list = _display displayCtrl 15;
        private _row = lnbCurSelRow _list;
        if (_row >= 0 && {_row < (lnbSize _list) select 0}) then {_class = _list lnbData [_row, 0]};
    } else {
        _list = _display displayCtrl 14;
        private _weapon = [2002, 2006, 2004, 2020] find _left;
        private _slot = [26, 24, 22, 28, 3002, 3004] find _panel;
        if (_weapon < 0 || {_slot < 0}) exitWith {};
        _class = (_items param [18 + _weapon, []]) param [_slot, ""];
        if (_class isEqualType "" && {_class != ""} && {_slot < 4}) then {_class = _class call ace_arsenal_fnc_baseWeapon};
    };
} else {
    _class = switch (_left) do {
        case 2033: {missionNamespace getVariable ["ace_arsenal_currentFace", ""]};
        case 2035: {missionNamespace getVariable ["ace_arsenal_currentVoice", ""]};
        case 2037: {missionNamespace getVariable ["ace_arsenal_currentInsignia", ""]};
        default {
            private _index = (missionNamespace getVariable ["ace_arsenal_idxMap", axr_emptyMap]) getOrDefault [_left, -1];
            private _worn = if (_index < 0) then {""} else {_items param [_index, ""]};
            if (_left in [2002, 2004, 2006, 2020] && {_worn isEqualType ""} && {_worn != ""}) then {_worn = _worn call ace_arsenal_fnc_baseWeapon};
            _worn
        };
    };
};
if (isNil "_class" || {!(_class isEqualType "")}) exitWith {""};
if (_itself || {_class == ""} || {ctrlIDC _list == 15}) exitWith {_class};
([_side, _class] call axr_fnc_catRow) params ["_row"];
if (_row < 0) then {_class} else {_list lbData _row}
