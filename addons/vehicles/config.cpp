// Arsenal Extended Rework - Vehicle Arsenal: vehicles in a window like the ACE Arsenal's (docs/design.md), and an entry for it wherever
// ACE has one for its own Arsenal. Skips itself without ACE.
// The window is ours alone: none of ACE's functions or variables are touched, only its look (grid, places, colours) is the same.
#define QQ(x) #x
#define GW (pixelW * pixelGridNoUIScale * 0.25)
#define GH (pixelH * pixelGridNoUIScale * 0.25)
#define GWS(n) QQ((n) * GW)
#define GHS(n) QQ((n) * GH)
#define LX(n) QQ(safeZoneX + (n) * GW)
#define RX(n) QQ(safeZoneX + safeZoneW - (n) * GW)
#define TY(n) QQ(safeZoneY + (n) * GH)
#define BY(n) QQ(safeZoneY + safeZoneH - (n) * GH)
// between the panels: 93 on the left, 113 on the right (three columns of tabs)
#define WTOTAL (safeZoneW - 206 * GW)
#define WX (safeZoneX + 93 * GW)
#define WGAP (WTOTAL / 100)
#define WONE ((WTOTAL - 7 * WGAP) / 6)
// row height of ACE's lists with our setting "Picture size" (addon checklist)
#define AXR_ROW "(round (7 * (missionNamespace getVariable ['axr_imageScale', 1.2]) * pixelGridNoUIScale * 0.25)) * pixelH"
#define AXR_SIZE "(7 * pixelGridNoUIScale * 0.25 * pixelH) min ((round (7 * (missionNamespace getVariable ['axr_imageScale', 1.2]) * pixelGridNoUIScale * 0.25)) * pixelH)"
#define CALL(f) QQ(_this call axr_veh_fnc_##f)

class CfgPatches {
    class axr_vehicles {
        name = "Arsenal Extended Rework - Vehicle Arsenal";
        author = "Miss Heda";
        units[] = {"axr_veh_moduleOpen", "axr_veh_moduleAdd", "axr_veh_moduleRemove"};
        weapons[] = {};
        requiredVersion = 2.18;
        requiredAddons[] = {"axr_core", "axr_checklist", "cba_main", "ace_common", "ace_arsenal", "ace_interact_menu", "A3_Modules_F", "3DEN"};
        skipWhenMissingDependencies = 1;
    };
};

class CfgFunctions {
    class axr_veh {
        tag = "axr_veh";
        class main {
            file = "\axr_vehicles\functions";
            // data
            class index {};
            class info {};
            class allowed {};
            class seats {};
            class cargoList {};
            class custom {};
            class cargoFill {};
            class variant {};
            class onlyPaint {};
            // a vehicle as a record: read, check, put on a vehicle
            class read {};
            class check {};
            class write {};
            class pylon {};
            class cargo {};
            class crew {};
            class gear {};
            class equip {};
            // window
            class preInit {};
            class open {};
            class open3DEN {};
            class onLoad {};
            class onUnload {};
            class tick {};
            class later {};
            class mouse {};
            class key {};
            class hide {};
            class bar {};
            class number {};
            class dress {};
            class versions {};
            class message {};
            class spawn {};
            class pick {};
            class sorts {};
            class fillLeft {};
            class fillRight {};
            class selLeft {};
            class selRight {};
            class amount {};
            class stats {};
            class export {};
            class import {};
            class loadouts {};
            // onto the vehicle itself
            class apply {};
            class applyHere {};
            class loaded {};
            class apply3DEN {};
            class undo3DEN {};
            // entries where ACE has them
            class initBox {};
            class removeBox {};
            class attribute {};
            class seat {};
            class seat3DEN {};
            class module {};
            class zeus {};
        };
    };
};

class Extended_PreInit_EventHandlers {
    class axr_vehicles {
        init = "call axr_veh_fnc_preInit";
    };
};
class Extended_PostInit_EventHandlers {
    class axr_vehicles {
        clientInit = "['init'] call axr_veh_fnc_zeus";
    };
};
class Extended_DisplayLoad_EventHandlers {
    class RscDisplayAttributesVehicle {
        axr_vehicles = "['display', _this select 0] call axr_veh_fnc_zeus";
    };
    class RscDisplayAttributesVehicleEmpty: RscDisplayAttributesVehicle {};
    class RscDisplayAttributesMan: RscDisplayAttributesVehicle {};
};

class ctrlStatic;
class ctrlStaticBackground;
class ctrlStaticTitle;
class ctrlButton;
class ctrlButtonOK;
class ctrlButtonPicture;
class ctrlEdit;
class ctrlProgress;
class ctrlMenu;
class axr_ui_logo;
class RscText;
class RscFrame;
class RscCombo;
class RscListBox;
class RscListNBox;
class RscButtonArsenal;
class RscControlsGroupNoScrollbars;

#define TABL(n, pic, tip) \
    class tabBack##n: ctrlStaticBackground { \
        idc = 2100 + n; fade = 1; enable = 0; \
        colorBackground[] = {0, 0, 0, 1}; \
        x = LX(1); y = TY(8 + n * 10); w = GWS(12); h = GHS(9); \
    }; \
    class tab##n: RscButtonArsenal { \
        idc = 2000 + n; text = pic; tooltip = tip; \
        onButtonClick = QQ([n] call axr_veh_fnc_fillLeft); \
        colorBackground[] = {0, 0, 0, 0.5}; \
        x = LX(1); y = TY(8 + n * 10); w = GWS(9); h = GHS(9); \
    };
