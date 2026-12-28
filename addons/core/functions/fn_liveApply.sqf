/*
 * axr_fnc_liveApply - a setting changed while the Arsenal is open: brings lists and panels in line at once.
 * Called by axr_fnc_tick, which compares the values every frame. That catches every source (our window, the server,
 * a mission script) and also works in 3DEN, where CBA raises no CBA_SettingChanged.
 * Arguments: 0: new values <ARRAY> (order: axr_fnc_tick)
 */
params ["_new"];
private _ars = axr_ars;
private _display = _ars get "display";
private _old = _ars getOrDefault ["setSig", _new];
private _tabIdc = missionNamespace getVariable ["ace_arsenal_currentLeftPanel", -1];
if (_tabIdc < 0) exitWith {};   // ACE has not filled the lists yet: next frame
_ars set ["setSig", _new];
[] call axr_fnc_catClose;   // its entries and tiles belong to the old settings
_old params ["_left0", "_checklist0", "_auto0", "_blackA0", "_blackG0", "_attachments0", "_container0", "_icon0", "_label0", "_size0", "_tick0", "_border0", "_stripes0", "_over0", "_white0"];
_new params ["_left1", "_checklist1", "_auto1", "_blackA1", "_blackG1", "_attachments1", "_container1", "_icon1", "_label1", "_size1", "_tick1", "_border1", "_stripes1", "_over1", "_white1"];

// in 3DEN CBA does not run the settings' own scripts (fn_settings)
if (axr_cacheStamp isNotEqualTo format ["%1|%2|%3|%4", _auto1, _blackA1, _blackG1, _white1]) then {call axr_fnc_autoApply};

private _list = _display displayCtrl 13;
if ([_icon0, _label0] isNotEqualTo [_icon1, _label1]) then {_ars set ["decorate", true]};

if ([_tick0, _border0, _stripes0] isNotEqualTo [_tick1, _border1, _stripes1]) then {
    {if (!isNil {(_ars get _x) get "rec"}) then {[_x] call axr_fnc_uiRefresh}} forEach ["left", "right"];
};
if (_size0 != _size1) then {
    // the values of the panels at once; the lists' rows have the height they got when the Arsenal opened
    {
        if (!isNil {(_ars get _x) get "rec"}) then {
            [_x] call axr_fnc_uiBuild;
            [_x] call axr_fnc_uiRefresh;
        };
    } forEach ["left", "right"];
};

private _items = missionNamespace getVariable ["ace_arsenal_currentItems", []];
private _fnc_search = {
    // the text in ACE's search bar keeps filtering the list
    params ["_idc", "_last"];
    private _text = ctrlText (_display displayCtrl _idc);
    if (_text != "" && {_text isEqualTo (missionNamespace getVariable [_last, ""])}) then {
        [_display, _display displayCtrl _idc, false] call ace_arsenal_fnc_handleSearchbar;
    };
};

private _grouping = [_left0, _auto0, _blackA0, _blackG0, _white0] isNotEqualTo [_left1, _auto1, _blackA1, _blackG1, _white1];
// the left list is filled again only when its grouping is or was on: without it every class has a row, and with a
// large mod filling the list again would block the game for a long time
if (_grouping && {_left0 || _left1}) exitWith {
    // both lists: ACE fills the right one again when the row of the left one is selected
    ["left"] call axr_fnc_uiShow;
    ["right"] call axr_fnc_uiShow;
    private _full = _ars get "initial";
    if (!isNil "_full") then {ace_arsenal_virtualItems = _full};
    // the full list does not know what was put on since the Arsenal opened: ACE adds every worn item it does not
    // hold as "unique" (without a row ACE would select <Empty> and take the item off)
    [] call ace_arsenal_fnc_updateUniqueItemsList;
    if (_left1) then {
        [false] call axr_fnc_filterVirtual;
    } else {
        {_ars deleteAt _x} forEach ["initial", "filtered"];
        {_ars deleteAt ("tab" + str (_x select 0))} forEach axr_meta;
        aceax_arsenal_filteredVirtualItems = ace_arsenal_virtualItems;
    };
    _ars set ["refilling", true];
    [_display, _display displayCtrl _tabIdc, false] call ace_arsenal_fnc_fillLeftPanel;
    _ars set ["refilling", false];
    [18, "ace_arsenal_lastSearchTextLeft"] call _fnc_search;
    [19, "ace_arsenal_lastSearchTextRight"] call _fnc_search;
    {(_ars get _x) set ["sig", ""]} forEach ["left", "right"];
    _ars set ["decorate", true];
};

// "Search overrides filter": a text in a search bar finds more or less
if (_over0 isNotEqualTo _over1 && {!isNil "axr_cl_thin"}) then {
    {if (ctrlText (_display displayCtrl _x) != "" && {[_forEachIndex] call axr_cl_fnc_isActive}) then {[_display, _forEachIndex] call axr_cl_fnc_refreshSide}} forEach [18, 19];
};

if (_checklist0 isNotEqualTo _checklist1) then {
    // only the sort menus: ACE checks the conditions of its sorts again (the checklist sort comes or goes)
    [_display, _display displayCtrl _tabIdc, _display displayCtrl 16, _display displayCtrl 161] call ace_arsenal_fnc_fillSort;
    private _rightIdc = missionNamespace getVariable ["ace_arsenal_currentRightPanel", -1];
    if (_rightIdc >= 0 && {ctrlShown (_display displayCtrl 17)}) then {
        [_display, _display displayCtrl _rightIdc, _display displayCtrl 17, _display displayCtrl 171] call ace_arsenal_fnc_fillSort;
    };
};

// auto-grouping, the whitelist and the blacklists group the right lists as well
if (_grouping || {[_attachments0, _container0] isNotEqualTo [_attachments1, _container1]}) then {
    // ACE shows a right list only for weapons, binoculars and containers, and only when one is worn
    private _tab = axr_meta findIf {(_x select 0) == _tabIdc && {(_x select 0) in [2002, 2004, 2006, 2010, 2012, 2014, 2020]}};
    private _rightIdc = missionNamespace getVariable ["ace_arsenal_currentRightPanel", -1];
    if (_tab < 0 || {_rightIdc < 0} || {(_items param [(axr_meta select _tab) select 3, ""]) isEqualTo ""}) exitWith {};
    ["right"] call axr_fnc_uiShow;
    [_display, _display displayCtrl _rightIdc, false] call ace_arsenal_fnc_fillRightPanel;
    [19, "ace_arsenal_lastSearchTextRight"] call _fnc_search;
    (_ars get "right") set ["sig", ""];
};
