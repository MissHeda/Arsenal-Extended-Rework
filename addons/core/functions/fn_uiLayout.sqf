/*
 * axr_fnc_uiLayout - places the controls of a panel and sizes list and panel.
 * Measures as in Arsenal Extended: header 12 grid, title 6, four values per row (20 x 10 grid), text box 8,
 * 2 grid between blocks; the panel is at most 120 grid (and at most half the list) high, the rest scrolls.
 * Values that do not match a block's filter text are hidden and the block closes up.
 * Arguments: 0: side <STRING>
 */
params ["_side"];
private _st = axr_ars get _side;
private _group = _st get "group";
private _list = _st get "list";
private _orig = _st get "orig";
private _gw = pixelW * pixelGridNoUIScale * 0.25;
private _gh = pixelH * pixelGridNoUIScale * 0.25;
if (!finite _gw || {!finite _gh} || {_gh <= 0}) exitWith {};

if (isNil {_st get "rec"}) exitWith {
    _list ctrlSetPosition _orig;
    _list ctrlCommit 0;
    _group ctrlShow false;
    _group ctrlSetPosition [_orig select 0, (_orig select 1) + (_orig select 3), _orig select 2, 0];
    _group ctrlCommit 0;
    _st set ["height", 0];
    if (_side == "left") then {aceax_arsenal_adjustedHeight = 0};
};

private _y = 12;
{
    _x params ["_title", "_filter", "_cells", "_edit", "_needle"];
    _title ctrlSetPosition [0, _y * _gh];
    _title ctrlCommit 0;
    if (!isNull _filter) then {
        _filter ctrlSetPosition [45 * _gw, _y * _gh];
        _filter ctrlCommit 0;
    };
    _y = _y + 6;
    if (!isNull _edit) then {
        _edit ctrlSetPosition [0, _y * _gh];
        _edit ctrlCommit 0;
        _y = _y + 8;
    } else {
        private _col = 0;
        {
            _x params ["_picture", "_check", "_button", "_text"];
            private _show = _needle == "" || {_needle in _text};
            {
                _x ctrlShow _show;
                if (_show) then {
                    _x ctrlSetPosition [_col * 20 * _gw, _y * _gh];
                    _x ctrlCommit 0;
                };
            } forEach [_picture, _check, _button];
            if (_show) then {
                _col = _col + 1;
                if (_col == 4) then {
                    _col = 0;
                    _y = _y + 10;
                };
            };
        } forEach _cells;
        if (_col != 0) then {_y = _y + 10};
    };
    _y = _y + 2;
} forEach (_st get "blocks");

private _height = ((_y + 1) min 120) min (0.5 * (_orig select 3) / _gh);
_st set ["height", _height];
if (_side == "left") then {aceax_arsenal_adjustedHeight = _height};
_list ctrlSetPosition [_orig select 0, _orig select 1, _orig select 2, (_orig select 3) - (_height + 4) * _gh];
_list ctrlCommit 0;
_group ctrlSetPosition [_orig select 0, (_orig select 1) + (_orig select 3) - _height * _gh, _orig select 2, _height * _gh];
_group ctrlShow true;
_group ctrlCommit 0;
