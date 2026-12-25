/*
 * axr_fnc_catTab - another tab of the catalogue.
 * Arguments: 0: mod key <STRING>, "" = all
 */
params [["_mod", "", [""]]];
if (count axr_cat == 0) exitWith {};
if (_mod isEqualTo (axr_cat get "mod")) exitWith {};
axr_cat set ["mod", _mod];
["show"] call axr_fnc_catTabs;
["top"] call axr_fnc_catList;
