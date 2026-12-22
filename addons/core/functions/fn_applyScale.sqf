/*
 * axr_fnc_applyScale - the size settings on ACE's item lists: the font at once (ACE's own setting "font height" times
 * axr_textScale). The pictures are as high as the rows, and the engine takes those from the config when the Arsenal
 * opens (addon axr_checklist: rowHeight with axr_pictureScale), so that part shows at the next opening.
 */
private _display = axr_ars getOrDefault ["display", displayNull];
if (isNull _display) exitWith {};
private _size = (missionNamespace getVariable ["ace_arsenal_fontHeight", 4.5]) * axr_textScale * pixelH * pixelGridNoUIScale * 0.25;
{
    private _list = _display displayCtrl _x;
    _list ctrlSetFontHeight _size;
    _list ctrlCommit 0;
} forEach [13, 14, 15];
