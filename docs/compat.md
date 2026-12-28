# Compatibility with ACE3 Arsenal Extended 0.10.0

Everything another mod, mission or profile can depend on, enumerated from the ACEX source
(`reference/sources/acex`), and what this mod does with it.
"kept" = same name and same contract. "shim" = same name, works, but implemented differently.
"dropped" = not provided, with the reason.

## Rule when the original ACEX is loaded as well

Not supported. This mod provides the `aceax_*` addons, so the original must be unloaded.
If both are loaded the mod writes `[AXR] ERROR` lines to the RPT, shows a message at mission
start and registers no Arsenal handlers.

## CfgPatches and PBO prefixes

| name | prefix | status |
|---|---|---|
| `aceax_main` | `z\aceax\addons\main` | kept (`requiredAddons` of other mods resolve) |
| `aceax_gearinfo` | `z\aceax\addons\gearinfo` | kept; the only one third-party data requires (RHS, USP, vanilla compat, checked in their PBOs) |
| `aceax_arsenal` | `z\aceax\addons\arsenal` | kept |
| `aceax_ingame` | `z\aceax\addons\ingame` | kept |
| `CfgSettings >> CBA >> Versioning >> aceax` | | dropped: CBA version check of ACEX itself. Its presence is one of the markers for "original ACEX loaded" |
| `Extended_Pre/PostInit/PreStart_EventHandlers >> aceax_*` | | dropped: the code runs from `axr_core`. Also a marker |

## Files at ACEX paths

| path | status |
|---|---|
| `\z\aceax\addons\gearinfo\data\camo\*.paa` (50), `data\faction\*.paa` (7), `data\ui\sleeves*.paa` (3) | kept (copied, MIT, Julien Etelain). Third-party value classes name these paths |
| `\z\aceax\addons\gearinfo\data\ui\camo.paa` | named by `CamoBase >> icon`, missing in ACEX itself; still missing |
| `\z\aceax\addons\arsenal\data\ui\checked.paa`, `unchecked.paa`, `disabled.paa` | kept (GPLv2) |
| `\z\aceax\addons\ingame\data\gear.paa` | kept (MIT) |
| `\z\aceax\addons\main\script_mod.hpp`, `script_macros.hpp`, `script_version.hpp` | kept: the USP compat's sources include them |
| ACEX `.sqf` files (`XEH_*.sqf`, `functions\fnc_*.sqf`) | dropped: nobody may load another mod's script files by path; functions exist by name (below) |

## Config format

### `XtdGearModels`

