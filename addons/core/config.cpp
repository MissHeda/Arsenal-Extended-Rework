// Arsenal Extended Rework - core: all code, settings, UI classes.
// Plain config, no CBA macro framework. GW / GH are the ACE Arsenal grid (pixel grid * 0.25).
#define GW (pixelW * pixelGridNoUIScale * 0.25)
#define GH (pixelH * pixelGridNoUIScale * 0.25)
#define QQ(x) #x
#define GWS(n) QQ(n * (pixelW * pixelGridNoUIScale * 0.25))
#define GHS(n) QQ(n * (pixelH * pixelGridNoUIScale * 0.25))

class CfgPatches {
    class axr_core {
        name = "Arsenal Extended Rework - Core";
        author = "BWSK";
        requiredVersion = 2.14;
        requiredAddons[] = {"cba_main", "cba_xeh", "cba_settings"};
        units[] = {};
        weapons[] = {};
        version = "1.0.0";
        versionStr = "1.0.0";
        versionAr[] = {1, 0, 0};
    };
};

class CfgFunctions {
    class axr {
        class core {
            file = "\axr_core\functions";
            // start-up
            class preStart {};
            class preInit {};
            class postInit {};
            class settings {};
            class conflict {};
            class compat {};
            class log {};
            // data
            class buildIndex {};
            class validWeapon {};
            class modelOf {};
            class tupleOf {};
            class find {};
            class modelDef {};
            class options {};
            class wild {};
            // auto-detection
            class autoBuild {};
            class autoApply {};
            class dumpAuto {};
            // Arsenal
            class arsenalOpened {};
            class arsenalClosed {};
            class filterVirtual {};
            class leftFilled {};
            class leftSync {};
            class rightFilled {};
            class rightSync {};
            class tick {};
            class uiShow {};
            class uiBuild {};
            class uiLayout {};
            class uiRefresh {};
            class uiClick {};
            class uiPick {};
            class uiHint {};
            class uiFold {};
            class layoutClean {};
            class layoutLimits {};
            class layoutWidth {};
            class layoutGrip {};
            class gripExit {};
            class layoutDragTo {};
            class dragIcon {};
            class layoutDrag {};
            class layoutReset {};
            class blocker {};
            // settings window in the Arsenal
            class setOpen {};
            class setRefresh {};
            class setToggle {};
            class setWrite {};
            class setFlush {};
            class setKeep {};
            class setText {};
            class setBroad {};
            class setSource {};
            class liveApply {};
            // in-game menu
            class ingameActions {};
            class ingameChildren {};
            class ingameChange {};
            // diagnostics
            class validate {};
            class selfTest {};
        };
    };
};

class Extended_PreStart_EventHandlers {
    class axr_core {
        init = "call compile preprocessFileLineNumbers '\axr_core\functions\fn_preStart.sqf'";
    };
};
class Extended_PreInit_EventHandlers {
    class axr_core {
        init = "call axr_fnc_preInit";
    };
};
class Extended_PostInit_EventHandlers {
    class axr_core {
        init = "call axr_fnc_postInit";
    };
};

// ---------------------------------------------------------------------------------------------
// Controls created at run time inside the ACE Arsenal display (nothing of ace_arsenal_display is patched)
class RscText;
class RscPicture;
class RscPictureKeepAspect;
class RscEdit;
class RscCheckBox;
class RscButton;

