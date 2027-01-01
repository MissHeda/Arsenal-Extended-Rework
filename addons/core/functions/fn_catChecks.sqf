/*
 * axr_fnc_catChecks - the checklist in the catalogue (Mia 2026-12-27): while its sorting is "Sort by checklist", the field "Mods (x/y)" with
 * the same entries as in the Arsenal stands in the place of "Descending / Ascending". The state is the checklist's own (axr_cl_*), a tick
 * counts in the Arsenal too. axr_cl_fnc_onListSel does the ticking and calls "changed" here instead of filling ACE's lists.
 * Arguments: 0: what <STRING> "make" (window built) | "field" (another sorting: which of the two fields) | "toggle" | "open" | "close"
 *            | "changed" (ticks or options)  1: sides changed <ARRAY of NUMBER> (for "changed")
 */
params [["_what", "field", [""]], ["_sides", [], [[]]]];
private _cat = axr_cat;
if (count _cat == 0 || {(_cat get "side") == "veh"} || {isNil "axr_cl_fnc_isActive"} || {isNil "axr_cl_sortClass"}) exitWith {};
private _display = _cat get "display";
private _side = parseNumber ((_cat get "side") == "right");
private _dirBox = _cat get "dirBox";
private _field = _cat getOrDefault ["checkField", []];
private _list = _display getVariable ["axr_cl_list", controlNull];
private _on = ((_cat get "sort") find axr_cl_sortClass) == 0;

switch (_what) do {
    case "make": {
        axr_cl_listSide = -1;
        _display setVariable ["axr_cl_fields", []];
        if (([_cat get "side"] call axr_fnc_catSorts) findIf {((_x select 0) find axr_cl_sortClass) == 0} < 0) exitWith {};
        (ctrlPosition _dirBox) params ["_x0", "_y0", "_w", "_h"];
        private _arrowW = _h * pixelW / pixelH;
        _field = ["axr_checklist_back", "axr_checklist_arrow", "axr_checklist_button"] apply {_display ctrlCreate [_x, -1]};
        {
            _x ctrlSetPosition ([[_x0, _y0, _w, _h], [_x0 + _w - _arrowW, _y0, _arrowW, _h], [_x0, _y0, _w, _h]] select _forEachIndex);
            _x ctrlCommit 0;
        } forEach _field;
        (_field select 1) ctrlEnable false;
        private _button = _field select 2;
        _button ctrlSetTooltip localize "STR_axr_checklist_buttonTooltip";
        _button ctrlAddEventHandler ["ButtonClick", {["toggle"] call axr_fnc_catChecks}];
        _cat set ["checkField", _field];
        // axr_cl_fnc_updateButtons writes the third control of each side
        private _none = [controlNull, controlNull, controlNull];
        _display setVariable ["axr_cl_fields", [[_field, _none], [_none, _field]] select _side];
        if (isNil "axr_cl_mods") then {call axr_cl_fnc_buildModList};
        [_display] call axr_cl_fnc_updateButtons;
        ["field"] call axr_fnc_catChecks;
    };
    case "field": {
        if (_field isEqualTo []) exitWith {};
        {_x ctrlShow _on} forEach _field;
        _dirBox ctrlShow !_on;
        if (_on) then {_cat set ["up", axr_cl_ascending select _side]} else {
            ["close"] call axr_fnc_catChecks;
            if (lbCurSel _dirBox >= 0) then {_cat set ["up", (_dirBox lbValue lbCurSel _dirBox) == 0]};
        };
    };
    case "toggle": {
        [["open", "close"] select (axr_cl_listSide >= 0)] call axr_fnc_catChecks;
    };
    case "open": {
        if (_field isEqualTo [] || {!_on}) exitWith {};
        // made anew each time: the control made last lies over the tiles and the tabs of the mods
        if (!isNull _list) then {ctrlDelete _list};
        call axr_cl_fnc_buildModList;
        axr_cl_listSide = _side;
        axr_cl_dragLock = -1;
        _list = _display ctrlCreate ["axr_checklist_list", -1];
        _display setVariable ["axr_cl_list", _list];
        [_list] call axr_cl_fnc_fillList;
        [_display] call axr_cl_fnc_updateButtons;
        (ctrlPosition (_cat get "sortBox")) params ["_x0", "_y0", "", "_h"];
        (ctrlPosition _dirBox) params ["_dx", "", "_dw"];
        private _rowH = 6 * (_cat get "unit") * pixelH;
        _list ctrlSetPosition [_x0, _y0 + _h, _dx + _dw - _x0, ((lbSize _list + 0.5) * _rowH) min (0.7 * ((_cat get "gridPos") select 3))];
        _list ctrlCommit 0;
        _list ctrlAddEventHandler ["LBSelChanged", {call axr_cl_fnc_onListSel}];
        _list ctrlAddEventHandler ["KeyDown", {(_this select 1) in [200, 208, 201, 209, 199, 207, 203, 205, 57, 28, 156]}];
        _list ctrlAddEventHandler ["MouseButtonUp", {axr_cl_dragLock = -1}];
        _list ctrlAddEventHandler ["KillFocus", {
            // a click on the list or on its field is theirs
            private _parts = [_this select 0, (axr_cat getOrDefault ["checkField", []]) param [2, controlNull]];
            if (_parts findIf {!isNull _x && {[_x, getMousePosition] call axr_cl_fnc_isInside}} < 0) then {["close"] call axr_fnc_catChecks};
        }];
        _cat set ["focus", -1];   // the tiles do not take the keyboard back now
        ctrlSetFocus _list;
    };
    case "close": {
        axr_cl_listSide = -1;
        if (!isNull _list) then {_list ctrlShow false};
    };
    case "changed": {
        // ACE's lists are filled again when the catalogue closes (axr_fnc_catSearch)
        {if ([_x] call axr_cl_fnc_isActive) then {axr_cl_skipped set [_x, true]}} forEach _sides;
        if !(_side in _sides) exitWith {};
        private _data = axr_ars get ("catData" + (_cat get "side"));
        if (!isNil "_data") then {_data set ["orders", createHashMap]};
        if (_on) then {_cat set ["up", axr_cl_ascending select _side]};
        ["back"] call axr_fnc_catOver;
        ["list", ""] call axr_fnc_catChecked;
        ["text"] call axr_fnc_catOver;
        ["draw"] call axr_fnc_catTabs;
        ["top"] call axr_fnc_catList;
        if (axr_cl_listSide >= 0 && {!isNull _list}) then {ctrlSetFocus _list};
    };
};
