// ACEX name "aceax_ingame": the ACE self interaction "Gear" (change sleeves, visor ... in the field).
// Class name and contract as in ACE3 Arsenal Extended 0.10.0 (ingame, MIT, Copyright (c) 2021 Julien Etelain).
class CfgPatches {
    class aceax_ingame {
        name = "Arsenal Extended Rework - ingame (ACEX name)";
        author = "Miss Heda, GrueArbre";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.18;
        requiredAddons[] = {"aceax_main", "aceax_gearinfo", "A3_Data_F_Decade_Loadorder"};
        version = 0.1;
        versionStr = "0.10";
        versionAr[] = {0, 10, 0, 0};
    };
};

class CfgVehicles {
    class Man;
    class CAManBase: Man {
        class ACE_SelfActions {
            class aceax_ingame_gear {
                displayName = "$STR_aceax_ingame_Gear";
                condition = "missionNamespace getVariable ['axr_enableIngame', true]";
                icon = "\z\aceax\addons\ingame\data\gear.paa";
                exceptions[] = {"isNotInside", "isNotSitting"};
                statement = "";
                insertChildren = "_this call aceax_ingame_fnc_aceSelfActions";
                priority = 0.1;
            };
        };
    };
};
