# Arsenal Extended Rework

Stand-alone replacement for **ACE3 Arsenal Extended - Core** (ACEX 0.10.0) for Arma 3. Reads the same `XtdGearModels` /
`XtdGearInfos` / `XtdGearInfo` config and keeps every public `aceax_*` name, so ACEX data mods work unchanged.

**Do not load it together with the original ACEX Core.** Both provide the `aceax_*` addons: this mod then writes
`[AXR] ERROR` lines to the RPT, shows a message at mission start and switches itself off.

Steam Workshop: [3864326132](https://steamcommunity.com/sharedfiles/filedetails/?id=3864326132)

## Requirements

- CBA_A3
- ACE3 (without it the mod loads and does nothing)

## Differences from ACEX

| | |
|---|---|
| Index | built once at game start; opening the Arsenal and clicking a value no longer read every class of a model |
| Attachments | optics, rail, muzzle and bipod variants are one row with buttons |
| Containers | variants in uniform, vest and backpack are grouped, free space in numbers |
| Auto-detection | classes without XtdGear data that differ only in a colour or camouflage word become one row |
| Catalog | a category as large tiles, with a tab per mod, search, sorting and stats |
| Mod checklist | tick mods on or off, sort by mod |
| Greyed values | striped, the tooltip names what to change first |
| Restricted Arsenal | a click never equips a class the Arsenal does not hold |
| Broken data | skipped and listed: `[] call axr_fnc_validate` |
| ACE Arsenal mission | switch to the Virtual Garage, "Try" for vehicles and drones, Zeus |

Public names, dropped internals and intended differences in behaviour: [docs/compat.md](docs/compat.md).

## Settings (CBA, "Arsenal Extended Rework")

Also behind the gear button at the end of the left search bar. Every feature has a switch. A whitelist and two blacklists
take class names, comma separated, with wildcards (`*` any text, `?` one character):

- **always group** (whitelist): `H_HelmetB, V_PlateCarrier*_rgr`. Every entry makes one row out of all items it matches,
  separately for each list of the Arsenal (not map, GPS, radio, compass and watch). An entry without a wildcard is a part of the class name (`V_` also matches
  `ACE_bloodIV_250`, `V_*` does not); with one it has to match the whole name. An entry that matches more than 200
  items of a list is not applied to that list.
- **exclude from auto-detection**: `ACE_Flag_*, *_tna_F`
- **never group**: matching classes always keep their own row, also with XtdGear data. A pattern that matches a very
  large mod lists every class singly and can block the game for a long time.

An item is in one row only. When several rules want it, the first of these counts:

1. **never group** (and `axr_noGroup`)
2. XtdGear data of a mod
3. **always group**, the first entry that matches; an entry needs two items that are still free in a list
4. auto-detection (**exclude from auto-detection** and `axr_autoDetect = 0` only concern this one)

## For mod authors

Existing ACEX data needs no change. Optional additions:

| where | key | effect |
|---|---|---|
| item class | `axr_noGroup = 1;` | never grouped, by nothing |
| item class, or the mod's `CfgPatches` class | `axr_autoDetect = 0;` | not touched by auto-detection (one class / every class of that addon) |
| `XtdGearModels >> root >> model` | `axr_uiOrder[] = {"optionB", "optionA"};` | order of the option blocks |
| `CfgAxrTokens` | `class mycamo { label = "My Camo"; };` | another word auto-detection accepts as a variant |

Explicit XtdGear data always wins over the whitelist and auto-detection.

Debug console (local exec):

```sqf
[] call axr_fnc_validate;        // data defects of all loaded XtdGear data -> RPT, returns the list
["mymod"] call axr_fnc_validate; // only models / classes containing "mymod"
[] call axr_fnc_dumpAuto;        // every whitelist group and auto-detected family -> RPT and clipboard
[] call axr_fnc_selfTest;        // PASS / FAIL lines -> RPT (run again with the Arsenal open)
```

## Build

[HEMTT](https://hemtt.dev): `hemtt check`, `hemtt release`. `hemtt launch` starts Arma 3 with CBA and ACE,
`hemtt launch compat` adds the ACEX data mod for vanilla and ACE gear.

## Licence

GPL-2.0 ([LICENSE](LICENSE)). Based on ACE3 Arsenal Extended by GrueArbre (Julien Etelain): `aceax_arsenal` is
GPL-2.0, `aceax_gearinfo` and `aceax_ingame` are MIT ([docs/LICENSE-MIT-ACEX.txt](docs/LICENSE-MIT-ACEX.txt)).
The pictures under `addons/aceax_*/data` are copied unchanged from ACEX so that existing data keeps its paths.