class axr_ui_label: RscText {
    shadow = 0;
    text = "";
    x = 0;
    y = 0;
    w = GWS(80);
    h = GHS(7);
    sizeEx = GHS(7);
};
class axr_ui_author: axr_ui_label {
    y = GHS(7);
    h = GHS(5);
    sizeEx = GHS(4);
};
class axr_ui_title: RscText {
    shadow = 0;
    text = "";
    x = 0;
    y = 0;
    w = GWS(80);
    h = GHS(5);
    sizeEx = GHS(5);
};
class axr_ui_image: RscPicture {
    text = "";
    x = 0;
    y = 0;
    w = GWS(19.5);
    h = GHS(10);
    colorBackground[] = {0, 0, 0, 1};
    style = 144;
    tileH = 0.5128;
    tileW = 1;
};
class axr_ui_imageSquare: RscPictureKeepAspect {
    text = "";
    x = 0;
    y = 0;
    w = GWS(19.5);
    h = GHS(10);
    colorBackground[] = {0, 0, 0, 1};
};
class axr_ui_edit: RscEdit {
    text = "";
    x = 0;
    y = 0;
    w = GWS(80);
    h = GHS(8);
    sizeEx = GHS(5);
};
class axr_ui_check: RscCheckBox {
    x = 0;
    y = 0;
    w = GWS(19.5);
    h = GHS(10);
    textureChecked = "\z\aceax\addons\arsenal\data\ui\checked.paa";
    textureUnchecked = "\z\aceax\addons\arsenal\data\ui\unchecked.paa";
    textureFocusedChecked = "\z\aceax\addons\arsenal\data\ui\checked.paa";
    textureFocusedUnchecked = "\z\aceax\addons\arsenal\data\ui\unchecked.paa";
    textureHoverChecked = "\z\aceax\addons\arsenal\data\ui\checked.paa";
    textureHoverUnchecked = "\z\aceax\addons\arsenal\data\ui\unchecked.paa";
    texturePressedChecked = "\z\aceax\addons\arsenal\data\ui\checked.paa";
    texturePressedUnchecked = "\z\aceax\addons\arsenal\data\ui\unchecked.paa";
    textureDisabledChecked = "\z\aceax\addons\arsenal\data\ui\disabled.paa";
    textureDisabledUnchecked = "\z\aceax\addons\arsenal\data\ui\disabled.paa";
    colorDisabled[] = {0.1, 0.1, 0.1, 0.5};
    colorBackgroundDisabled[] = {0.6, 0.6, 0.6, 0.25};
};
class axr_ui_button: RscButton {
    text = "";
    sizeEx = GHS(5);
    x = 0;
    y = 0;
    w = GWS(19.5);
    h = GHS(10);
    colorText[] = {1, 1, 1, 1};
    colorBackground[] = {0, 0, 0, 0};
    colorFocused[] = {0, 0, 0, 0};
    colorShadow[] = {0, 0, 0, 0};
    colorBorder[] = {0, 0, 0, 0};
    colorBackgroundActive[] = {0.5, 0.5, 0.5, 0.2};
    colorDisabled[] = {0.8, 0.8, 0.8, 0.8};
    colorBackgroundDisabled[] = {0, 0, 0, 0};
};

// fold button over a block title / the panel header: invisible until hovered, a "+" when folded
class axr_ui_fold: axr_ui_button {
    style = 1;   // ST_RIGHT
    shadow = 0;
    w = GWS(80);
    h = GHS(5);
    colorText[] = {0.8, 0.8, 0.8, 1};
    colorBackgroundActive[] = {1, 1, 1, 0.06};
};
// grips: invisible until hovered (the engine draws a button under the mouse in colorBackgroundActive)
class axr_ui_gripW: axr_ui_button {
    w = GWS(1.2);
    h = GHS(10);
    colorBackgroundActive[] = {1, 1, 1, 0.3};
};
// drag symbol beside the pointer over a grip (axr_fnc_dragIcon sets picture and place)
class axr_ui_dragIcon: RscPictureKeepAspect {
    text = "";
    colorText[] = {1, 1, 1, 1};
    shadow = 2;
};
// line between an item list and its option panel
class axr_ui_sep: RscText {
    text = "";
    x = 0;
    y = 0;
    w = GWS(80);
    h = GHS(0.25);
    colorBackground[] = {1, 1, 1, 0.25};
};
class axr_ui_gripH: axr_ui_gripW {
    w = GWS(80);
    h = GHS(4);
};

