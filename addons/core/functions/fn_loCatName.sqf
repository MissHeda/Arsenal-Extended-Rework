/*
 * axr_fnc_loCatName - a typed category name without blanks at its ends and line breaks, at most 32 characters.
 * Arguments: 0: text <STRING>
 * Return: <STRING>, "" when nothing is left
 */
params [["_text", "", [""]]];
trim ((trim ((_text splitString (toString [9, 10, 13])) joinString " ")) select [0, 32])
