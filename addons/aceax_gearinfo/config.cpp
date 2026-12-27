// ACEX name "aceax_gearinfo": base option classes, pictures and strings other mods' XtdGear data
// inherits from or names by path. Content taken from ACE3 Arsenal Extended 0.10.0 (gearinfo, MIT,
// Copyright (c) 2021 Julien Etelain, see docs/LICENSE-MIT-ACEX.txt). The code lives in axr_core.
class CfgPatches {
    class aceax_gearinfo {
        name = "Arsenal Extended Rework - gearinfo (ACEX name)";
        author = "Miss Heda, GrueArbre";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.18;
        requiredAddons[] = {"aceax_main"};
        version = 0.1;
        versionStr = "0.10";
        versionAr[] = {0, 10, 0, 0};
    };
};

class XtdGearModels
{
	class CamoBase
	{
		label="$STR_aceax_gearinfo_Camo";
		icon="\z\aceax\addons\gearinfo\data\ui\camo.paa";
		changeingame=0;
		values[]={};
		class WHT
		{
			label="$STR_aceax_gearinfo_White";
			image="\z\aceax\addons\gearinfo\data\camo\wht.paa";
		};
		class BLK
		{
			label="$STR_aceax_gearinfo_Black";
			image="\z\aceax\addons\gearinfo\data\camo\blk.paa";
		};
		class BLU
		{
			label="$STR_aceax_gearinfo_Blue";
			image="\z\aceax\addons\gearinfo\data\camo\blu.paa";
		};
		class CYT
		{
			label="Coyote";
			image="#(rgb,8,8,3)color(0.85,0.77,0.65,1)";
		};
		class CBR
		{
			label="CBR";
			description="Coyote Brown";
			image="#(rgb,8,8,3)color(0.55,0.38,0.25,1)";
		};
		class FDE
		{
			label="FDE";
			description="Flat Dark Earth";
			image="#(rgb,8,8,3)color(0.56,0.48,0.38,1)";
		};
		class GRN
		{
			label="$STR_aceax_gearinfo_Green";
			image="#(rgb,8,8,3)color(0.34,0.4,0.26,1)";
		};
		class GRY
		{
			label="$STR_aceax_gearinfo_Grey";
			image="\z\aceax\addons\gearinfo\data\camo\gry.paa";
		};
		class KHK
		{
			label="$STR_aceax_gearinfo_Khaki";
			image="\z\aceax\addons\gearinfo\data\camo\khk.paa";
		};
		class OLI
		{
			label="$STR_aceax_gearinfo_Olive";
			image="#(rgb,8,8,3)color(0.43,0.48,0.28,1)";
		};
		class OD
		{
			label="OD";
			description="Olive Drab";
			image="#(rgb,8,8,3)color(0.3,0.29,0.24,1)";
		};
		class NAV
		{
			label="$STR_aceax_gearinfo_Navy";
			image="\z\aceax\addons\gearinfo\data\camo\nav.paa";
		};
		class RGR
		{
			label="RGR";
			description="Ranger Green";
			image="\z\aceax\addons\gearinfo\data\camo\rgr.paa";
		};
		class TAN
		{
			label="$STR_aceax_gearinfo_Tan";
			image="#(rgb,8,8,3)color(0.49,0.43,0.33,1)";
		};
		class ONU
		{
			label="ONU";
			image="#(rgb,8,8,3)color(0.38,0.48,0.61,1)";
		};
		class 6CDP
		{
			label="6CDP";
			description="6-Color Desert Pattern; AKA Chocolate-Chip Camouflage";
			image="\z\aceax\addons\gearinfo\data\camo\6cdp.paa";
		};
		class ALP
		{
			label="Alpenflage";
			image="\z\aceax\addons\gearinfo\data\camo\alp.paa";
		};
		class AOR1
		{
			label="AOR1";
			image="\z\aceax\addons\gearinfo\data\camo\aor1.paa";
		};
		class AOR2
		{
			label="AOR2";
			image="\z\aceax\addons\gearinfo\data\camo\aor2.paa";
		};
		class ATT
		{
			label="ATT";
			image="\z\aceax\addons\gearinfo\data\camo\att.paa";
		};
		class DCP
		{
			label="DCP";
			description="Desert Camouflage Pattern";
			image="\z\aceax\addons\gearinfo\data\camo\dcp.paa";
		};
		class DPM
		{
			label="DPM";
			description="Disruptive Pattern Material";
			image="\z\aceax\addons\gearinfo\data\camo\dpm.paa";
		};
		class FLCK
		{
			label="Flecktarn";
			image="\z\aceax\addons\gearinfo\data\camo\flck.paa";
		};
		class EMR_SUM
		{
			label="EMR-Sum";
			description="EMR-Summer";
			image="\z\aceax\addons\gearinfo\data\camo\emr_sum.paa";
		};
		class EMR_DES
		{
			label="EMR-Des";
			description="EMR-Desert";
			image="\z\aceax\addons\gearinfo\data\camo\emr_des.paa";
		};
		class ERDL_H
		{
			label="ERDL-H";
			description="ERDL Highland";
			image="\z\aceax\addons\gearinfo\data\camo\erdl_highland.paa";
		};
		class ERDL_L
		{
			label="ERDL-L";
			description="ERDL Lowland";
			image="\z\aceax\addons\gearinfo\data\camo\erdl_lowland.paa";
		};
		class FLRA
		{
			label="Flora";
			image="\z\aceax\addons\gearinfo\data\camo\flora.paa";
		};
		class M81
		{
			label="M81";
			description="M81 Woodland";
			image="\z\aceax\addons\gearinfo\data\camo\m81.paa";
		};
		class MTP
		{
			label="MTP";
			description="Multi-Terrain Pattern";
			image="\z\aceax\addons\gearinfo\data\camo\mtp.paa";
		};
		class Tropic
		{
			label="Tropic";
			image="\z\aceax\addons\gearinfo\data\camo\tropic.paa";
		};
		class MRPT_D
		{
			label="MARPAT-D";
			description="MARPAT Desert";
			image="\z\aceax\addons\gearinfo\data\camo\mrpt_d.paa";
		};
		class MRPT_WD
		{
			label="MARPAT-WD";
			description="MARPAT Woodland";
			image="\z\aceax\addons\gearinfo\data\camo\mrpt_wd.paa";
		};
		class MC
		{
			label="MC";
			description="MultiCam";
			image="\z\aceax\addons\gearinfo\data\camo\mc.paa";
		};
		class MCB
		{
			label="MCB";
			description="MultiCam Black";
			image="\z\aceax\addons\gearinfo\data\camo\mcb.paa";
		};
		class MCD
		{
			label="MCD";
			description="MultiCam Desert";
			image="\z\aceax\addons\gearinfo\data\camo\mcd.paa";
		};
		class MCT
		{
			label="MCT";
			description="MultiCam Tropic";
			image="\z\aceax\addons\gearinfo\data\camo\mct.paa";
		};
		class MCW
		{
			label="MCW";
			description="MultiCam Woodland";
			image="\z\aceax\addons\gearinfo\data\camo\mcw.paa";
		};
		class OCP
		{
			label="OCP";
			description="Operational Camouflage Pattern";
			image="\z\aceax\addons\gearinfo\data\camo\ocp.paa";
		};
		class OEF_CP: MC
		{
			label="OEF-CP";
			description="Operation Enduring Freedom Camouflage Pattern";
		};
		class UCP
		{
			label="UCP";
			description="Universal Camouflage Pattern";
			image="\z\aceax\addons\gearinfo\data\camo\ucp.paa";
		};
		class TSD
		{
			label="TSD";
			description="Tiger Stripe Desert";
			image="\z\aceax\addons\gearinfo\data\camo\tsd.paa";
		};
		class TSW
		{
			label="TSW";
			description="Tiger Stripe Woodland";
			image="\z\aceax\addons\gearinfo\data\camo\tsw.paa";
		};
		class VSR
		{
			label="VSR";
			image="\z\aceax\addons\gearinfo\data\camo\vsr.paa";
		};
		class AAF
		{
			label="AAF";
			image="\z\aceax\addons\gearinfo\data\camo\aaf.paa";
		};
		class EAF
		{
			label="EAF";
			image="\z\aceax\addons\gearinfo\data\camo\eaf.paa";
		};
		class CTRG_ARID
		{
			label="Arid Daz.";
			description="CTRG Arid Dazzle";
			image="\z\aceax\addons\gearinfo\data\camo\ctrg_arid.paa";
		};
		class CTRG_URB
		{
			label="Urb. Daz.";
			description="CTRG Urban Dazzle";
			image="\z\aceax\addons\gearinfo\data\camo\ctrg_urb.paa";
		};
		class CTRG_TROP
		{
			label="Trop. Daz.";
			description="CTRG Tropic Dazzle";
			image="\z\aceax\addons\gearinfo\data\camo\ctrg_trop.paa";
		};
		class HEX
		{
			label="Hex";
			image="\z\aceax\addons\gearinfo\data\camo\csat.paa";
		};
		class GHEX
		{
			label="Grn. Hex";
			description="Green Hex";
			image="\z\aceax\addons\gearinfo\data\camo\csat_tna.paa";
		};
		class UHEX
		{
			label="Urb. Hex";
			description="Urban Hex";
			image="\z\aceax\addons\gearinfo\data\camo\csat_ou.paa";
		};
	};
	class SleevesBase
	{
		label="$STR_aceax_gearinfo_Sleeves";
		icon="\z\aceax\addons\gearinfo\data\ui\sleeves.paa";
		changeingame=1;
		values[]={};
		class Full
		{
			label="$STR_aceax_gearinfo_SleevesFull";
			actionLabel="$STR_aceax_gearinfo_SleevesFullAction";
			icon="\z\aceax\addons\gearinfo\data\ui\sleeves.paa";
		};
		class Quarter
		{
			label="$STR_aceax_gearinfo_SleevesQuarter";
			actionLabel="$STR_aceax_gearinfo_SleevesQuarterAction";
			icon="\z\aceax\addons\gearinfo\data\ui\sleeves_quarter.paa";
		};
		class Half
		{
			label="$STR_aceax_gearinfo_SleevesHalf";
			actionLabel="$STR_aceax_gearinfo_SleevesHalfAction";
			icon="\z\aceax\addons\gearinfo\data\ui\sleeves_half.paa";
		};
		class Cut
		{
			label="$STR_aceax_gearinfo_SleevesCut";
			changeingame=-1;
		};
	};
	class Faction
	{
		label="$STR_aceax_gearinfo_Faction";
		values[]={};
		alwaysSelectable=1;
		class NATO
		{
			label="$STR_aceax_gearinfo_NATOFaction";
			description="$STR_aceax_gearinfo_NATOFaction_DESC";
			image="\z\aceax\addons\gearinfo\data\faction\NATO.paa";
			faction[]={"BLU_F","BLU_T_F","BLU_W_F","BLU_CTRG_F"};
		};
		class CTRG
		{
			label="$STR_aceax_gearinfo_CTRGFaction";
			description="$STR_aceax_gearinfo_CTRGFaction_DESC";
			image="\z\aceax\addons\gearinfo\data\faction\CTRG.paa";
			faction[]={"BLU_CTRG_F"};
		};
		class USA
		{
			label="$STR_aceax_gearinfo_USAFaction";
			description="$STR_aceax_gearinfo_USAFaction_DESC";
			image="\z\aceax\addons\gearinfo\data\faction\USA.paa";
			faction[]={"BLU_F","BLU_T_F","BLU_W_F"};
		};
		class CSAT
		{
			label="$STR_aceax_gearinfo_CSATFaction";
			description="$STR_aceax_gearinfo_CSATFaction_DESC";
			image="\z\aceax\addons\gearinfo\data\faction\CSAT.paa";
			faction[]={"OPF_F","OPF_T_F","OPF_R_F"};
		};
		class AAF
		{
			label="$STR_aceax_gearinfo_AAFFaction";
			description="$STR_aceax_gearinfo_AAFFaction_DESC";
			image="\z\aceax\addons\gearinfo\data\faction\AAF.paa";
			faction[]={"IND_F"};
		};
		class FIA
		{
			label="$STR_aceax_gearinfo_FIAFaction";
			description="$STR_aceax_gearinfo_FIAFaction_DESC";
			image="\z\aceax\addons\gearinfo\data\faction\FIA.paa";
			faction[]={"BLU_G_F","OPF_G_F","IND_G_F"};
		};
		class LDF
		{
			label="$STR_aceax_gearinfo_LDFFaction";
			description="$STR_aceax_gearinfo_LDFFaction_DESC";
			image="\z\aceax\addons\gearinfo\data\faction\LDF.paa";
			faction[]={"IND_E_F"};
		};
	};
	class Conventional
	{
		class camo: CamoBase
		{
		};
		class pantscamo: CamoBase
		{
			label="$STR_aceax_gearinfo_PantsCamo";
		};
		class sleeves: SleevesBase
		{
		};
		class Faction: Faction
		{
		};
	};
	class CfgWeapons
	{
		class U_C_CBRN_Suit_01
		{
			label="CBRN Suit";
			author="Bohemia Interactive";
			options[]={"camo"};
			class camo: CamoBase
			{
				values[]={"WHT","BLU","M81","MTP","Tropic","AAF","EAF"};
			};
		};
	};
};
class XtdGearInfos
{
	class CfgWeapons
	{
		class U_C_CBRN_Suit_01_White_F
		{
			model="U_C_CBRN_Suit_01";
			camo="WHT";
		};
		class U_C_CBRN_Suit_01_Blue_F
		{
			model="U_C_CBRN_Suit_01";
			camo="BLU";
		};
		class U_B_CBRN_Suit_01_Wdl_F
		{
			model="U_C_CBRN_Suit_01";
			camo="M81";
		};
		class U_B_CBRN_Suit_01_MTP_F
		{
			model="U_C_CBRN_Suit_01";
			camo="MTP";
		};
		class U_B_CBRN_Suit_01_Tropic_F
		{
			model="U_C_CBRN_Suit_01";
			camo="Tropic";
		};
		class U_I_CBRN_Suit_01_AAF_F
		{
			model="U_C_CBRN_Suit_01";
			camo="AAF";
		};
		class U_I_E_CBRN_Suit_01_EAF_F
		{
			model="U_C_CBRN_Suit_01";
			camo="EAF";
		};
	};
};
class Cfg3DEN
{
	class Object
	{
		class AttributeCategories
		{
			class Identity
			{
				class Attributes
				{
					class aceax_textureOptions
					{
						property="aceax_textureOptions";
						control="Edit";
						displayName="Texture options (ACE Arsenal Extended)";
						tooltip="";
						expression="[_this, _value, false] call aceax_gearinfo_fnc_setTextureOptions;";
						defaultValue="''";
						condition="objectBrain";
						wikiType="[[String]]";
					};
				};
			};
		};
	};
};
