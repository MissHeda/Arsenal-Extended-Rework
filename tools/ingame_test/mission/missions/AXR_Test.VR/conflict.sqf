// Phase "conflict": the original ACE3 Arsenal Extended - Core is loaded as well. The rework must stand down.
sleep 3;
format ["conflict %1 active %2", axr_conflict, axr_active] call axrtest_log;
[axr_conflict isNotEqualTo [] && {!axr_active}, "with the original ACEX Core loaded the rework switches itself off", str axr_conflict] call axrtest_check;
"51_conflict_message" call axrtest_shot;
[call axrtest_open, "the ACE Arsenal still opens"] call axrtest_check;
"52_conflict_arsenal" call axrtest_shot;
call axrtest_close;
