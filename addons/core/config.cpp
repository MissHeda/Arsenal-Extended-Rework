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
            class indexNeed {};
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
            class cameraBack {};
            class iconInset {};
            class uiBorder {};
            class uiStripes {};
            class itemMass {};
            class tableFit {};
            class sortName {};
            class sortNames {};
            class sortFix {};
            class setPreview {};
            class sortRows {};
            class sortNow {};
            class statPlace {};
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
            class layoutApply {};
            class hideAll {};
            class layoutBack {};
            class layoutBars {};
            class focus {};
            class focusSide {};
            class key {};
            class rowLabels {};
            class rowIcons {};
            class rowEnds {};
            class listWide {};
            class rowLogo {};
            class barWidth {};
            class hasOptions {};
            class cargoGrey {};
            class listView {};
            class reveal {};
            class searchVariants {};
            class listMetrics {};
            class blocker {};
            // catalogue: data (docs/catalog.md)
            class catRead {};
            class catMods {};
            class catSorts {};
            class catFilter {};
            class catCurrent {};
            class catTake {};
            class catRow {};
            class catSearch {};
            class catNames {};
            class catGrey {};
            // loadout screen
            class loOpen {};
            class loClose {};
            class loClean {};
            class loCatName {};
            class loNames {};
            class loCats {};
            class loCombo {};
            class loSelected {};
            class loAssign {};
            class loSet {};
            class loSync {};
            class loSaved {};
            class loFill {};
            class loFilled {};
            class loTab {};
            class loEdit {};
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
            // catalogue: button and window (docs/catalog.md)
            class catButton {};
            class catOpen {};
            class catTick {};
            class catClose {};
            class catClosed {};
            class catTab {};
            class catTabs {};
            class catList {};
            class catDraw {};
            class catScroll {};
            class catMark {};
            class catVariant {};
            class catDetail {};
            class catSelect {};
            class catClick {};
            class catKey {};
            class catMouse {};
            class catWrap {};
            class catPicture {};
            class catGoto {};
            class catChecked {};
            class catState {};
            class catSwitch {};
            class catStats {};
            // vehicles in ACE's test mission
            class garageInit {};
            class garageOpen {};
            class garageBack {};
            class garageNote {};
            class garageFresh {};
            class garageButton {};
            class garagePause {};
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
class Extended_DisplayLoad_EventHandlers {
    class RscDisplayInterrupt {
        axr_core = "_this call axr_fnc_garagePause";
    };
};