// three columns on the right: what belongs to the vehicle, then the left and the right tabs of the ACE Arsenal
#define TABRX(n, row, pic, tip, bx, bw, tx) \
    class rtabBack##n: ctrlStaticBackground { \
        idc = 2300 + n; fade = 1; enable = 0; \
        colorBackground[] = {0, 0, 0, 1}; \
        x = RX(bx); y = TY(8 + row * 10); w = GWS(bw); h = GHS(9); \
    }; \
    class rtab##n: RscButtonArsenal { \
        idc = 2200 + n; text = pic; tooltip = tip; \
        onButtonClick = QQ([n] call axr_veh_fnc_fillRight); \
        colorBackground[] = {0, 0, 0, 0.5}; \
        x = RX(tx); y = TY(8 + row * 10); w = GWS(9); h = GHS(9); \
    };
#define TABR(n, pic, tip) TABRX(n,n,pic,tip,33,12,30)
#define TABG(n, row, pic, tip) TABRX(n,row,pic,tip,20,9,20)
#define TABH(n, row, pic, tip) TABRX(n,row,pic,tip,10,9,10)
#define STAT(n) \
    class statTitle##n: RscText { \
        idc = 5100 + n * 10; shadow = 0; \
        x = 0; y = GHS(5 + n * 10); w = GWS(45); h = GHS(5); sizeEx = GHS(5); \
        colorText[] = {0.7, 0.7, 0.7, 1}; text = ""; \
    }; \
    class statBack##n: ctrlStaticBackground { \
        idc = 5101 + n * 10; \
        x = GWS(1); y = GHS(10 + n * 10); w = GWS(45); h = GHS(5); \
        colorBackground[] = {1, 1, 1, 0.15}; \
    }; \
    class statBar##n: ctrlProgress { \
        idc = 5102 + n * 10; style = 0; \
        texture = "#(argb,8,8,3)color(1,1,1,1)"; colorBar[] = {1, 1, 1, 1}; colorFrame[] = {0, 0, 0, 0}; \
        x = GWS(1); y = GHS(10 + n * 10); w = GWS(45); h = GHS(5); \
    }; \
    class statText##n: RscText { \
        idc = 5103 + n * 10; shadow = 0; \
        colorText[] = {1, 1, 1, 1}; \
        x = 0; y = GHS(10 + n * 10); w = GWS(46); h = GHS(5); sizeEx = GHS(5); text = ""; \
    }; \
    class statOver##n: RscControlsGroupNoScrollbars { \
        idc = 5104 + n * 10; \
        x = GWS(1); y = GHS(10 + n * 10); w = 0; h = GHS(5); \
        class Controls { \
            class text: RscText { \
                idc = 5105 + n * 10; shadow = 0; \
                colorText[] = {0, 0, 0, 1}; \
                x = GWS(-1); y = 0; w = GWS(46); h = GHS(5); sizeEx = GHS(5); text = ""; \
            }; \
        }; \
    };

