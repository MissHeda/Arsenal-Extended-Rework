/*
 * axr_fnc_dumpAuto - writes every group of the whitelist and every auto-detected family to the RPT and the clipboard, one line each:
 * root; family name; "whitelist" / "active" / "off" (settings, lists); class=token, class=token, ...
 * Use it to see what the detection grouped before blacklisting something.
 * Return: number of families <NUMBER>
 */
private _lines = [];
{
    if !(_x get "forced") then {continue};
    _lines pushBack format ["%1; %2; whitelist; %3", _x get "root", _x get "label", (_x get "members") joinString ", "];
} forEach axr_autoRecords;
{
    _x params ["_root", "_key", "_label", "_members"];
    // (the whitelist may have taken some of its classes, or all)
    private _active = _members findIf {
        private _m = axr_autoActive get (_root + "/" + toLowerANSI (_x select 0));
        !isNil "_m" && {((_m select 0) get "key") isEqualTo _key}
    } != -1;
    _lines pushBack format ["%1; %2; %3; %4", _root, _label, ["off", "active"] select _active,
        (_members apply {format ["%1=%2", _x select 0, _x select 1]}) joinString ", "];
} forEach (uiNamespace getVariable ["axr_auto", []]);
{[0, "auto: " + _x] call axr_fnc_log} forEach _lines;
copyToClipboard (_lines joinString endl);
count _lines
