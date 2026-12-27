// ACEX name "aceax_main": lets mods whose requiredAddons name the ACE3 Arsenal Extended addons load.
// Requires axr_core, so everything that requires an aceax_* addon loads after the code.
class CfgPatches {
    class aceax_main {
        name = "Arsenal Extended Rework - main (ACEX name)";
        author = "Miss Heda, GrueArbre";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.18;
        requiredAddons[] = {"axr_core"};
        version = 0.1;
        versionStr = "0.10";
        versionAr[] = {0, 10, 0, 0};
        // 1 = these aceax_* addons come from Arsenal Extended Rework, not from ACE3 Arsenal Extended
        axr_replacement = 1;
    };
};