class axr_veh_display {
    idd = 9990120;
    enableSimulation = 1;
    movingEnable = 0;
    onLoad = CALL(onLoad);
    onUnload = CALL(onUnload);
    onKeyDown = CALL(key);
    onChildDestroyed = "['view'] call axr_veh_fnc_dress";
    onKeyUp = "if (!isNil 'axr_veh_s') then {axr_veh_s set ['shift', (_this select 2) && {!((_this select 1) in [42, 54])}]}";
    onMouseButtonDown = "['down', _this] call axr_veh_fnc_mouse";
    onMouseButtonUp = "['up', _this] call axr_veh_fnc_mouse";
    class ControlsBackground {
        class blackLeft: ctrlStatic {
            colorBackground[] = {0, 0, 0, 1};
            x = "safeZoneXAbs";
            y = "safeZoneY";
            w = "safeZoneX - safeZoneXAbs";
            h = "safeZoneH";
        };
        class blackRight: blackLeft {
            x = "safeZoneX + safeZoneW";
        };
        class mouseArea: ctrlStatic {
            idc = 2;
            style = 16;
            onMouseMoving = "['move', _this] call axr_veh_fnc_mouse";
            onMouseHolding = "['move', _this] call axr_veh_fnc_mouse";
            onMouseZChanged = "['wheel', _this] call axr_veh_fnc_mouse";
            onMouseButtonDblClick = "['double', _this] call axr_veh_fnc_mouse";
            x = "safeZoneX";
            y = "safeZoneY";
            w = "safeZoneW";
            h = "safeZoneH";
        };
    };
    class Controls {
        class minus: ctrlButton {
            idc = 101;
            text = "-";
            colorBackground[] = {0, 0, 0, 0.8};
            onButtonClick = "[-1] call axr_veh_fnc_amount";
            x = 0.5;
            y = 0.5;
            w = GWS(1);
            h = GHS(1);
            sizeEx = GHS(7);
        };
        class plus: minus {
            idc = 102;
            text = "+";
            onButtonClick = "[1] call axr_veh_fnc_amount";
        };
        class leftFrame: RscFrame {
            idc = 3;
            x = LX(13);
            y = TY(14);
            w = GWS(80);
            h = QQ(safeZoneH - 16 * GH);
            colorText[] = {0, 0, 0, 1};
        };
        class leftBack: ctrlStaticBackground {
            idc = 4;
            x = LX(13);
            y = TY(14);
            w = GWS(80);
            h = QQ(safeZoneH - 16 * GH);
            colorBackground[] = {0, 0, 0, 0.5};
        };
        class rightFrame: leftFrame {
            idc = 5;
            x = RX(113);
            h = QQ(safeZoneH - 28.5 * GH);
        };
        class rightBack: leftBack {
            idc = 6;
            x = RX(113);
            h = QQ(safeZoneH - 28.5 * GH);
        };
        class load: RscControlsGroupNoScrollbars {
            idc = 7;
            x = RX(113);
            y = BY(20.5);   // at the bottom of the frame, as axr_fnc_layoutBack has it
            w = GWS(80);
            h = GHS(6);
            class Controls {
                class back: ctrlStaticBackground {
                    colorBackground[] = {0, 0, 0, 0.5};
                    x = 0;
                    y = 0;
                    w = GWS(80);
                    h = GHS(6);
                };
                class bar: ctrlProgress {
                    idc = 701;
                    style = 0;
                    texture = "#(argb,8,8,3)color(1,1,1,1)";
                    colorBar[] = {1, 1, 1, 0.3};
                    colorFrame[] = {0, 0, 0, 0};
                    x = 0;
                    y = 0;
                    w = GWS(80);
                    h = GHS(6);
                };
                class title: RscText {
                    idc = 703;
                    shadow = 0;
                    text = "$STR_axr_veh_load_title";
                    x = 0;
                    y = 0;
                    w = GWS(30);
                    h = GHS(6);
                    sizeEx = GHS(5);
                };
                class text: title {
                    idc = 702;
                    style = 1;
                    text = "";
                    x = GWS(20);
                    w = GWS(60);
                };
            };
        };
        class message: RscText {
            idc = 9;
            fade = 1;
            style = 2;
            shadow = 0;
            colorBackground[] = {0, 0, 0, 0.7};
            text = "";
            x = QQ(WX);
            y = BY(25);
            w = QQ(WTOTAL);
            h = GHS(10);
            sizeEx = GHS(5);
        };
        class menu: RscControlsGroupNoScrollbars {
            idc = 10;
            x = QQ(WX);
            y = BY(9);
            w = QQ(WTOTAL);
            h = GHS(7);
            class Controls {
                class hide: ctrlButton {
                    idc = 1002;
                    colorBackground[] = {0, 0, 0, 0.8};
                    x = QQ(WGAP);
                    y = 0;
                    w = QQ(WONE);
                    h = GHS(7);
                    text = "$STR_ace_arsenal_buttonHideText";
                    tooltip = "$STR_ace_arsenal_buttonHideTooltip";
                    sizeEx = GHS(5);
                    onButtonClick = "call axr_veh_fnc_hide";
                };
                class loadouts: hide {
                    idc = 1003;
                    x = QQ(2 * WGAP + WONE);
                    text = "$STR_ace_arsenal_buttonLoadoutsText";
                    tooltip = "$STR_ace_arsenal_buttonLoadoutsTooltip";
                    onButtonClick = "['open'] call axr_veh_fnc_loadouts";
                };
                class export: hide {
                    idc = 1004;
                    x = QQ(3 * WGAP + 2 * WONE);
                    text = "$STR_ace_arsenal_buttonExportText";
                    tooltip = "$STR_axr_veh_export_tip";
                    onButtonClick = "call axr_veh_fnc_export";
                };
                class import: hide {
                    idc = 1005;
                    x = QQ(4 * WGAP + 3 * WONE);
                    text = "$STR_ace_arsenal_buttonImportText";
                    tooltip = "$STR_axr_veh_import_tip";
                    onButtonClick = "call axr_veh_fnc_import";
                };
                class cancel: hide {
                    idc = 1007;
                    x = QQ(5 * WGAP + 4 * WONE);
                    text = "$STR_axr_veh_cancel";
                    tooltip = "$STR_axr_veh_cancel_tip";
                    onButtonClick = "(ctrlParent (_this select 0)) closeDisplay 2";
                };
                class close: ctrlButtonOK {
                    idc = 1001;
                    colorBackground[] = {0, 0, 0, 0.8};
                    x = QQ(6 * WGAP + 5 * WONE);
                    y = 0;
                    w = QQ(WONE);
                    h = GHS(7);
                    text = "$STR_axr_veh_apply";
                    tooltip = "$STR_axr_veh_apply_tip";
                    sizeEx = GHS(5);
                    onButtonClick = "(ctrlParent (_this select 0)) closeDisplay 1";
                };
            };
        };
        class info: RscControlsGroupNoScrollbars {
            idc = 11;
            x = RX(113);
            y = BY(14);
            w = GWS(92);
            h = GHS(12);
            class Controls {
                class back: ctrlStaticBackground {
                    x = 0;
                    y = 0;
                    w = GWS(80);
                    h = GHS(12);
                    colorBackground[] = {0, 0, 0, 0.8};
                };
                class name: RscText {
                    idc = 1102;
                    x = 0;
                    y = 0;
                    w = GWS(80);
                    h = GHS(7);
                    sizeEx = GHS(5.5);
                };
                class author: RscText {
                    idc = 1103;
                    colorText[] = {1, 1, 1, 0.5};
                    x = 0;
                    y = GHS(6);
                    w = GWS(80);
                    h = GHS(5);
                    sizeEx = GHS(5);
                };
                class logoBack: ctrlStaticBackground {
                    idc = 1104;
                    x = GWS(80);
                    y = 0;
                    w = GWS(12);
                    h = GHS(12);
                    colorBackground[] = {0, 0, 0, 0.5};
                };
                class logo: axr_ui_logo {
                    idc = 1105;
                    x = GWS(81);
                    y = GHS(1);
                    w = GWS(10);
                    h = GHS(10);
                };
            };
        };
        class stats: RscControlsGroupNoScrollbars {
            idc = 51;
            x = QQ(WX + WGAP);
            y = TY(1.8);
            w = GWS(47);
            h = GHS(56);
            class Controls {
                class back: ctrlStaticBackground {
                    x = 0;
                    y = 0;
                    w = GWS(47);
                    h = GHS(56);
                    colorBackground[] = {0.1, 0.1, 0.1, 0.5};
                };
                class head: ctrlStaticBackground {
                    x = 0;
                    y = 0;
                    w = GWS(47);
                    h = GHS(5);
                    colorBackground[] = {0.1, 0.1, 0.1, 0.8};
                };
                STAT(0)
                STAT(1)
                STAT(2)
                STAT(3)
                STAT(4)
                class prev: ctrlButton {
                    idc = 52;
                    style = 2;
                    text = "<";
                    colorBackground[] = {0, 0, 0, 0};
                    colorBackgroundDisabled[] = {0, 0, 0, 0};
                    onButtonClick = "[-1] call axr_veh_fnc_stats";
                    x = 0;
                    y = 0;
                    w = GWS(5);
                    h = GHS(5);
                    sizeEx = GHS(5.5);
                };
                class next: prev {
                    idc = 53;
                    text = ">";
                    onButtonClick = "[1] call axr_veh_fnc_stats";
                    x = GWS(42);
                };
                class page: RscText {
                    idc = 54;
                    style = 2;
                    shadow = 2;
                    x = GWS(5);
                    y = 0;
                    w = GWS(37);
                    h = GHS(5);
                    sizeEx = GHS(5);
                    text = "";
                };
            };
        };
        class listLeft: RscListBox {
            idc = 13;
            colorBackground[] = {0, 0, 0, 0};
            colorSelectBackground[] = {1, 1, 1, 0.5};
            colorSelectBackground2[] = {1, 1, 1, 0.5};
            colorPictureSelected[] = {1, 1, 1, 1};
            colorSelect[] = {1, 1, 1, 1};
            colorSelect2[] = {1, 1, 1, 1};
            colorPictureRightSelected[] = {1, 1, 1, 1};
            colorTextRight[] = {0.5, 0.5, 0.5, 1};
            onLBSelChanged = CALL(selLeft);
            x = LX(13);
            y = TY(14);
            w = GWS(80);
            h = QQ(safeZoneH - 16.5 * GH);
            sizeEx = AXR_SIZE;
            rowHeight = AXR_ROW;
        };
        class listRight: listLeft {
            idc = 14;
            onLBSelChanged = CALL(selRight);
            onLBDblClick = "";
            x = RX(113);
            h = QQ(safeZoneH - 28.5 * GH);
        };
        class listAmount: RscListNBox {
            idc = 15;
            colorBackground[] = {0, 0, 0, 0};
            colorSelectBackground[] = {1, 1, 1, 0.5};
            colorSelectBackground2[] = {1, 1, 1, 0.5};
            colorPictureSelected[] = {1, 1, 1, 1};
            colorSelect[] = {1, 1, 1, 1};
            colorSelect2[] = {1, 1, 1, 1};
            colorPictureRightSelected[] = {1, 1, 1, 1};
            colorTextRight[] = {0.5, 0.5, 0.5, 0};
            columns[] = {0.07, 0.15, 0.75};   // as ACE's: the game puts - and + at the ends of the marked row
            idcLeft = 101;
            idcRight = 102;
            drawSideArrows = 1;
            disableOverflow = 1;
            x = RX(113);
            y = TY(14);
            w = GWS(80);
            h = QQ(safeZoneH - 28.5 * GH);
            sizeEx = AXR_SIZE;
            rowHeight = AXR_ROW;
        };
        class sortLeft: RscCombo {
            idc = 16;
            x = LX(13);
            y = TY(8);
            w = GWS(40);
            h = GHS(6);
            sizeEx = GHS(5);
            onLBSelChanged = "['left', _this] call axr_veh_fnc_sorts";
        };
        class sortLeftDir: sortLeft {
            idc = 161;
            x = LX(53);
        };
        class sortRight: sortLeft {
            idc = 17;
            x = RX(113);
            onLBSelChanged = "['right', _this] call axr_veh_fnc_sorts";
        };
        class sortRightDir: sortRight {
            idc = 171;
            x = RX(73);
        };
        class searchLeft: ctrlEdit {
            idc = 18;
            onEditChanged = "['fillLeft'] call axr_veh_fnc_later";
            onMouseButtonClick = "if ((_this select 1) == 1) then {(_this select 0) ctrlSetText ''; ['fillLeft'] call axr_veh_fnc_later}";
            x = LX(13);
            y = TY(1.8);
            w = GWS(74);
            h = GHS(6);
            sizeEx = GHS(6);
        };
        class searchLeftButton: ctrlButtonPicture {
            idc = 181;
            text = "\a3\Ui_f\data\GUI\RscCommon\RscButtonSearch\search_start_ca.paa";
            colorBackground[] = {0, 0, 0, 0.5};
            onButtonClick = "ctrlSetFocus ((ctrlParent (_this select 0)) displayCtrl 18)";
            x = LX(87);
            y = TY(1.8);
            w = GWS(6);
            h = GHS(6);
        };
        class searchRight: searchLeft {
            idc = 19;
            onEditChanged = "['fillRight'] call axr_veh_fnc_later";
            onMouseButtonClick = "if ((_this select 1) == 1) then {(_this select 0) ctrlSetText ''; ['fillRight'] call axr_veh_fnc_later}";
            x = RX(107);
        };
        class searchRightButton: searchLeftButton {
            idc = 191;
            onButtonClick = "ctrlSetFocus ((ctrlParent (_this select 0)) displayCtrl 19)";
            x = RX(113);
        };
        // crew tab: seats on top, equipment below (axr_veh_fnc_equip places them)
        class seatsTitle: ctrlStaticBackground {
            idc = 68;
            style = 0;
            show = 0;
            text = "$STR_axr_veh_seats";
            font = "RobotoCondensed";
            colorBackground[] = {0, 0, 0, 0.8};
            colorText[] = {1, 1, 1, 1};
            x = RX(113);
            y = TY(14);
            w = GWS(80);
            h = GHS(7);
            sizeEx = GHS(5.5);
        };
        class equipFrame: RscFrame {
            idc = 70;
            show = 0;
            x = 0;
            y = 0;
            w = 0;
            h = 0;
            colorText[] = {0, 0, 0, 1};
        };
        class equipBack: ctrlStaticBackground {
            idc = 60;
            show = 0;
            x = 0;
            y = 0;
            w = 0;
            h = 0;
            colorBackground[] = {0, 0, 0, 0.5};
        };
        class equipTitle: seatsTitle {
            idc = 61;
            text = "$STR_axr_veh_equip";
        };
        class equipFromTitle: seatsTitle {
            idc = 62;
            text = "$STR_axr_veh_equip_from";
            colorBackground[] = {0, 0, 0, 0.4};
            colorText[] = {0.75, 0.75, 0.75, 1};
            sizeEx = GHS(5);
        };
        class equipToTitle: equipFromTitle {
            idc = 63;
            text = "";
        };
        class equipLine: equipBack {
            idc = 71;
            colorBackground[] = {1, 1, 1, 0.25};
        };
        class equipFrom: listLeft {
            idc = 64;
            show = 0;
            onLBSelChanged = "['from', _this select 1] call axr_veh_fnc_equip";
            onLBDblClick = "['edit'] call axr_veh_fnc_equip";
            x = 0;
            y = 0;
            w = GWS(39.5);
            h = GHS(40);
        };
        class equipTo: equipFrom {
            idc = 65;
            onLBSelChanged = "['to', _this select 1] call axr_veh_fnc_equip";
            onLBDblClick = "";
        };
        class equipEdit: ctrlButton {
            idc = 66;
            show = 0;
            text = "$STR_axr_veh_equip_edit";
            tooltip = "$STR_axr_veh_equip_tip";
            colorBackground[] = {0, 0, 0, 0.8};
            onButtonClick = "['edit'] call axr_veh_fnc_equip";
            x = 0;
            y = 0;
            w = GWS(25.33);
            h = GHS(7);
            sizeEx = GHS(5);
        };
        class equipOne: equipEdit {
            idc = 67;
            text = "$STR_axr_veh_equip_one";
            tooltip = "$STR_axr_veh_equip_one_tip";
            onButtonClick = "['one'] call axr_veh_fnc_equip";
        };
        class equipAll: equipEdit {
            idc = 69;
            text = "$STR_axr_veh_equip_none";
            tooltip = "$STR_axr_veh_equip_none_tip";
            onButtonClick = "['all'] call axr_veh_fnc_equip";
        };
        TABL(0,"\a3\Ui_f\data\GUI\Rsc\RscDisplayGarage\Car_ca.paa","$STR_A3_RscDisplayGarage_tab_Car")
        TABL(1,"\a3\Ui_f\data\GUI\Rsc\RscDisplayGarage\Tank_ca.paa","$STR_A3_RscDisplayGarage_tab_Tank")
        TABL(2,"\a3\Ui_f\data\GUI\Rsc\RscDisplayGarage\Helicopter_ca.paa","$STR_A3_RscDisplayGarage_tab_Helicopter")
        TABL(3,"\a3\Ui_f\data\GUI\Rsc\RscDisplayGarage\Plane_ca.paa","$STR_A3_RscDisplayGarage_tab_Plane")
        TABL(4,"\a3\Ui_f\data\GUI\Rsc\RscDisplayGarage\Naval_ca.paa","$STR_A3_RscDisplayGarage_tab_Naval")
        TABL(5,"\a3\Ui_f\data\GUI\Rsc\RscDisplayGarage\Static_ca.paa","$STR_A3_RscDisplayGarage_tab_Static")
        TABR(0,"\a3\Ui_f\data\GUI\Rsc\RscDisplayGarage\TextureSources_ca.paa","$STR_axr_veh_paint")
        TABR(1,"\a3\Ui_f\data\GUI\Rsc\RscDisplayGarage\AnimationSources_ca.paa","$STR_axr_veh_parts")
        TABR(2,"\a3\Ui_f\data\IGUI\Cfg\Actions\reammo_ca.paa","$STR_axr_veh_pylons")
        TABR(3,"\a3\Ui_f\data\GUI\Rsc\RscDisplayGarage\Crew_ca.paa","$STR_axr_veh_crew")
        TABR(4,"\a3\Ui_f\data\IGUI\Cfg\Actions\gear_ca.paa","$STR_axr_veh_cargo")
        TABG(5,0,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\PrimaryWeapon_ca.paa","$STR_A3_RscDisplayArsenal_tab_PrimaryWeapon")
        TABG(6,1,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\Handgun_ca.paa","$STR_A3_RscDisplayArsenal_tab_Handgun")
        TABG(7,2,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\SecondaryWeapon_ca.paa","$STR_A3_RscDisplayArsenal_tab_SecondaryWeapon")
        TABG(8,3,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\Headgear_ca.paa","$STR_A3_RscDisplayArsenal_tab_Headgear")
        TABG(9,4,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\Uniform_ca.paa","$STR_A3_RscDisplayArsenal_tab_Uniform")
        TABG(10,5,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\Vest_ca.paa","$STR_A3_RscDisplayArsenal_tab_Vest")
        TABG(11,6,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\Backpack_ca.paa","$STR_A3_RscDisplayArsenal_tab_Backpack")
        TABG(12,7,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\Goggles_ca.paa","$STR_A3_RscDisplayArsenal_tab_Goggles")
        TABG(13,8,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\NVGs_ca.paa","$STR_A3_RscDisplayArsenal_tab_NVGs")
        TABG(14,9,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\Binoculars_ca.paa","$STR_A3_RscDisplayArsenal_tab_Binoculars")
        TABG(15,10,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\Map_ca.paa","$STR_A3_RscDisplayArsenal_tab_Map")
        TABG(16,11,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\GPS_ca.paa","$STR_A3_RscDisplayArsenal_tab_GPS")
        TABG(17,12,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\Radio_ca.paa","$STR_A3_RscDisplayArsenal_tab_Radio")
        TABG(18,13,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\Compass_ca.paa","$STR_A3_RscDisplayArsenal_tab_Compass")
        TABG(19,14,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\Watch_ca.paa","$STR_A3_RscDisplayArsenal_tab_Watch")
        TABH(20,0,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\ItemOptic_ca.paa","$STR_A3_RscDisplayArsenal_tab_ItemOptic")
        TABH(21,1,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\ItemAcc_ca.paa","$STR_A3_RscDisplayArsenal_tab_ItemAcc")
        TABH(22,2,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\ItemMuzzle_ca.paa","$STR_A3_RscDisplayArsenal_tab_ItemMuzzle")
        TABH(23,3,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\ItemBipod_ca.paa","$STR_A3_RscDisplayArsenal_tab_ItemBipod")
        TABH(24,4,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\CargoMag_ca.paa","$STR_A3_RscDisplayArsenal_tab_CargoMag")
        TABH(25,5,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\CargoMagAll_ca.paa","$STR_A3_RscDisplayArsenal_tab_CargoMagAll")
        TABH(26,6,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\CargoThrow_ca.paa","$STR_A3_RscDisplayArsenal_tab_CargoThrow")
        TABH(27,7,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\CargoPut_ca.paa","$STR_A3_RscDisplayArsenal_tab_CargoPut")
        TABH(28,8,"\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\CargoMisc_ca.paa","$STR_A3_RscDisplayArsenal_tab_CargoMisc")
        // what ACE and other mods add with ace_arsenal_fnc_addRightPanelButton (axr_veh_fnc_custom)
        TABH(29,9,"","")
        TABH(30,10,"","")
        TABH(31,11,"","")
        TABH(32,12,"","")
        TABH(33,13,"","")
        TABH(34,14,"","")
        TABH(35,15,"","")
        TABH(36,16,"","")
        TABH(37,17,"","")
        TABH(38,18,"","")
    };
};

// loadouts: place and look of ACE's window for them, the vehicle stays in the picture
class axr_veh_loadoutsDisplay {
    idd = 9990121;
    enableSimulation = 1;
    movingEnable = 0;
    onUnload = "['closed'] call axr_veh_fnc_loadouts";
    class ControlsBackground {
        class back: ctrlStaticBackground {
            x = RX(180);
            y = TY(5);
            w = GWS(160);
            h = QQ(safeZoneH - 45 * GH);
            colorBackground[] = {0.13, 0.13, 0.13, 0.9};
        };
        class frame: RscFrame {
            x = RX(180);
            y = TY(5);
            w = GWS(160);
            h = QQ(safeZoneH - 45 * GH);
            colorText[] = {0, 0, 0, 1};
        };
        class title: ctrlStaticTitle {
            idc = 10;
            style = 2;
            text = "";
            x = RX(180);
            y = TY(5);
            w = GWS(160);
            h = GHS(5);
            sizeEx = GHS(5);
        };
    };
    class Controls {
        class list: RscListNBox {
            idc = 1;
            // public, name, picture and name of the vehicle, who shares it
            columns[] = {0, 0.05, 0.4, 0.52, 0.78};
            drawSideArrows = 0;
            disableOverflow = 1;
            idcLeft = -1;
            idcRight = -1;
            colorSelectBackground[] = {1, 1, 1, 0.5};
            colorSelectBackground2[] = {1, 1, 1, 0.5};
            colorSelect[] = {1, 1, 1, 1};
            colorSelect2[] = {1, 1, 1, 1};
            colorPictureSelected[] = {1, 1, 1, 1};
            onLBSelChanged = "['select'] call axr_veh_fnc_loadouts";
            onLBDblClick = "['load'] call axr_veh_fnc_loadouts";
            x = RX(180);
            y = TY(10);
            w = GWS(160);
            h = QQ(safeZoneH - 57 * GH);
            sizeEx = GHS(7);
        };
        class nameTitle: RscText {
            text = "$STR_DISP_GAME_NAME";
            x = RX(180);
            y = BY(46);
            w = GWS(15);
            h = GHS(5);
            sizeEx = GHS(5);
            colorBackground[] = {0, 0, 0, 0.2};
        };
        class name: ctrlEdit {
            idc = 3;
            x = RX(165);
            y = BY(46);
            w = GWS(65);
            h = GHS(5);
            sizeEx = GHS(6);
        };
        class searchButton: ctrlButtonPicture {
            idc = 13;
            text = "\a3\Ui_f\data\GUI\RscCommon\RscButtonSearch\search_start_ca.paa";
            colorBackground[] = {0, 0, 0, 0.5};
            onButtonClick = "ctrlSetFocus ((ctrlParent (_this select 0)) displayCtrl 12)";
            x = RX(25);
            y = BY(46);
            w = GWS(5);
            h = GHS(5);
        };
        class search: name {
            idc = 12;
            onEditChanged = "['fill'] call axr_veh_fnc_loadouts";
            onMouseButtonClick = "if ((_this select 1) == 1) then {(_this select 0) ctrlSetText ''; ['fill'] call axr_veh_fnc_loadouts}";
            x = RX(97);
            w = GWS(72);
        };
        class save: ctrlButton {
            idc = 4;
            text = "$STR_ace_arsenal_buttonSaveText";
            colorBackground[] = {0, 0, 0, 0.8};
            onButtonClick = "['save'] call axr_veh_fnc_loadouts";
            x = RX(180);
            y = BY(39);
            w = GWS(30);
            h = GHS(10);
            sizeEx = GHS(5);
        };
        class rename: save {
            idc = 7;
            text = "$STR_ace_common_rename";
            tooltip = "";
            onButtonClick = "['rename'] call axr_veh_fnc_loadouts";
            x = RX(147.5);
        };
        class load: save {
            idc = 5;
            text = "$STR_ace_arsenal_buttonLoadText";
            tooltip = "$STR_axr_veh_loadout_load_tip";
            onButtonClick = "['load'] call axr_veh_fnc_loadouts";
            x = RX(115);
        };
        class share: save {
            idc = 8;
            text = "$STR_ace_arsenal_buttonSharePrivateText";
            tooltip = "$STR_ace_arsenal_buttonShareTooltip";
            onButtonClick = "['share'] call axr_veh_fnc_loadouts";
            x = RX(82.5);
        };
        class remove: save {
            idc = 6;
            text = "$STR_ace_arsenal_buttonDeleteText";
            tooltip = "";
            colorBackgroundActive[] = {0.5, 0, 0, 1};
            onButtonClick = "['delete'] call axr_veh_fnc_loadouts";
            x = RX(50);
        };
        class message: RscText {
            idc = 9;
            fade = 1;
            style = 2;
            shadow = 0;
            colorBackground[] = {0, 0, 0, 0.7};
            text = "";
            x = RX(180);
            y = BY(26);
            w = GWS(160);
            h = GHS(10);
            sizeEx = GHS(5);
        };
        class tabBack0: ctrlStaticBackground {
            idc = 30;
            x = QQ(safeZoneX + 0.5 * safeZoneW + (-80.5) * GW);
            y = BY(9);
            w = GWS(52);
            h = GHS(7);
            colorBackground[] = {0, 0, 0, 0.8};
        };
        class tab0: ctrlButton {
            idc = 20;
            x = QQ(safeZoneX + 0.5 * safeZoneW + (-80.5) * GW);
            y = BY(9);
            w = GWS(52);
            h = GHS(7);
            sizeEx = GHS(5);
            colorBackground[] = {0, 0, 0, 0};
            text = "$STR_ace_arsenal_tabMyLoadoutsText";
            tooltip = "$STR_axr_veh_loadout_my_tip";
            onButtonClick = "['tab', 0] call axr_veh_fnc_loadouts";
        };
        class tabBack1: ctrlStaticBackground {
            idc = 31;
            x = QQ(safeZoneX + 0.5 * safeZoneW + (-26) * GW);
            y = BY(9);
            w = GWS(52);
            h = GHS(7);
            colorBackground[] = {0, 0, 0, 0.8};
        };
        class tab1: ctrlButton {
            idc = 21;
            x = QQ(safeZoneX + 0.5 * safeZoneW + (-26) * GW);
            y = BY(9);
            w = GWS(52);
            h = GHS(7);
            sizeEx = GHS(5);
            colorBackground[] = {0, 0, 0, 0};
            text = "$STR_ace_arsenal_tabDefaultLoadoutsText";
            tooltip = "$STR_axr_veh_loadout_default_tip";
            onButtonClick = "['tab', 1] call axr_veh_fnc_loadouts";
        };
        class tabBack2: ctrlStaticBackground {
            idc = 32;
            x = QQ(safeZoneX + 0.5 * safeZoneW + (28.5) * GW);
            y = BY(9);
            w = GWS(52);
            h = GHS(7);
            colorBackground[] = {0, 0, 0, 0.8};
        };
        class tab2: ctrlButton {
            idc = 22;
            x = QQ(safeZoneX + 0.5 * safeZoneW + (28.5) * GW);
            y = BY(9);
            w = GWS(52);
            h = GHS(7);
            sizeEx = GHS(5);
            colorBackground[] = {0, 0, 0, 0};
            text = "$STR_ace_arsenal_tabSharedLoadoutsText";
            tooltip = "$STR_axr_veh_loadout_public_tip";
            onButtonClick = "['tab', 2] call axr_veh_fnc_loadouts";
        };
        class close: save {
            idc = 2;
            text = "$STR_ace_arsenal_buttonCloseText";
            onButtonClick = "(ctrlParent (_this select 0)) closeDisplay 2";
            x = RX(32);
            y = BY(9);
            h = GHS(7);
        };
    };
};

// --- entries where ACE has its Arsenal ---------------------------------------------------------------------------------------

// editor, right click on a vehicle: a submenu as ACE's for soldiers
class Display3DEN {
    class ContextMenu: ctrlMenu {
        class Items {
            class Garage {
                items[] = {"axr_veh_open", "axr_veh_bi"};
            };
            class axr_veh_bi {
                text = "BI Virtual Garage";
                action = "['garage'] call bis_fnc_3DENEntityMenu;";
                value = 0;
                data = "Garage";
                opensNewWindow = 1;
            };
            class axr_veh_open: axr_veh_bi {
                text = "$STR_axr_veh_title";
                action = "call axr_veh_fnc_open3DEN";
            };
        };
    };
};

// editor, attributes of a vehicle: gives it the Vehicle Arsenal in the mission
class Cfg3DEN {
    // default loadouts, stored with the mission as ACE stores its own; never shown
    class Mission {
        class axr_veh_dummy {
            displayName = "Vehicle Arsenal";
            class AttributeCategories {
                class axr_vehicles {
                    class Attributes {
                        class axr_veh_defaults {
                            property = "axr_veh_defaults";
                            value = 0;
                            expression = "if (!is3DEN && {isServer}) then {axr_veh_defaults = _value; publicVariable 'axr_veh_defaults'}";
                            defaultValue = "[]";
                            validate = "none";
                        };
                    };
                };
            };
        };
    };
    // in the config, not by command: a preview clears the variables but not the handlers, they would come twice
    class EventHandlers {
        class axr_vehicles {
            onUndo = "[] spawn {uiSleep 0.05; isNil {call axr_veh_fnc_undo3DEN}}";
            onRedo = "[] spawn {uiSleep 0.05; isNil {call axr_veh_fnc_undo3DEN}}";
            onHistoryChange = "if (!isNil 'axr_veh_seated') then {[] spawn {uiSleep 0.2; isNil {['check'] call axr_veh_fnc_seat3DEN}}}";
            onMissionLoad = "[] spawn {uiSleep 0.5; isNil {['load'] call axr_veh_fnc_seat3DEN}}";
            onMissionPreviewEnd = "[] spawn {uiSleep 0.5; isNil {['load'] call axr_veh_fnc_seat3DEN}}";
            onPaste = "[] spawn {uiSleep 0.2; isNil {['load'] call axr_veh_fnc_seat3DEN}}";
            onPasteUnitOrig = "[] spawn {uiSleep 0.2; isNil {['load'] call axr_veh_fnc_seat3DEN}}";
        };
    };
    class Object {
        class AttributeCategories {
            class axr_vehicles {
                displayName = "$STR_axr_veh_title";
                collapsed = 1;
                class Attributes {
                    class axr_veh_box {
                        property = "axr_veh_box";
                        control = "Checkbox";
                        displayName = "$STR_axr_veh_attr";
                        tooltip = "$STR_axr_veh_attr_tip";
                        expression = "if (!is3DEN && {_value}) then {[_this] call axr_veh_fnc_attribute}";
                        defaultValue = "false";
                        condition = "objectVehicle";
                        typeName = "BOOL";
                    };
                    class axr_veh_mode: axr_veh_box {
                        property = "axr_veh_mode";
                        displayName = "$STR_axr_veh_attr_mode";
                        tooltip = "$STR_axr_veh_attr_mode_tip";
                        expression = "if (!is3DEN) then {_this setVariable ['axr_veh_attrBlack', _value]}";
                    };
                    class axr_veh_list {
                        property = "axr_veh_list";
                        control = "Edit";
                        displayName = "$STR_axr_veh_attr_list";
                        tooltip = "$STR_axr_veh_attr_list_tip";
                        expression = "if (!is3DEN) then {_this setVariable ['axr_veh_attrList', _value]}";
                        defaultValue = "''";
                        condition = "objectVehicle";
                        typeName = "STRING";
                    };
                    // not shown (condition): who sits where, axr_veh_fnc_seat3DEN
                    class axr_veh_seatID {
                        property = "axr_veh_seatID";
                        control = "Edit";
                        displayName = "";
                        tooltip = "";
                        expression = "if (!is3DEN && {_value != ''}) then {_this setVariable ['axr_veh_seatID', _value]}";
                        defaultValue = "''";
                        condition = "0";
                        typeName = "STRING";
                    };
                    class axr_veh_seat: axr_veh_seatID {
                        property = "axr_veh_seat";
                        expression = "if (!is3DEN && {_value != ''}) then {[_this, _value] call axr_veh_fnc_seat}";
                    };
                };
            };
        };
    };
};

// Zeus: as ACE's modules
class CfgFactionClasses {
    class NO_CATEGORY;
    class axr_veh_modules: NO_CATEGORY {
        displayName = "$STR_axr_veh_title";
    };
};
class CfgVehicles {
    class Logic;
    class Module_F: Logic {};
    class axr_veh_moduleOpen: Module_F {
        author = "Miss Heda";
        category = "axr_veh_modules";
        displayName = "$STR_axr_veh_module_open";
        icon = "\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\spaceGarage_ca.paa";
        portrait = "\a3\Ui_f\data\GUI\Rsc\RscDisplayArsenal\spaceGarage_ca.paa";
        function = "axr_veh_fnc_module";
        functionPriority = 1;
        isGlobal = 1;
        isTriggerActivated = 0;
        scope = 1;
        scopeCurator = 2;
        curatorCanAttach = 1;
    };
    class axr_veh_moduleAdd: axr_veh_moduleOpen {
        displayName = "$STR_axr_veh_module_add";
    };
    class axr_veh_moduleRemove: axr_veh_moduleOpen {
        displayName = "$STR_axr_veh_module_remove";
    };
};
