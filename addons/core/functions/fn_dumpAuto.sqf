/*
 * axr_fnc_dumpAuto - writes every auto-detected family to the RPT and the clipboard, one line each:
 * root; family name; "active" / "off" (settings, blacklists); class=token, class=token, ...
 * Use it to see what the detection grouped before blacklisting something.
 * Return: number of families <NUMBER>
 */
private _lines = [];
{
    _x params ["_root", "", "_label", "_members"];
    private _active = !isNil {axr_autoActive get (_root + "/" + toLowerANSI ((_members select 0) select 0))};
    _lines pushBack format ["%1; %2; %3; %4", _root, _label, ["off", "active"] select _active,
        (_members apply {format ["%1=%2", _x select 0, _x select 1]}) joinString ", "];
} forEach (uiNamespace getVariable ["axr_auto", []]);
{[0, "auto: " + _x] call axr_fnc_log} forEach _lines;
copyToClipboard (_lines joinString endl);
count _lines
