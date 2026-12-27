// Arsenal Extended Rework - mod checklist: ACE Arsenal sort mode "by mod (checklist)" with a per-mod checklist.
// Moved here from BWSK Gear (addon bwsk_arsenal_filter). Plain config. Skips itself without ACE.
// While bwsk_arsenal_filter is still loaded this addon stays off (sort entry hidden, no handlers).
class CfgPatches {
    class axr_checklist {
        name = "Arsenal Extended Rework - Mod Checklist";
        author = "BWSK";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.18;
        requiredAddons[] = {"axr_core", "cba_main", "ace_common", "ace_arsenal"};
        skipWhenMissingDependencies = 1;
    };
};

class CfgFunctions {
    class axr_cl {
        tag = "axr_cl";
        class main {
            file = "\axr_checklist\functions";
            class preInit {};
            class placeSort {};
            class loadProfile {};
            class saveProfile {};
            class copySide {};
            class isActive {};
            class isOwnSort {};
            class isVanillaDir {};
            class dirInfo {};
            class configMod {};
            class sortStatement {};
            class applyDirection {};
            class selfTest {};
            class getModKey {};
            class buildModList {};
            class filterPanel {};
            class kept {};
            class refreshSide {};
            class onDisplayOpened {};
            class createControls {};
            class onDisplayClosed {};
            class onSortChanged {};
            class onFrame {};
            class syncUI {};
            class updateButtons {};
            class openList {};
            class closeList {};
            class isInside {};
            class fillList {};
            class updatePictures {};
            class onListSel {};
        };
    };
};

// CBA XEH instead of CfgFunctions preInit: same mechanism ACE uses, also runs in 3DEN.
class Extended_PreInit_EventHandlers {
    class axr_checklist {
        init = "call axr_cl_fnc_preInit";
    };
};

// The new sort entry. Foreign classes land at the end of ace_arsenal_sorts;
// axr_cl_fnc_placeSort moves it directly behind "Sort by mod" in every tab.
class ace_arsenal_sorts {
    class sortBase;
    class axr_sortChecklist: sortBase {
        scope = 2;
        displayName = "$STR_axr_checklist_sortChecklist";
        tabs[] = {{0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17}, {0,1,2,3,4,5,6,7}};
        statement = "_this call axr_cl_fnc_sortStatement";
        condition = "missionNamespace getVariable ['axr_cl_on', false] && {missionNamespace getVariable ['axr_enableChecklist', true]}";
    };
};

// Controls for ctrlCreate. Base classes from a3\3den (always loaded, ACE Arsenal uses them too).
class ctrlStatic;
class ctrlButton;
class ctrlListbox;

// Background of the "Mods (x/y)" field, looks like the ACE sort combos (RscCombo)
class axr_checklist_back: ctrlStatic {
    colorBackground[] = {0, 0, 0, 1};
};
class axr_checklist_arrow: ctrlStatic {
    style = 48;
    text = "\A3\ui_f\data\GUI\RscCommon\rsccombo\arrow_combo_ca.paa";
    colorText[] = {1, 1, 1, 1};
};
// Transparent button on top of background and arrow
class axr_checklist_button: ctrlButton {
    style = 0;
    colorBackground[] = {0, 0, 0, 0};
    colorBackgroundActive[] = {1, 1, 1, 0.15};
    colorFocused[] = {0, 0, 0, 0};
    colorShadow[] = {0, 0, 0, 0};
    font = "RobotoCondensed";
    shadow = 0;
    sizeEx = "5 * (pixelH * pixelGridNoUIScale * 0.25)";
    offsetPressedX = 0;
    offsetPressedY = 0;
    periodFocus = 0;
    periodOver = 0;
    text = "";
};
class axr_checklist_list: ctrlListbox {
    colorBackground[] = {0, 0, 0, 0.95};
    colorSelectBackground[] = {1, 1, 1, 0.15};
    colorSelectBackground2[] = {1, 1, 1, 0.15};
    font = "RobotoCondensed";
    shadow = 0;
    sizeEx = "5 * (pixelH * pixelGridNoUIScale * 0.25)";
    rowHeight = "6 * (pixelH * pixelGridNoUIScale * 0.25)";
};

// Row height of ACE's item lists: the pictures fill the row (setting axr_imageScale, 1 = ACE's own 7 grid).
// No command changes it at run time: it is read here when the display is created.
// In whole pixels: the engine rounds a row (33.6 to 34), marks and scroll position would drift away from the rows.
#define AXR_ROW "(round (7 * (missionNamespace getVariable ['axr_imageScale', 1.2]) * pixelGridNoUIScale * 0.25)) * pixelH"
// The engine makes no row lower than sizeEx (ACE: 7 grid): below 100 % it has to shrink with the row. The letters keep the size of ACE's setting.
#define AXR_SIZE "(7 * pixelGridNoUIScale * 0.25 * pixelH) min ((round (7 * (missionNamespace getVariable ['axr_imageScale', 1.2]) * pixelGridNoUIScale * 0.25)) * pixelH)"
class RscListBox;
class RscListNBox;
class ace_arsenal_display {
    class controls {
        // axr_fnc_rowEnds draws the + itself; for an item that does not fit the engine's kept a dark field, which cut the bright bar
        class ArrowLeft;
        class ArrowRight: ArrowLeft {
            colorBackgroundDisabled[] = {0, 0, 0, 0};
        };
        class leftTabContent: RscListBox {
            rowHeight = AXR_ROW;
            sizeEx = AXR_SIZE;
        };
        class rightTabContent: leftTabContent {
            rowHeight = AXR_ROW;
            sizeEx = AXR_SIZE;
        };
        class rightTabContentListnBox: RscListNBox {
            rowHeight = AXR_ROW;
            sizeEx = AXR_SIZE;
        };
    };
};
// Loadout screen (axr_fnc_loOpen): higher rows, so the pictures of a loadout can be told apart
class ctrlControlsGroupNoScrollbars;
class ace_arsenal_loadoutsDisplay {
    class controls {
        class centerBox: ctrlControlsGroupNoScrollbars {
            class controls {
                class contentPanel: RscListNBox {
                    rowHeight = "([7, 10] select (missionNamespace getVariable ['axr_enableLoadouts', false] && {missionNamespace getVariable ['axr_active', false]})) * (pixelH * pixelGridNoUIScale * 0.25)";
                };
            };
        };
    };
};
