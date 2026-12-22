/*
 * axr_fnc_indexNeed - builds the lookup index on a machine without interface (dedicated server, headless client)
 * the first time a lookup needs it: such a machine has no Arsenal, only other mods' calls to the ACEX lookups
 * (getConfigModel from CBA loadouts and the like). Kept in uiNamespace, so later missions of this game reuse it.
 */
if (!axr_indexLazy) exitWith {};
axr_indexLazy = false;
private _index = uiNamespace getVariable "axr_index";
if (isNil "_index") then {_index = call axr_fnc_buildIndex};
axr_models = _index get "models";
axr_classSeq = _index get "classSeq";
axr_seqRec = _index get "seqRec";
axr_seqKey = _index getOrDefault ["seqKey", []];
