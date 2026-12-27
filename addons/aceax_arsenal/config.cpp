// ACEX name "aceax_arsenal". ACEX's control classes are kept for scripts that create them; the
// checkbox pictures stay at their old paths. Taken from ACE3 Arsenal Extended 0.10.0 (arsenal, GPL-2.0).
// ACE's Arsenal display is NOT patched here (docs/compat.md): the option panel is created at run time.
class CfgPatches {
    class aceax_arsenal {
        name = "Arsenal Extended Rework - arsenal (ACEX name)";
        author = "Miss Heda, GrueArbre";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.18;
        requiredAddons[] = {"aceax_main", "aceax_gearinfo"};
        version = 0.1;
        versionStr = "0.10";
        versionAr[] = {0, 10, 0, 0};
    };
};

class RscText;
class RscCheckBox;
class RscPicture;
class RscButton;
class RscPictureKeepAspect;
class RscEdit;

class aceax_arsenal_configTitle: RscText
{
	sizeEx="5 * (pixelH * pixelGridNoUIScale * 0.25)";
	shadow=0;
	text="Label";
	x="0 * (pixelW * pixelGridNoUIScale * 0.25)";
	y="0 * (pixelH * pixelGridNoUIScale * 0.25)";
	w="80 * (pixelW * pixelGridNoUIScale * 0.25)";
	h="5 * (pixelH * pixelGridNoUIScale * 0.25)";
};
class aceax_arsenal_valueImage: RscPicture
{
	text="";
	x="0 * (pixelW * pixelGridNoUIScale * 0.25)";
	y="0 * (pixelH * pixelGridNoUIScale * 0.25)";
	w="19.5 * (pixelW * pixelGridNoUIScale * 0.25)";
	h="10 * (pixelH * pixelGridNoUIScale * 0.25)";
	colorBackground[]={0,0,0,1};
	style=144;
	tileH=0.5128;
	tileW=1;
};
class aceax_arsenal_valueImageCenterSquare: RscPictureKeepAspect
{
	text="";
	x="0 * (pixelW * pixelGridNoUIScale * 0.25)";
	y="0 * (pixelH * pixelGridNoUIScale * 0.25)";
	w="19.5 * (pixelW * pixelGridNoUIScale * 0.25)";
	h="10 * (pixelH * pixelGridNoUIScale * 0.25)";
	colorBackground[]={0,0,0,1};
};
class aceax_arsenal_textBox: RscEdit
{
	text="";
	x="0 * (pixelW * pixelGridNoUIScale * 0.25)";
	y="0 * (pixelH * pixelGridNoUIScale * 0.25)";
	w="80 * (pixelW * pixelGridNoUIScale * 0.25)";
	h="8 * (pixelH * pixelGridNoUIScale * 0.25)";
};
class aceax_arsenal_valueCheckbox: RscCheckBox
{
	x="0 * (pixelW * pixelGridNoUIScale * 0.25)";
	y="0 * (pixelH * pixelGridNoUIScale * 0.25)";
	w="19.5 * (pixelW * pixelGridNoUIScale * 0.25)";
	h="10 * (pixelH * pixelGridNoUIScale * 0.25)";
	textureChecked="\z\aceax\addons\arsenal\data\ui\checked.paa";
	textureUnchecked="\z\aceax\addons\arsenal\data\ui\unchecked.paa";
	textureFocusedChecked="\z\aceax\addons\arsenal\data\ui\checked.paa";
	textureFocusedUnchecked="\z\aceax\addons\arsenal\data\ui\unchecked.paa";
	textureHoverChecked="\z\aceax\addons\arsenal\data\ui\checked.paa";
	textureHoverUnchecked="\z\aceax\addons\arsenal\data\ui\unchecked.paa";
	texturePressedChecked="\z\aceax\addons\arsenal\data\ui\checked.paa";
	texturePressedUnchecked="\z\aceax\addons\arsenal\data\ui\unchecked.paa";
	textureDisabledChecked="\z\aceax\addons\arsenal\data\ui\disabled.paa";
	textureDisabledUnchecked="\z\aceax\addons\arsenal\data\ui\disabled.paa";
	colorDisabled[]={0.1,0.1,0.1,0.5};
	colorBackgroundDisabled[]={0.6,0.6,0.6,0.25};
};
class aceax_arsenal_valueButton: RscButton
{
	tooltipColorText[]={1,1,1,1};
	tooltipColorBox[]={0,0,0,0};
	tooltipColorShade[]={0,0,0,1};
	text="Label";
	sizeEx="5 * (pixelH * pixelGridNoUIScale * 0.25)";
	x="0 * (pixelW * pixelGridNoUIScale * 0.25)";
	y="0 * (pixelH * pixelGridNoUIScale * 0.25)";
	w="19.5 * (pixelW * pixelGridNoUIScale * 0.25)";
	h="10 * (pixelH * pixelGridNoUIScale * 0.25)";
	colorText[]={1,1,1,1};
	colorBackground[]={0,0,0,0};
	colorFocused[]={0,0,0,0};
	colorShadow[]={0,0,0,0};
	colorBorder[]={0,0,0,0};
	colorBackgroundActive[]={0.5,0.5,0.5,0.2};
	colorDisabled[]={0.8,0.8,0.8,0.8};
	colorBackgroundDisabled[]={0,0,0,0};
	onSetFocus="ace_arsenal_leftTabFocus = true";
	onKillFocus="ace_arsenal_leftTabFocus = false";
};
