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
| Vehicle Arsenal | vehicles in a window like the ACE Arsenal: search, sorting, stats, paint, parts, pylons, crew, inventory |
| ACE Arsenal mission | switch to the Vehicle Arsenal, "Try" for vehicles and drones, Zeus |

Public names, dropped internals and intended differences in behaviour: [docs/compat.md](docs/compat.md).

## Settings (CBA, "Arsenal Extended Rework")

Also behind the gear button at the end of the left search bar. Every feature has a switch. A whitelist and two blacklists
take parts of class names, comma separated: `pilot` matches every class name that contains it. Wildcards are `*`
(any text) and `?` (one character): `AK12*545` matches every class name with `AK12` and later `545`. A `*` only at the end
means "starts with" (`H_*`), only at the start "ends with" (`*_tna_F`).

- **always group** (whitelist): `pilot, H_*`. Every entry makes one row out of all items it matches, separately for each
  list of the Arsenal (not map, GPS, radio, compass and watch). An entry that matches more than 500 items of a list is
  not applied to that list.
- **exclude from auto-detection**: `ACE_Flag, *_tna_F`
- **never group**: matching classes always keep their own row, also with XtdGear data. A pattern that matches a very
  large mod lists every class singly and can block the game for a long time.

"Remember the last sorting" (on) keeps the sorting until the game is closed. Two settings belong to it, both off: after a
restart as well, and an own sorting per category (weapons, helmets, optics and so on).

An item is in one row only. When several rules want it, the first of these counts:

1. **never group** (and `axr_noGroup`)
2. XtdGear data of a mod
3. **always group**, the first entry that matches; an entry needs two items that are still free in a list
4. auto-detection (**exclude from auto-detection** and `axr_autoDetect = 0` only concern this one)

## Vehicle Arsenal

Looks and works like the ACE Arsenal, with vehicles instead of gear. "Apply" puts the changes onto the vehicle, "Cancel" or Esc leaves it as it was.
Another vehicle takes the place of the old one: name, place, fuel and crew group stay, in the editor also init, attributes and connections.
Crew set in the editor is stored with the mission, which then needs this mod to seat it. The inventory is then what the new vehicle comes with. In a running mission it is a new object: damage, variables, event handlers and attached objects of the old one are gone.

- ACE's Arsenal mission in the main menu: the switch at the top of the Arsenal, there and back. Outside, ACE's self interaction menu sets the time of day.
- Editor: right click on a vehicle > "Virtual Garage" > "Vehicle Arsenal". The change goes to all marked vehicles of the same class.
- Editor: attributes of a vehicle > "Vehicle Arsenal" gives it the entry in ACE's interaction menu, for all or only some vehicles.
- Zeus: modules "Open / Add / Remove Vehicle Arsenal".
- Scripts:

```sqf
[_vehicle] call axr_veh_fnc_open;                              // opens it, for the local player
[_vehicle] call axr_veh_fnc_initBox;                           // entry in the interaction menu, for everybody
[_vehicle, ["B_MRAP_01", "B_LSV"]] call axr_veh_fnc_initBox;   // only these (class names or parts of them)
[_vehicle, [["O_"], true]] call axr_veh_fnc_initBox;           // everything but these
[_vehicle] call axr_veh_fnc_removeBox;
```

On the right three columns of tabs: next to the list paint, parts, pylons, crew and inventory; then the kinds of items from the left side of the ACE Arsenal; at the
edge those from its right side, also the tabs that mods add there with `ace_arsenal_fnc_addRightPanelButton`. - and + at the marked row put items into the vehicle, as in the
ACE Arsenal (with Shift five at once). Items of one group share a row, with the option panel below the list, as in the containers of the Arsenal (same settings).
Pylons: choose one above, or all of them, and its weapon below. Versions of a vehicle share a row on the left, with buttons below the list; classes that differ only in their paint are not among them: the paint is on the right.
Crew: the boxes of the list fill and empty the seats. The panel below has "Edit All" and "Reset All" for everybody and an entry per person, which opens when you click the person: "Edit" (or double-click them, there or in the picture) opens the ACE Arsenal for them, "Apply to unit" leads back. To give somebody else the same equipment, use "Export" and "Import" there. Players keep their seat and their equipment.
Zeus: a double click on a vehicle has a button for the Vehicle Arsenal, with ZEN too.

"Loadouts" keeps paint, parts, pylons, inventory and the crew with its equipment under a name, in a window like ACE's: own ones in the profile, default ones that come with the
mission (saved in the editor or by Zeus), and in multiplayer public ones that every player can load or copy. A loadout of another vehicle swaps it, where that is allowed.
Loading dresses whoever sits there and sends nobody away. Empty seats are manned too, in multiplayer only for Zeus.
ACE's settings for default and public loadouts apply here too.

A vehicle with a player inside can be changed, but not swapped for another one.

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
