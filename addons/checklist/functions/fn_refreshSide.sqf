// Refills one side so the filter (re)applies, then re-applies the searches of the refilled panels
// (ACE's handleSearchbar does not refill when the text is unchanged, it only deletes non-matching rows).
// Params: 0: display, 1: side <NUMBER>
params ["_display", "_side"];
if (isNull _display || {!isNull findDisplay 1127002}) exitWith {}; // loadouts screen: ACE refills on its close

private _var = ["ace_arsenal_currentLeftPanel", "ace_arsenal_currentRightPanel"] select _side;
private _idc = missionNamespace getVariable [_var, -1];
if !(_idc isEqualType 0) exitWith {};
private _tab = _display displayCtrl _idc;
if (isNull _tab) exitWith {};

if (_side == 0) then {
    // also refills the right panel through ACE's re-selection of the equipped item
    [_display, _tab, false] call ace_arsenal_fnc_fillLeftPanel;
} else {
    [_display, _tab, false] call ace_arsenal_fnc_fillRightPanel;
};

{
    _x params ["_searchIDC", "_panelVar"];
    private _search = _display displayCtrl _searchIDC;
    private _panel = missionNamespace getVariable [_panelVar, -1];
    if (ctrlText _search != "" && {_panel isEqualType 0} && {_panel != -1}) then {
        [_display, _search, false] call ace_arsenal_fnc_handleSearchbar;
    };
} forEach ([[18, "ace_arsenal_currentLeftPanel"], [19, "ace_arsenal_currentRightPanel"]] select [_side, 2]);
