/*
 * axr_fnc_groupSay - why entries of the whitelist "always group" made no group, for the note of the settings window.
 * The first two entries: the note is small.
 * Return: <STRING> "" when every entry made its group
 */
((axr_groupNotes select [0, 2]) apply {
    _x params ["_entry", "_n", "_fits"];
    private _key = switch (true) do {
        case (_n > axr_groupMax): {"STR_axr_set_white_many"};
        case (_fits): {"STR_axr_set_white_few"};
        default {"STR_axr_set_white_none"};
    };
    format [localize _key, _entry, _n, axr_groupMax]
}) joinString " "