// gear button: the free corner above the right tab column, as high as ACE's search bar
class axr_ui_gear: RscButton {
    style = 2098;   // ST_CENTER + ST_PICTURE + ST_KEEP_ASPECT_RATIO
    text = "\axr_core\ui\gear_ca.paa";
    sizeEx = GHS(5);
    x = QQ(safeZoneX + safeZoneW - 10 * (pixelW * pixelGridNoUIScale * 0.25));
    y = QQ(safeZoneY + 1.8 * (pixelH * pixelGridNoUIScale * 0.25));
    w = GWS(9);
    h = GHS(6);
    colorText[] = {1, 1, 1, 1};
    colorBackground[] = {0, 0, 0, 0.5};
    colorFocused[] = {0, 0, 0, 0.5};
    colorShadow[] = {0, 0, 0, 0};
    colorBorder[] = {0, 0, 0, 0};
    colorBackgroundActive[] = {0.5, 0.5, 0.5, 0.5};
    offsetX = 0;
    offsetY = 0;
    offsetPressedX = 0;
    offsetPressedY = 0;
};

// settings window (axr_fnc_setOpen creates the controls)
class axr_settingsDisplay {
    idd = 9990101;
    movingEnable = 0;
    enableSimulation = 1;
    class controlsBackground {};
    class controls {};
};
class axr_ui_setArea: RscText {
    text = "";
    colorBackground[] = {0, 0, 0, 0};
};
class axr_ui_setBack: axr_ui_setArea {
    colorBackground[] = {0.05, 0.05, 0.05, 0.92};
};
class axr_ui_setHead: axr_ui_setArea {
    shadow = 0;
    sizeEx = GHS(6);
    colorBackground[] = {0, 0, 0, 1};
};
class axr_ui_setTitle: axr_ui_setArea {
    shadow = 0;
    sizeEx = GHS(5);
    colorText[] = {0.65, 0.65, 0.65, 1};
};
class axr_ui_setNote: axr_ui_setArea {
    style = 16;   // ST_MULTI
    lineSpacing = 1;
    shadow = 0;
    sizeEx = GHS(4.5);
    colorText[] = {1, 0.7, 0.2, 1};
};
class axr_ui_setCheck: RscCheckBox {
    x = 0;
    y = 0;
    w = GWS(6);
    h = GHS(6);
};
class axr_ui_setEdit: axr_ui_edit {
    h = GHS(6);
    sizeEx = GHS(4.5);
};
class axr_ui_setLabel: axr_ui_button {
    style = 0;   // ST_LEFT
    shadow = 0;
    h = GHS(6.5);
    colorBackgroundActive[] = {0.5, 0.5, 0.5, 0.15};
};
class axr_ui_setClose: axr_ui_button {
    shadow = 0;
    h = GHS(7);
    colorBackground[] = {0, 0, 0, 0.8};
    colorFocused[] = {0, 0, 0, 0.8};
    colorBackgroundActive[] = {0.5, 0.5, 0.5, 0.5};
};