| key | where | status |
|---|---|---|
| `CamoBase`, `SleevesBase`, `Faction`, `Conventional >> camo / pantscamo / sleeves / Faction` | root | kept, same values and labels (plus German) |
| `<root> >> <model>` with `<root>` = `CfgWeapons`, `CfgVehicles`, `CfgGlasses` | | kept |
| `label`, `author` | model | kept |
| `options[]` | model | kept |
| `textureoptions[]` | model | kept |
| `label`, `icon`, `values[]`, `changeingame`, `changedelay`, `alwaysSelectable` | option, fallback `Conventional >> <option>` | kept |
| `centerImage`, `requires[]` | option (model only, no fallback) | kept |
| `hiddenselection` (number or name), `hiddenselections[]`, `texttexture`, `textmaterial` | texture option | kept |
| `label`, `image`, `icon`, `description`, `faction[]`, `actionLabel`, `changeingame`, `changedelay`, `itemingame` | value, fallback `Conventional >> <option> >> <value>` | kept |
| `texture`, `material`, `textures[]`, `materials[]`, `"!DEFAULT!"` | texture option value | kept |
| `U_C_CBRN_Suit_01` sample model | `CfgWeapons` | kept |
| `axr_uiOrder[]`, `bwsk_uiOrder[]` | model | new / read: order of option blocks |
| `axr_autoDetect` | class or its `CfgPatches` entry | new: 0 keeps the class out of auto-detection (the player's whitelist can still group it) |
| `axr_noGroup` | class | new: 1 keeps the class out of any grouping, also the whitelist "always group" |

### `XtdGearInfos` / `XtdGearInfo`

| key | status |
|---|---|
| root `XtdGearInfos >> <root> >> <class> { model; <option> = <value>; }` | kept, still wins over the per-class entry |
| `<root> >> <class> >> XtdGearInfo { model; <option> = <value>; }`, inherited | kept |
| `scopeHiddenArsenal >= 1` on a class with `XtdGearInfo` ("hidden option": reachable by button, not listed) | kept |
| `scope`, `scopeArsenal`, `baseWeapon`, `LinkedItems`, `WeaponSlotsInfo` (ACEX visibility rule) | kept |

### Other config

| item | status |
|---|---|
| `Cfg3DEN >> Object >> AttributeCategories >> Identity >> Attributes >> aceax_textureOptions` (property `aceax_textureOptions`) | kept |
| `CfgVehicles >> CAManBase >> ACE_SelfActions >> aceax_ingame_gear` | kept |
| control classes `aceax_arsenal_configTitle`, `valueImage`, `valueImageCenterSquare`, `textBox`, `valueCheckbox`, `valueButton` | kept as classes; the mod itself uses its own `axr_*` copies |
| `ace_arsenal_display` patch: `leftTabContent.onLBSelChanged`, `sortLeftTab.onLBSelChanged`, `onUnload`, group `leftTabCustom` | dropped as config. Same controls are created at run time; ACE's display config is not touched, so ACE updates cannot be overwritten by a stale copy |

## Control IDCs in the ACE Arsenal display

| IDC | status |
|---|---|
| 9990000 group, 9990001 model label, 9990002 author | kept |
| 9980000 + k * 40000 + i option title (k: 0 options, 1 textureoptions; i: index in that array) | kept |
| 9900000 + k * 40000 + i * 1000 + v * 4 picture, +1 checkbox, +2 button; text option box at 9900000 + k * 40000 + i * 1000 | kept; v counts the values listed, as in ACEX |
| 9600000 - 9699999 | new: right panel |

## Functions

`aceax_gearinfo_fnc_*`

| function | status |
|---|---|
| `getConfigModel [root, class]` -> model name | shim (config models only; auto-detected families and groups of the whitelist are not reported here) |
| `getConfigOptions [root, class, model, optionNames]` -> values | kept |
| `getModelOptions [root, model, modelCfg, kind, allowedItems]` | kept, cached per model; the `allowedItems` restriction is computed as in ACEX |
| `findConfig [root, model, values]` -> config | shim over the index |
| `findConfigName [root, model, values]` -> class name | shim |
| `findConfigByValue [root, model, optionIndex, value]` -> config | shim, deterministic (first class in index order) |
| `getVariations [root, model]` -> hashmap values -> config | shim, built on demand from the index (costs time and memory per model; the mod does not use it) |
| `getModelConfigs [root, model]` -> [[config, values], ...] | shim, on demand |
| `isValidCfgWeapon [config]`, `filterConfigEntries [root, entries]` | kept |
| `getTextureOption`, `setTextureOption`, `getTextureOptions`, `setTextureOptions`, `applyTextureOption`, `applyTextureOptions`, `applyTextureOptionOnItem`, `applyTextureOptionOnItemArray` | kept; `...OnItemArray` fixed (ACEX tests an undefined variable and never applies) |
| `getUnitLoadout`, `setUnitLoadout` (11th element = texture options) | kept |
| `diag_detectErrors [root]` -> error count | shim -> `axr_fnc_validate` |
| `diag_fullReportExport [pattern]` | kept |

`aceax_arsenal_fnc_*` (ACEX's UI handlers; no third-party caller found, kept for scripts that poke them)

| function | status |
|---|---|
| `refreshCheckboxes [display]`, `generateOptionsUI [display, root, model]`, `toggleUI [show]`, `leftPanelConfig` | shim |
| `changeCurrentConfig [display, [optionIndex, optionName, valueIndex, valueName, kind]]`, `onValueButton [display, control]`, `onTextChange [control]` | shim |
| `onSelChangedLeft [control, index]` | shim: calls ACE's handler, then this mod's |
| `sortPanel [control]` | shim: calls ACE's, then the grey model label is written to the right of every row with options, as ACEX does after every fill and sort (per-row colours instead of ACEX's patch of the list class; setting `axr_showLabel`) |
| `onLeftPanelFilled`, `filterVirtualItems`, `onArsenalClose` | shim |

`aceax_ingame_fnc_*`

| function | status |
|---|---|
| `aceSelfActions [target]` -> children actions | kept (called by the config class above) |
| `generateActions`, `changeGear` | kept |

## Global variables

| variable | status |
|---|---|
| `aceax_gearinfo`, `aceax_arsenal`, `aceax_ingame` (CBA "addon loaded" flags, true) | kept |
| `aceax_arsenal_currentModel`, `aceax_arsenal_currentConfig` (root name), `aceax_arsenal_currentModelOptions` | kept, maintained |
| `aceax_arsenal_edenEntity`, `aceax_arsenal_textureOptions` | kept |
| `aceax_arsenal_meta`, `aceax_ingame_layout` | kept (constants) |
| `aceax_arsenal_idcToConfig`, `aceax_arsenal_valuesIdc`, `aceax_arsenal_adjustedHeight` | kept, maintained |
| `aceax_arsenal_initialVirtualItems`, `aceax_arsenal_filteredVirtualItems` | kept |
| `aceax_arsenal_itemsPerModel`, `aceax_arsenal_itemsPerModelHidden`, `aceax_arsenal_hiddenOptions` | dropped: lists of every class per model, the cause of ACEX's per-click cost. |
| `aceax_arsenal_unsupported`, `aceax_arsenal_valuesIdx` | dropped (internal, and wrong against ACE 3.21) |
| `aceax_gearinfo_variationCache`, `aceax_gearinfo_weakMatchesCache` | kept as empty hashmaps (internal caches) |
| unit variable `<model>_<textureoption>` (public) | kept |

## Events, loadouts, profile

| item | status |
|---|---|
| CBA event `aceax_ingame_optionChanged` `[unit, [model, option, value]]` | kept |
| CBA extended loadout key `aceax_textureOptions` (`CBA_loadoutGet` / `CBA_loadoutSet`) | kept |
| 3DEN attribute value (string of `[[<model>_<option>, value], ...]`) | kept |
| CBA settings | ACEX has none |
| profile variables | ACEX has none |
| stringtable keys `STR_aceax_gearinfo_*` (34), `STR_aceax_ingame_Gear` | kept, German added |
| new CBA events | `axr_variantChanged [unit, root, model, class, side]`, `axr_textureOptionChanged [unit, model, option, value]` |

## Intentional differences in behaviour

| name | ACEX | this mod |
|---|---|---|
| `root-wins` | a class with a root info and a per-class info is listed under both models | the root info decides |
| `missing-class` | a root info for a class that does not exist is stored as a null config and can shadow a real class with the same values | skipped and reported |
| `weak-deterministic` | weak match = first hit of a hashmap iteration | closest variant, else first in index order |
| `whitelist` | in a restricted Arsenal a click can equip a class the Arsenal does not contain | the value is grey and a click does nothing |
| `blocked-hint` | the button of a greyed value is disabled, no tooltip | the button stays enabled but does nothing, its tooltip names the blocker |
| `hidden-per-root` | hidden options are keyed by model name across the three roots | per root and model |
| `model-case` | models spelled with different case are one model for matching but separate for the list of allowed items | one model |
| `representative` | row shown for a model = hashmap order | worn, else last picked, else first in index order |
| `unused-values` | when the Arsenal holds no class of a model (attachments, items outside the ten tabs), the panel lists all of `values[]`, also values no class has | a value without a class is never listed |
| `picture-only-action` (in-game menu) | a value with `label = ""` and no `actionLabel` gives an action named after the option alone ("Hood "), the same for every value | the `description` of the value is added, else its class name ("Hood Up") |
| `checked-never-grey` | the value of the item itself is greyed when the item cannot find itself (a later class has the same values, or a restricted Arsenal does not hold the item) | the item's own value is always shown as available |
| `layout` | fixed sizes, nothing can be folded | option blocks and panels can be folded until the Arsenal closes. Default = nothing folded. Title controls and their IDCs are unchanged, folding only hides values |

`whitelist` also covers the list row: ACEX shows the worn class as the row of its model even when a restricted
Arsenal does not hold it; this mod keeps the row of a class the Arsenal holds (ACE itself does not list the worn
class either). The option panel still appears for the worn item.
