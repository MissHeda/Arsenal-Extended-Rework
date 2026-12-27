// phase garage runs in ACE's own test mission: the test starts there with it
class CfgPatches {
    class axr_test {
        units[] = {};
        weapons[] = {};
        requiredVersion = 2;
        requiredAddons[] = {"cba_main", "cba_xeh"};
    };
};
class CfgMissions {
    class MPMissions {
        class AXR_Test {
            briefingName = "AXR Test";
            directory = "z\axr_test\missions\AXR_Test.VR";
        };
    };
};
class Extended_PostInit_EventHandlers {
    class axr_test {
        init = "if (missionName == 'Arsenal' && {(uiNamespace getVariable ['axrtest_phase', '']) in ['garage', 'fresh', 'loadmissace']}) then {call compile preprocessFileLineNumbers '\z\axr_test\missions\AXR_Test.VR\init.sqf'}";
    };
};
// phase mphost: no mission runs in the menus, so a map control's Draw event is the clock there (menu.sqf)
class Extended_DisplayLoad_EventHandlers {
    class RscDisplayMain {axr_test = "_this call compile preprocessFileLineNumbers '\z\axr_test\menu.sqf'";};
    class RscDisplayMultiplayerSetup: RscDisplayMain {};
    class RscDisplayServerGetReady: RscDisplayMain {};
    class RscDisplayClientGetReady: RscDisplayMain {};
};