// ---------------------------------------------------------------------------------------------
// Auto-detection: tokens that mark a colour / camouflage variant of the same item.
// A class name token (split at "_") that is listed here may differ between the members of a family.
// Other mods can add classes. label is optional (default: the token itself).
class CfgAxrTokens {
#define TOKEN(name) class name {}
#define TOKENL(name,text) class name { label = text; }
    TOKENL(black,"$STR_axr_tok_black"); TOKENL(blk,"$STR_axr_tok_black"); TOKENL(bk,"$STR_axr_tok_black");
    TOKENL(white,"$STR_axr_tok_white"); TOKENL(wht,"$STR_axr_tok_white");
    TOKENL(green,"$STR_axr_tok_green"); TOKENL(grn,"$STR_axr_tok_green");
    TOKENL(red,"$STR_axr_tok_red"); TOKENL(blue,"$STR_axr_tok_blue"); TOKENL(blu,"$STR_axr_tok_blue");
    TOKENL(yellow,"$STR_axr_tok_yellow"); TOKENL(orange,"$STR_axr_tok_orange"); TOKENL(purple,"$STR_axr_tok_purple");
    TOKENL(violet,"$STR_axr_tok_purple"); TOKENL(pink,"$STR_axr_tok_pink");
    TOKENL(grey,"$STR_axr_tok_grey"); TOKENL(gray,"$STR_axr_tok_grey"); TOKENL(gry,"$STR_axr_tok_grey");
    TOKENL(brown,"$STR_axr_tok_brown"); TOKENL(brn,"$STR_axr_tok_brown"); TOKENL(cbr,"$STR_axr_tok_coyote");
    TOKENL(coyote,"$STR_axr_tok_coyote"); TOKENL(cb,"$STR_axr_tok_coyote"); TOKENL(coy,"$STR_axr_tok_coyote");
    TOKENL(tan,"$STR_axr_tok_tan"); TOKENL(khaki,"$STR_axr_tok_khaki"); TOKENL(khk,"$STR_axr_tok_khaki");
    TOKENL(sand,"$STR_axr_tok_sand"); TOKENL(snd,"$STR_axr_tok_sand"); TOKENL(desert,"$STR_axr_tok_desert");
    TOKENL(des,"$STR_axr_tok_desert"); TOKENL(olive,"$STR_axr_tok_olive"); TOKENL(oli,"$STR_axr_tok_olive");
    TOKENL(od,"$STR_axr_tok_olive"); TOKENL(rgr,"Ranger Green"); TOKENL(ranger,"Ranger Green"); TOKENL(fde,"FDE");
    TOKENL(sage,"Sage"); TOKENL(sgg,"Sage"); TOKENL(snow,"$STR_axr_tok_snow"); TOKENL(winter,"$STR_axr_tok_snow");
    TOKENL(arid,"Arid"); TOKENL(ard,"Arid"); TOKENL(semiarid,"Semi-arid"); TOKENL(lush,"Lush"); TOKENL(lsh,"Lush");
    TOKENL(tropic,"Tropic"); TOKENL(jungle,"$STR_axr_tok_jungle"); TOKENL(woodland,"$STR_axr_tok_woodland");
    TOKENL(wdl,"$STR_axr_tok_woodland"); TOKENL(wd,"$STR_axr_tok_woodland"); TOKENL(urban,"Urban"); TOKENL(urb,"Urban");
    TOKENL(camo,"Camo"); TOKENL(digi,"Digital"); TOKENL(dgtl,"Digital"); TOKENL(digital,"Digital");
    TOKENL(hex,"Hex"); TOKENL(ghex,"Green Hex"); TOKENL(ocamo,"Hex"); TOKENL(oucamo,"Urban Hex");
    TOKENL(mcam,"MTP"); TOKENL(mcamo,"MTP"); TOKENL(mtp,"MTP"); TOKENL(multicam,"Multicam"); TOKENL(mc,"Multicam");
    TOKENL(mcb,"Multicam Black"); TOKENL(mca,"Multicam Arid"); TOKENL(mct,"Multicam Tropic"); TOKENL(ocp,"OCP");
    TOKENL(ucp,"UCP"); TOKENL(acu,"UCP"); TOKENL(m81,"M81"); TOKENL(m90,"M90"); TOKENL(dpm,"DPM"); TOKENL(ddpm,"DDPM");
    TOKENL(marpat,"MARPAT"); TOKENL(aor1,"AOR1"); TOKENL(aor2,"AOR2"); TOKENL(cadpat,"CADPAT"); TOKENL(atacs,"A-TACS");
    TOKENL(flecktarn,"Flecktarn"); TOKENL(fleck,"Flecktarn"); TOKENL(tropentarn,"Tropentarn"); TOKENL(tropen,"Tropentarn");
    TOKENL(tna,"Tanoa"); TOKENL(eaf,"LDF"); TOKENL(taiga,"Taiga"); TOKENL(geometric,"Geometric");
    TOKENL(schwarz,"$STR_axr_tok_black"); TOKENL(weiss,"$STR_axr_tok_white"); TOKENL(grau,"$STR_axr_tok_grey");
    TOKENL(gruen,"$STR_axr_tok_green"); TOKENL(oliv,"$STR_axr_tok_olive"); TOKENL(braun,"$STR_axr_tok_brown");
    TOKENL(schnee,"$STR_axr_tok_snow"); TOKENL(steingrau,"Steingrau"); TOKENL(ral7013,"RAL 7013");
    TOKENL(ral8000,"RAL 8000"); TOKENL(beige,"Beige"); TOKENL(navy,"Navy"); TOKENL(silver,"Silver");
    TOKENL(gold,"Gold"); TOKENL(bronze,"Bronze"); TOKENL(cyan,"Cyan");
#undef TOKEN
#undef TOKENL
};
