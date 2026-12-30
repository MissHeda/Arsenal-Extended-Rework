/*
 * axr_veh_fnc_bar - places the buttons at the bottom and the message above them: in the middle of the screen, as in ACE's Arsenal, with the same
 * distance to both lists. Long texts get smaller; much too narrow for them (4:3): the whole room between the lists. Called once by axr_veh_fnc_onLoad.
 * In ACE's test mission there is no Cancel, the switch at the top leads back. It gets no width instead of only being hidden: ctrlShow true on the
 * group (axr_veh_fnc_hide) shows everything in it again.
 */
if (isNil "axr_veh_s") exitWith {};
private _s = axr_veh_s;
private _display = _s get "display";
private _group = _display displayCtrl 10;
private _gw = pixelW * pixelGridNoUIScale * 0.25;
private _gh = pixelH * pixelGridNoUIScale * 0.25;
private _idcs = [1002, 1003, 1004, 1005, 1007, 1001];
if ((_s get "mode") == "mission") then {
    _idcs = _idcs - [1007];
    private _cancel = _group controlsGroupCtrl 1007;
    _cancel ctrlEnable false;
    _cancel ctrlSetPosition [0, 0, 0, 0];
    _cancel ctrlCommit 0;
    _cancel ctrlShow false;
};
private _n = count _idcs;
// the widest text, with the edges the engine leaves free
private _text = 0;
{
    private _ctrl = _group controlsGroupCtrl _x;
    _ctrl ctrlSetText toUpper ctrlText _ctrl;
    _text = _text max ctrlTextWidth _ctrl;
} forEach _idcs;
// 93 grid units on the left and 113 on the right belong to lists and tabs; a gap is a hundredth of the row, as ACE's
private _x0 = safeZoneX + 113 * _gw;
private _w = safeZoneW - 226 * _gw;
private _part = (1 - (_n + 1) / 100) / _n;
if (_w * _part < 0.75 * _text) then {
    _x0 = safeZoneX + 93 * _gw;
    _w = safeZoneW - 206 * _gw;
};
private _one = _w * _part;
_group ctrlSetPositionX _x0;
_group ctrlSetPositionW _w;
_group ctrlCommit 0;
{
    private _ctrl = _group controlsGroupCtrl _x;
    _ctrl ctrlSetPositionX (_w / 100 + _forEachIndex * (_one + _w / 100));
    _ctrl ctrlSetPositionW _one;
    if (_text > _one) then {_ctrl ctrlSetFontHeight (5 * _gh * ((_one / _text) max 0.6))};
    _ctrl ctrlCommit 0;
} forEach _idcs;
private _message = _display displayCtrl 9;
_message ctrlSetPositionX _x0;
_message ctrlSetPositionW _w;
_message ctrlCommit 0;
// a narrow screen: the box with the values goes below the switch at the top
private _space = _s getOrDefault ["space", []];
if (_space isNotEqualTo []) then {
    (ctrlPosition (_space select 0)) params ["_sx", "_sy", "", "_sh"];
    private _stats = _display displayCtrl 51;
    private _pos = ctrlPosition _stats;
    if ((_pos select 0) + (_pos select 2) > _sx - _gw) then {
        _stats ctrlSetPositionY (_sy + _sh + _gh);
        _stats ctrlCommit 0;
    };
};
