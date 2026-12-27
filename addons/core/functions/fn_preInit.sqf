/*
 * XEH preInit (every mission start, also the 3DEN preview and the main menu world).
 * Nothing here reads the class tree: the index comes from preStart.
 */
axr_active = false;
axr_indexLazy = false;
axr_conflict = call axr_fnc_conflict;
if (axr_conflict isNotEqualTo []) exitWith {};

private _index = uiNamespace getVariable "axr_index";
if (isNil "_index") then {
    if (hasInterface) then {
        // preStart did not run (e.g. the mod was built without the preStart handler): build now, once
        _index = call axr_fnc_buildIndex;
        call axr_fnc_autoBuild;
    } else {
        // dedicated server / headless client: empty until the first lookup (axr_fnc_indexNeed)
        _index = createHashMapFromArray [["models", createHashMap], ["classSeq", createHashMap], ["seqRec", []], ["seqKey", []]];
        axr_indexLazy = true;
    };
};
axr_models = _index get "models";
axr_classSeq = _index get "classSeq";
axr_seqRec = _index get "seqRec";
axr_seqKey = _index getOrDefault ["seqKey", []];
axr_emptyMap = createHashMap;
axr_autoActive = createHashMap;   // filled by axr_fnc_autoApply once the settings are known
axr_groupRx = "";
axr_cacheStamp = "";
axr_ars = createHashMap;          // state of the open Arsenal
axr_lo = createHashMap;           // state of the open loadout screen
axr_cat = createHashMap;          // state of the open catalogue
axr_layout = [[]] call axr_fnc_layoutClean;
axr_sortFilling = false;
axr_sortDirty = [false, false];   // axr_fnc_sortFix   // fn_layoutClean
axr_hasAce = isClass (configFile >> "CfgPatches" >> "ace_arsenal");

// [tab button IDC, key in ace_arsenal_virtualItems, sub key, index in ace_arsenal_currentItems, root, name]
axr_meta = [
    [2002, 0, 0, 0, "CfgWeapons", "PrimaryWeapon"],
    [2006, 0, 1, 1, "CfgWeapons", "SecondaryWeapon"],
    [2004, 0, 2, 2, "CfgWeapons", "Handgun"],
    [2008, 3, -1, 3, "CfgWeapons", "Headgear"],
    [2010, 4, -1, 4, "CfgWeapons", "Uniform"],
    [2012, 5, -1, 5, "CfgWeapons", "Vest"],
    [2014, 6, -1, 6, "CfgVehicles", "Backpack"],
    [2016, 7, -1, 7, "CfgGlasses", "Goggles"],
    [2018, 8, -1, 8, "CfgWeapons", "Nvg"],
    [2020, 9, -1, 9, "CfgWeapons", "Binoculars"]
];

call axr_fnc_settings;
call axr_fnc_compat;
call axr_fnc_autoApply;
axr_active = true;

if (axr_hasAce) then {
    ["ace_arsenal_displayOpened", {_this call axr_fnc_arsenalOpened}] call CBA_fnc_addEventHandler;
    ["ace_arsenal_displayClosed", {_this call axr_fnc_arsenalClosed}] call CBA_fnc_addEventHandler;
    ["ace_arsenal_leftPanelFilled", {_this call axr_fnc_leftFilled; [_this select 0, false] call axr_fnc_sortRows}] call CBA_fnc_addEventHandler;
    ["ace_arsenal_displayStats", {_this call axr_fnc_statPlace}] call CBA_fnc_addEventHandler;
    ["ace_arsenal_rightPanelFilled", {_this call axr_fnc_rightFilled; [_this select 0, true] call axr_fnc_sortRows}] call CBA_fnc_addEventHandler;
    ["ace_arsenal_loadoutsDisplayOpened", {
        _this call axr_fnc_loOpen;
        // the loadout screen checks items against the full list (Arsenal Extended does the same)
        if (!isNil {axr_ars get "initial"}) then {
            ace_arsenal_virtualItems = axr_ars get "initial";
            axr_ars set ["loadouts", true];
            call axr_fnc_hideAll;
            call axr_fnc_rowIcons;
        };
    }] call CBA_fnc_addEventHandler;
    ["ace_arsenal_loadoutsDisplayClosed", {
        call axr_fnc_loClose;
        if (axr_ars getOrDefault ["loadouts", false]) then {
            axr_ars set ["loadouts", false];
            // the full list does not know what was put on since the Arsenal opened (a hidden option is in no list of ACE's):
            // ACE adds every worn item it does not hold, without a row it would select <Empty> and take the item off
            [] call ace_arsenal_fnc_updateUniqueItemsList;
            [false] call axr_fnc_filterVirtual;
        };
    }] call CBA_fnc_addEventHandler;
};

if (axr_hasAce) then {
    ["ace_arsenal_loadoutsTabChanged", {call axr_fnc_loTab}] call CBA_fnc_addEventHandler;
    ["ace_arsenal_loadoutsListFilled", {call axr_fnc_loFilled}] call CBA_fnc_addEventHandler;
    ["ace_arsenal_onLoadoutSave", {call axr_fnc_loSaved}] call CBA_fnc_addEventHandler;
};

// loadouts saved with texture options (CBA extended loadouts), as Arsenal Extended does
["CBA_loadoutSet", {
    params ["_unit", "", "_extendedInfo"];
    private _textureOptions = _extendedInfo getOrDefault ["aceax_textureOptions", []];
    if (_textureOptions isNotEqualTo []) then {
        [_unit, _textureOptions, false] call aceax_gearinfo_fnc_setTextureOptions;
    };
}] call CBA_fnc_addEventHandler;
["CBA_loadoutGet", {
    params ["_unit", "", "_extendedInfo"];
    _extendedInfo set ["aceax_textureOptions", [_unit, false] call aceax_gearinfo_fnc_getTextureOptions];
}] call CBA_fnc_addEventHandler;

if (is3DEN) then {
    all3DENEntities params ["_objects"];
    {
        private _attr = _x get3DENAttribute "aceax_textureOptions";
        if (count _attr == 1 && {_attr isNotEqualTo [""]} && {(_attr select 0) isEqualType ""}) then {
            [_x, _attr select 0, false] call aceax_gearinfo_fnc_setTextureOptions;
        };
    } forEach _objects;
};