// ---------------------------------------------------------------------------------------------
// Controls created at run time inside the ACE Arsenal display (nothing of ace_arsenal_display is patched)
// hints as those of ACE's own buttons: black, opaque, without a frame (the game's own are see-through with a white frame)
#define AXR_TIP tooltipColorText[] = {1, 1, 1, 1}; tooltipColorBox[] = {0, 0, 0, 0}; tooltipColorShade[] = {0, 0, 0, 1};
class ctrlButton;
class RscText;
class RscPicture;
class RscPictureKeepAspect;
class RscFrame;
class RscEdit;
class RscCheckBox;
class RscButton;
class RscCombo;
class RscListBox;
class RscControlsGroupNoScrollbars;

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
// block title: a little smaller and grey, the panel header carries the model's name
class axr_ui_title: RscText {
    shadow = 0;
    text = "";
    x = 0;
    y = 0;
    w = GWS(80);
    h = GHS(5);
    sizeEx = GHS(4.5);
    colorText[] = {0.72, 0.72, 0.72, 1};
};
// panel header on the display, a shade darker than the panel's surface: name left, author right, fold arrow
class axr_ui_bar: RscText {
    text = "";
    x = 0;
    y = 0;
    w = GWS(80);
    h = GHS(6);
    colorBackground[] = {0, 0, 0, 0.3};
};
class axr_ui_barTitle: RscText {
    shadow = 0;
    text = "";
    x = 0;
    y = 0;
    w = GWS(60);
    h = GHS(6);
    sizeEx = GHS(5.5);
    colorText[] = {1, 1, 1, 1};
};
class axr_ui_barAuthor: axr_ui_barTitle {
    style = 1;   // ST_RIGHT
    sizeEx = GHS(4);
    colorText[] = {0.6, 0.6, 0.6, 1};
};
class axr_ui_barArrow: RscPictureKeepAspect {
    text = "";
    x = 0;
    y = 0;
    w = GWS(3);
    h = GHS(3);
    colorText[] = {0.85, 0.85, 0.85, 1};
};
// the panel's own surface below the header, darker than ACE's list
class axr_ui_plate: RscText {
    text = "";
    x = 0;
    y = 0;
    w = GWS(80);
    h = GHS(10);
    colorBackground[] = {0, 0, 0, 0.45};
};
// surface of a value, seen where its picture is transparent (weapons, silhouettes)
class axr_ui_tile: axr_ui_plate {
    colorBackground[] = {0.3, 0.3, 0.3, 1};
};
// one side of the border of the chosen value (axr_fnc_uiBorder)
class axr_ui_border: axr_ui_plate {
    w = 0;
    h = 0;
    colorBackground[] = {1, 1, 1, 1};
};
// stripes over a value that cannot be picked (axr_fnc_uiStripes). Direction: stripes_ca.paa /, stripes_back_ca.paa \ (one of them here)
class axr_ui_stripes: RscPicture {
    style = 48;   // ST_PICTURE
    text = "\axr_core\ui\stripes_ca.paa";
    x = 0;
    y = 0;
    w = 0;
    h = 0;
};
class axr_ui_stripesGroup: RscControlsGroupNoScrollbars {
    x = 0;
    y = 0;
    w = 0;
    h = 0;
};
// line below a block title
class axr_ui_line: axr_ui_plate {
    h = "pixelH";
    colorBackground[] = {1, 1, 1, 0.25};
};
// text of a value: the button above it keeps the text for scripts, drawn invisibly
class axr_ui_cellText: RscText {
    style = 2;   // ST_CENTER
    shadow = 2;   // outline: also readable on a light value
    text = "";
    x = 0;
    y = 0;
    w = GWS(18);
    h = GHS(9);
    sizeEx = GHS(5);
    colorText[] = {1, 1, 1, 1};
    colorBackground[] = {0, 0, 0, 0};
};
// on a light picture (axr_fnc_uiBuild): dark letters without an outline
class axr_ui_cellTextDark: axr_ui_cellText {
    shadow = 0;
    colorText[] = {0.06, 0.06, 0.06, 1};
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
// a whole picture about as wide as the value: fills it, else the surface behind would show as a grey edge
class axr_ui_imageFill: RscPicture {
    style = 48;   // ST_PICTURE
    text = "";
    x = 0;
    y = 0;
    w = GWS(19.5);
    h = GHS(10);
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
    AXR_TIP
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
    // a small tick in the value's top left corner (axr_fnc_uiLayout), never under its text
    w = GWS(3.2);
    h = GHS(3.2);
    textureChecked = "\axr_core\ui\tick_ca.paa";
    textureUnchecked = "#(argb,8,8,3)color(0,0,0,0)";
    textureFocusedChecked = "\axr_core\ui\tick_ca.paa";
    textureFocusedUnchecked = "#(argb,8,8,3)color(0,0,0,0)";
    textureHoverChecked = "\axr_core\ui\tick_ca.paa";
    textureHoverUnchecked = "#(argb,8,8,3)color(0,0,0,0)";
    texturePressedChecked = "\axr_core\ui\tick_ca.paa";
    texturePressedUnchecked = "#(argb,8,8,3)color(0,0,0,0)";
    textureDisabledChecked = "\axr_core\ui\tick_ca.paa";
    textureDisabledUnchecked = "#(argb,8,8,3)color(0,0,0,0)";
    color[] = {1, 1, 1, 1};
    colorFocused[] = {1, 1, 1, 1};
    colorHover[] = {1, 1, 1, 1};
    colorPressed[] = {1, 1, 1, 1};
    colorDisabled[] = {0.6, 0.6, 0.6, 0.7};
    colorBackground[] = {0, 0, 0, 0};
    colorBackgroundFocused[] = {0, 0, 0, 0};
    colorBackgroundHover[] = {0, 0, 0, 0};
    colorBackgroundPressed[] = {0, 0, 0, 0};
    colorBackgroundDisabled[] = {0, 0, 0, 0};
};
class axr_ui_button: RscButton {
    AXR_TIP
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
    colorBackgroundActive[] = {1, 1, 1, 0.22};
    colorDisabled[] = {0.8, 0.8, 0.8, 0.8};
    colorBackgroundDisabled[] = {0, 0, 0, 0};
};

// fold button over a block title / the panel header: invisible until hovered (axr_ui_barArrow shows the state)
class axr_ui_fold: axr_ui_button {
    style = 1;   // ST_RIGHT
    shadow = 0;
    w = GWS(80);
    h = GHS(5);
    colorText[] = {0.8, 0.8, 0.8, 1};
    colorBackgroundActive[] = {1, 1, 1, 0.06};
};
// one of the three squares at the left edge of a row that has options (axr_fnc_rowIcons), takes no mouse
class axr_ui_mark: RscPicture {
    text = "#(argb,8,8,3)color(1,1,1,1)";
    x = 0;
    y = 0;
    w = GWS(1);
    h = GHS(1);
    colorText[] = {1, 1, 1, 0.7};
};

// + of the container list, as ACE's own (axr_fnc_rowEnds), and the mod logo at the end of its rows
class axr_ui_plus: ctrlButton {
    idc = -1;
    text = "+";
    colorBackground[] = {0, 0, 0, 0.8};
    x = 0;
    y = 0;
    w = GWS(7);
    h = GHS(7);
    sizeEx = GHS(7);
};
class axr_ui_logo: RscPictureKeepAspect {
    text = "";
    x = 0;
    y = 0;
    w = GWS(7);
    h = GHS(7);
};

// gear button: at the end of the left search bar, as big as ACE's magnifier; the catalogue button stands left of it
// (axr_fnc_arsenalOpened makes the room, axr_fnc_layoutApply places both)
class axr_ui_gear: RscButton {
    AXR_TIP
    style = 2098;   // ST_CENTER + ST_PICTURE + ST_KEEP_ASPECT_RATIO
    text = "\axr_core\ui\gear_ca.paa";
    sizeEx = GHS(5);
    x = QQ(safeZoneX + 87 * (pixelW * pixelGridNoUIScale * 0.25));
    y = QQ(safeZoneY + 1.8 * (pixelH * pixelGridNoUIScale * 0.25));
    w = GWS(6);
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
class axr_ui_setText: axr_ui_setNote {
    sizeEx = GHS(5);
    colorText[] = {1, 1, 1, 1};
};
class axr_ui_setWord: axr_ui_setTitle {
    style = 2;   // ST_CENTER
};
class axr_ui_setPicture: RscPicture {
    style = 2096;   // ST_PICTURE + ST_KEEP_ASPECT_RATIO
};
class axr_ui_setPlate: axr_ui_setArea {
    colorBackground[] = {1, 1, 1, 0.05};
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
// beside a text box or a size: a click does nothing, so it does not light up
class axr_ui_setLabelText: axr_ui_setLabel {
    colorBackgroundActive[] = {0, 0, 0, 0};
};
class axr_ui_setClose: axr_ui_button {
    shadow = 0;
    h = GHS(7);
    colorBackground[] = {0, 0, 0, 0.8};
    colorFocused[] = {0, 0, 0, 0.8};
    colorBackgroundActive[] = {0.5, 0.5, 0.5, 0.5};
};

// button that opens the catalogue: list icon, in the line of the search bar (axr_fnc_catButton)
class axr_ui_catButton: axr_ui_gear {
    text = "\axr_core\ui\list_ca.paa";
};

// switch at the top of ACE's Arsenal in its test mission (axr_fnc_garageButton): places, sizes and pictures of the one in the
// game's Virtual Arsenal and Garage, so it stays where it is when the view changes
#define SPX(n) ((n) * (((safeZoneW / safeZoneH) min 1.2) / 40))
#define SPY(n) ((n) * ((((safeZoneW / safeZoneH) min 1.2) / 1.2) / 25))
class axr_ui_spaceArsenal: axr_ui_gear {
    text = "\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\spaceArsenal_ca.paa";
    tooltip = "$STR_A3_Arsenal";
    x = QQ(safeZoneX + safeZoneW * 0.5 - SPX(4));
    y = QQ(safeZoneY);
    w = QQ(SPX(4));
    h = QQ(SPY(2));
    colorDisabled[] = {1, 1, 1, 1};
    colorBackground[] = {0, 0, 0, 0.7};
    colorFocused[] = {0, 0, 0, 0.7};
    colorBackgroundDisabled[] = {0, 0, 0, 1};
};
class axr_ui_spaceGarage: axr_ui_spaceArsenal {
    text = "\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\spaceGarage_ca.paa";
    tooltip = "$STR_A3_Garage";
    x = QQ(safeZoneX + safeZoneW * 0.5 + SPX(0.1));
};

// catalogue window (axr_fnc_catOpen creates the controls)
class axr_catDisplay {
    idd = 9990102;
    movingEnable = 0;
    enableSimulation = 1;
    class controlsBackground {};
    class controls {};
};
class axr_ui_catGroup: RscControlsGroupNoScrollbars {
    x = 0;
    y = 0;
    w = 0;
    h = 0;
    class controls {};
};
class axr_ui_catBack: axr_ui_setArea {
    colorBackground[] = {0.05, 0.05, 0.05, 0.97};
};
// surface of a tile, of the right side and of the search box; chosen tile: axr_fnc_catDraw
class axr_ui_catPlate: axr_ui_setArea {
    colorBackground[] = {0.15, 0.15, 0.15, 1};
};
class axr_ui_catText: axr_ui_setArea {
    shadow = 0;
    font = "RobotoCondensed";
    sizeEx = GHS(4.5);
    colorText[] = {1, 1, 1, 1};
};
class axr_ui_catGrey: axr_ui_catText {
    colorText[] = {0.6, 0.6, 0.6, 1};
};
class axr_ui_catCount: axr_ui_catGrey {
    style = 1;   // ST_RIGHT
};
class axr_ui_catCenter: axr_ui_catGrey {
    style = 2;   // ST_CENTER
};
// value of a stat (axr_fnc_catStats)
class axr_ui_catStat: axr_ui_catText {
    style = 529;   // ST_MULTI + ST_RIGHT + ST_NO_RECT
    lineSpacing = 1;
};
class axr_ui_catClose: axr_ui_gear {
    text = "\axr_core\ui\close_ca.paa";
    colorBackground[] = {0, 0, 0, 0};
    colorFocused[] = {0, 0, 0, 0};
};
// name of a tile, one or two lines (axr_fnc_catWrap breaks them)
class axr_ui_catName: axr_ui_catText {
    style = 530;   // ST_MULTI + ST_CENTER + ST_NO_RECT
    lineSpacing = 1;
};
class axr_ui_catTitle: axr_ui_catText {
    style = 528;   // ST_MULTI + ST_NO_RECT
    lineSpacing = 1;
    sizeEx = GHS(5.5);
};
// tabs, "Only with options", arrows, Select, - and +
class axr_ui_catTab: axr_ui_button {
    shadow = 0;
    font = "RobotoCondensed";
    h = GHS(7);
    colorBackground[] = {0.15, 0.15, 0.15, 1};
    colorFocused[] = {0.15, 0.15, 0.15, 1};
    colorBackgroundActive[] = {0.35, 0.35, 0.35, 1};
    colorDisabled[] = {1, 1, 1, 0.25};
    colorBackgroundDisabled[] = {0.1, 0.1, 0.1, 1};
    offsetPressedX = 0;
    offsetPressedY = 0;
    periodFocus = 0;
    periodOver = 0;
};
class axr_ui_catSelect: axr_ui_catTab {
    sizeEx = GHS(6);
    colorBackground[] = {0, 0, 0, 1};
    colorFocused[] = {0, 0, 0, 1};
};
// over a tile: only the mouse's light, the tile below shows what is chosen
class axr_ui_catHit: axr_ui_button {
    colorBackgroundActive[] = {1, 1, 1, 0.1};
    offsetPressedX = 0;
    offsetPressedY = 0;
    periodFocus = 0;
    periodOver = 0;
};
// over picture and name on the right: only a tooltip
class axr_ui_catTip: axr_ui_catHit {
    colorBackgroundActive[] = {0, 0, 0, 0};
    soundEnter[] = {"", 0, 1};
    soundPush[] = {"", 0, 1};
    soundClick[] = {"", 0, 1};
    soundEscape[] = {"", 0, 1};
};
class axr_ui_catEdit: axr_ui_setEdit {
    h = GHS(7);
    sizeEx = GHS(5);
    colorBackground[] = {0, 0, 0, 0};
};
class axr_ui_catCombo: RscCombo {
    AXR_TIP
    font = "RobotoCondensed";
    sizeEx = GHS(4.5);
    colorBackground[] = {0, 0, 0, 1};
    wholeHeight = GHS(80);
};

// load bar of a container (axr_fnc_layoutBars): words above the bar
class axr_ui_loadWord: axr_ui_barTitle {
    h = GHS(4.4);
    sizeEx = GHS(4);
    colorText[] = {0.72, 0.72, 0.72, 1};
};
class axr_ui_loadValue: axr_ui_loadWord {
    style = 1;   // ST_RIGHT
    colorText[] = {1, 1, 1, 1};
};

// loadout screen (axr_fnc_loOpen)
class axr_ui_loGroup: RscControlsGroupNoScrollbars {
    x = 0;
    y = 0;
    w = GWS(62);
    h = GHS(100);
    class controls {};
};
class axr_ui_loBack: axr_ui_plate {
    colorBackground[] = {0.1, 0.1, 0.1, 0.8};
};
class axr_ui_loHead: axr_ui_barTitle {
    h = GHS(8);
    colorBackground[] = {0, 0, 0, 0.45};
};
class axr_ui_loWord: axr_ui_barTitle {
    sizeEx = GHS(4.5);
    colorText[] = {0.8, 0.8, 0.8, 1};
};
class axr_ui_loList: RscListBox {
    AXR_TIP
    colorBackground[] = {0, 0, 0, 0};
    colorSelect[] = {1, 1, 1, 1};
    colorSelect2[] = {1, 1, 1, 1};
    colorSelectBackground[] = {1, 1, 1, 0.18};
    colorSelectBackground2[] = {1, 1, 1, 0.18};
    font = "RobotoCondensed";
    shadow = 0;
    sizeEx = GHS(4.5);
    rowHeight = GHS(8);
};
class axr_ui_loCombo: RscCombo {
    AXR_TIP
    sizeEx = GHS(4.5);
    font = "RobotoCondensed";
    colorBackground[] = {0, 0, 0, 1};
    wholeHeight = GHS(60);
};
class axr_ui_loButton: axr_ui_button {
    style = 2098;   // ST_CENTER + ST_PICTURE + ST_KEEP_ASPECT_RATIO
    colorBackground[] = {0, 0, 0, 0.8};
    colorFocused[] = {0, 0, 0, 0.8};
    colorBackgroundActive[] = {0.5, 0.5, 0.5, 0.5};
    colorDisabled[] = {1, 1, 1, 0.2};
    colorBackgroundDisabled[] = {0, 0, 0, 0.5};
    offsetX = 0;
    offsetY = 0;
    offsetPressedX = 0;
    offsetPressedY = 0;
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
