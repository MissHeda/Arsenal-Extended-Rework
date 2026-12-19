// Phase "probe": is the Arsenal drawn while a child display is open over it? An empty child display, then a dialog.
call axrtest_open;
private _d = call axrtest_display;
"41_arsenal" call axrtest_shot;
private _child = _d createDisplay "RscDisplayEmpty";
format ["child %1", _child] call axrtest_log;
"42_child_empty" call axrtest_shot;
_child closeDisplay 2;
sleep 1;
"43_child_closed" call axrtest_shot;
call axrtest_close;
