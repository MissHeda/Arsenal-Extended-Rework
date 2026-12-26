/*
 * axr_fnc_catDraw - puts the tiles where the scroll position wants them. A tile that left at one end comes in again at the
 * other: row r of the list always uses row (r mod rows) of the tiles, so only what is new gets another picture and name.
 * Arguments: 0: fill every tile again <BOOL> (default false)
 */
params [["_all", false, [false]]];
private _cat = axr_cat;
if (count _cat == 0) exitWith {};
private _entries = _cat get "entries";
private _shown = _cat get "shown";
private _own = _cat get "own";
private _tiles = _cat get "tiles";
private _cols = _cat get "cols";
private _rows = _cat get "rows";
private _rowH = _cat get "rowH";
private _tileW = _cat get "tileW";
private _tileH = _cat get "tileH";
private _picH = _cat get "picH";
private _nameH = _cat get "nameH";
private _u = _cat get "unit";
private _mark = _cat get "mark";
private _wraps = _cat get "wraps";
private _cargo = _cat get "cargo";
private _margin = round (1.5 * _u);
private _pad = round (2 * _u);
private _step = 2 * ((round (0.8 * _u)) max 2);
private _size = 4.5 * _u * pixelH;
private _lineH = round (4.7 * _u);
private _pos = round (_cat get "scroll");
private _first = floor (_pos / _rowH);
private _worn = _cat get "wornCls";   // of contents: nil, nothing is worn there
private _hasWorn = !isNil "_worn";
private _thick = (round (0.5 * _u)) max 2;
private _framed = false;
private _ticked = false;
(_cat get "badge") params ["_badge", "_tick"];
// four strips along the edges of a tile
private _fnc_frame = {
    private _strips = _this;
    private _x0 = (_c * (_tileW + (_cat get "gap"))) * pixelW;
    private _y0 = _y * pixelH;
    private _w = _tileW * pixelW;
    private _h = _tileH * pixelH;
    private _tw = _thick * pixelW;
    private _th = _thick * pixelH;
    private _places = [[_x0, _y0, _w, _th], [_x0, _y0 + _h - _th, _w, _th], [_x0, _y0, _tw, _h], [_x0 + _w - _tw, _y0, _tw, _h]];
    {
        _x ctrlSetPosition (_places select _forEachIndex);
        _x ctrlCommit 0;
    } forEach _strips;
};
for "_r" from _first to _first + _rows - 1 do {
    private _y = _r * _rowH - _pos;
    for "_c" from 0 to _cols - 1 do {
        private _tile = _tiles select ((_r mod _rows) * _cols + _c);
        _tile params ["_plate", "_picture", "_name", "_marks", "_amountCtrl", "_hit", "_was", "_wasY", "_nameY", "_hasPic", "_hasMarks", "_hasAmount", "_wasChosen"];
        private _k = _r * _cols + _c;
        if (_k >= count _shown) then {
            if (_was != -1) then {
                {_x ctrlShow false} forEach ([_plate, _picture, _name, _amountCtrl, _hit] + _marks);
                _tile set [6, -1];
            };
            continue;
        };
        private _index = _shown select _k;
        if (_all || {_was != _index}) then {
            private _entry = _entries select _index;
            private _grey = _entry select 8;
            (_own getOrDefault [_index, _entry]) params ["_cls", "_text", "_path", "", "_mod", "_options", "", "", "", "_amount"];
            private _file = [_path] call axr_fnc_catPicture;
            _hasPic = _picH > 0 && {_file != ""};
            _hasMarks = _options;
            _hasAmount = _cargo && {_amount > 0};
            private _lines = _wraps getOrDefaultCall [_text, {[_text, _tileW * pixelW, _size, 2] call axr_fnc_catWrap}, true];
            _nameY = if (_hasPic) then {_pad + _picH + round _u} else {round ((_tileH - _lineH * count _lines) / 2)};
            if (_hasPic) then {
                _picture ctrlSetText _file;
                _picture ctrlSetTextColor [1, 1, 1, [1, 0.35] select _grey];
            };
            _name ctrlSetText (_lines joinString endl);
            _name ctrlSetTextColor [1, 1, 1, [1, 0.35] select _grey];
            if (_hasAmount) then {_amountCtrl ctrlSetText str _amount};
            private _tip = [_text, _cls] select {_x != ""};
            if (_hasWorn && {_cls == _worn}) then {_tip pushBack localize "STR_axr_cat_worn"};
            _hit ctrlSetTooltip (_tip joinString "\n");
            {_x ctrlShow true} forEach [_plate, _name, _hit];
            _picture ctrlShow _hasPic;
            {_x ctrlShow _hasMarks} forEach _marks;
            if (!isNull _amountCtrl) then {_amountCtrl ctrlShow _hasAmount};
            {_tile set [6 + _forEachIndex, _x]} forEach [_index, _y, _nameY, _hasPic, _hasMarks, _hasAmount];
            _wasY = -1e9;   // place all of it
        };
        if (_y != _wasY) then {
            _tile set [7, _y];
            {
                _x params ["_ctrl", "_dy"];
                _ctrl ctrlSetPositionY ((_y + _dy) * pixelH);
                _ctrl ctrlCommit 0;
            } forEach [[_plate, 0], [_hit, 0], [_name, _nameY]];
            if (_hasPic) then {
                _picture ctrlSetPositionY ((_y + _pad) * pixelH);
                _picture ctrlCommit 0;
            };
            if (_hasMarks) then {
                {
                    _x ctrlSetPositionY ((_y + _margin + _forEachIndex * _step) * pixelH);
                    _x ctrlCommit 0;
                } forEach _marks;
            };
            if (_hasAmount) then {
                _amountCtrl ctrlSetPositionY ((_y + round (0.5 * _u)) * pixelH);
                _amountCtrl ctrlCommit 0;
            };
        };
        private _chosen = _index == _mark;
        if (_chosen isNotEqualTo _wasChosen) then {
            _tile set [12, _chosen];
            _plate ctrlSetBackgroundColor ([[0.24, 0.24, 0.24, 1], [0.4, 0.4, 0.4, 1]] select _chosen);
        };
        if (_chosen) then {
            _framed = true;
            (_cat get "frame") call _fnc_frame;
        };
        // the worn item: a tick in its corner, as long as the tile shows that very class
        if (_hasWorn && {((_own getOrDefault [_index, _entries select _index]) select 0) == _worn}) then {
            _ticked = true;
            private _side = round (7 * _u);
            private _tx = _c * (_tileW + (_cat get "gap")) + _tileW - _side - _margin;
            private _in = round _u;
            _badge ctrlSetPosition [_tx * pixelW, (_y + _margin) * pixelH, _side * pixelW, _side * pixelH];
            _tick ctrlSetPosition [(_tx + _in) * pixelW, (_y + _margin + _in) * pixelH, (_side - 2 * _in) * pixelW, (_side - 2 * _in) * pixelH];
        };
    };
};
if (!_framed) then {
    {
        _x ctrlSetPosition [0, 0, 0, 0];
        _x ctrlCommit 0;
    } forEach (_cat get "frame");
};
{
    _x ctrlShow _ticked;
    if (!_ticked) then {_x ctrlSetPosition [0, 0, 0, 0]};
    _x ctrlCommit 0;
} forEach [_badge, _tick];
// scroll bar, only when there is more than fits
private _max = _cat get "max";
private _thumb = _cat get "thumb";
{_x ctrlShow (_max > 0)} forEach [_cat get "track", _thumb, _cat get "barHit"];
if (_max > 0) then {
    (_cat get "barPos") params ["_bx", "_by", "_bw", "_bh"];
    private _thumbH = _cat get "thumbH";
    _thumb ctrlSetPosition [_bx, _by + (_bh - _thumbH) * _pos / _max, _bw, _thumbH];
    _thumb ctrlCommit 0;
};
