/*
 * axr_fnc_iconInset - room for the three squares (axr_fnc_rowIcons) left of the pictures of an item list. With the
 * setting on, the list starts a little further right, so that the squares stand in the middle between the edge and the
 * pictures (Mia 2026-12-24); all rows alike. The container list has that room by itself.
 * Arguments: 0: IDC of the list <NUMBER>
 * Return: [the list's shift <NUMBER> screen, square <NUMBER> pixels, gap beside it <NUMBER> pixels, its left edge from the unshifted list <NUMBER> pixels]
 */
params [["_idc", 13, [0]]];
private _rowH = ([_idc] call axr_fnc_listMetrics) select 2;
if (!axr_showIcon || {_rowH <= 0}) exitWith {[0, 0, 0, 0]};
private _sq = (round (0.13 * _rowH / pixelH)) max 2;
private _gap = (round (1.25 * _sq)) max 3;
private _margin = floor (0.0078 / pixelW + 0.01);   // before a picture, by the engine
if (_idc == 15) exitWith {
    // the first column, as axr_fnc_tableFit places it
    private _orig = (axr_ars getOrDefault ["right", createHashMap]) getOrDefault ["orig15", [0, 0, 0, 0]];
    private _room = _margin + 0.07 * ((_orig select 2) - 0.0202) / pixelW;
    [0, _sq, round ((_room - _sq) / 2), round ((_room - _sq) / 2)]
};
[((2 * _gap + _sq - _margin) max 0) * pixelW, _sq, _gap, _gap]
