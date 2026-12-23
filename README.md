# Arsenal Extended Rework

Stand-alone replacement for **ACE3 Arsenal Extended - Core** (ACEX 0.10.0). It reads the same
`XtdGearModels` / `XtdGearInfos` / `XtdGearInfo` config, keeps every public `aceax_*` name, and adds a right
panel for weapon attachments, automatic grouping of colour variants, a mod checklist and settings for all of it.

**Do not load it together with the original ACEX Core.** Both provide the `aceax_*` addons. If both are
loaded this mod writes three `[AXR] ERROR` lines to the RPT, shows a message at mission start and switches
itself off. ACEX *data* mods (compat mods, BWSK, anything with `requiredAddons[] = {"aceax_gearinfo"}`) work
unchanged.

Needs CBA_A3. Without ACE3 it loads and does nothing.

Status: tested in the game on 2026-12-19 with a scripted test (`tools/ingame_test`, pictures; real mouse input
until the evening, since then clicks and drags only through their handlers): CBA + ACE + ACEX Vanilla data, two screen shapes, together with the original ACEX Core (conflict
message), and BWSK Weapons 1.5.7 + Vehicles + BWMod (all 419 attachment entries grouped, 79 attachment models
clicked). Not tested in the game: the BWSK gear mod (its release did not finish loading, also without this
mod), multiplayer, other ACEX data mods. See the test list below.

## What is different from ACEX

- One index built at game start (`uiNamespace`), so opening the Arsenal, selecting an item and clicking a value
  cost a few hash lookups, whatever the size of a model. ACEX re-reads every class of a model on each of these.
- Broken data (undefined model, missing class, duplicate values, value without class) is tolerated and listed
  once: `[] call axr_fnc_validate`.
- Right panel: optics, rail, muzzle and bipod variants are one row with buttons.
- Variants in uniform / vest / backpack lists are grouped.
- Auto-detection: classes without XtdGear data that differ only in a colour / camouflage word
  (`ACE_Flag_Green` / `ACE_Flag_Red`) become one row. The differing word must be in the dictionary
  `CfgAxrTokens`, and item type, armour, capacity, magazines and muzzles must be equal (model file and mass may
  differ: most mods ship one p3d per colour).
- Mod checklist and "sort by mod" (moved here from BWSK Gear).
- Resize and fold (setting "Resize and fold", on by default, nothing visible until the mouse is over it): drag the
  inner edge of the left or right list to widen it (ACE's width is the narrowest), click a block title to fold that option away (remembered by option name, for every
  model), click the panel header to fold the whole panel. Stored in the profile, double-click a grip for its default
  width, "Reset layout" in the gear window puts everything back. Over the edge and while dragging, the mouse
  pointer is a double arrow.
- A symbol (three sliders) beside the mod icon marks items with options, also in uniforms, vests and backpacks; its
  tooltip names them (setting "Symbol in rows with options"); Arsenal Extended's grey model label is a setting, off by default. The search finds grouped variants.
- Font size and picture size of lists and panels (settings).
- The option panel behaves like Arsenal Extended's. Under the hood: last variant remembered
  per family, deterministic weak match (closest variant).
- Intended differences in behaviour, with names: [docs/compat.md](docs/compat.md). Design: [docs/design.md](docs/design.md).

## Settings (CBA, "Arsenal Extended Rework")

The same settings are behind the gear button at the end of the left search bar. A change there acts in the open Arsenal
at once and is handed to CBA (and stored in the profile) when the window or the Arsenal closes; what the server, the
mission or `userconfig` dictates is shown locked with the reason.

Every feature has a switch: option panel, right panel, container groups, mod checklist, remember variant,
resize and fold, auto-detection, in-game menu, debug timings. Two blacklists take class names with wildcards
(`*` any text, `?` one character, comma separated):

- **exclude from auto-detection**: `ACE_Flag_*, *_tna_F`
- **never group**: matching classes always keep their own row, also when a mod ships XtdGear data for them.
  A lone `*` or a whole mod's prefix here lists every class singly, which can block the game for a long time with a
  very large mod: the window asks for a second Enter when a tab of everything ACE can list would get more than
  10,000 such rows (the same for "exclude from auto-detection", and a second click for switching the left grouping or
  auto-grouping off). The CBA menu does not ask.

## For mod authors

Existing ACEX data needs no change. Optional additions:

| where | key | effect |
|---|---|---|
| item class | `axr_noGroup = 1;` | never grouped, by nothing |
| item class, or the mod's `CfgPatches` class | `axr_autoDetect = 0;` | not touched by auto-detection (one class / every class of that addon) |
| `XtdGearModels >> root >> model` | `axr_uiOrder[] = {"optionB", "optionA"};` | order of the option blocks (`bwsk_uiOrder[]` is read as well) |
| `CfgAxrTokens` | `class mycamo { label = "My Camo"; };` | another word auto-detection accepts as a variant |

Explicit XtdGear data always wins over auto-detection.

Debug console (local exec):

```sqf
[] call axr_fnc_validate;        // data defects of all loaded XtdGear data -> RPT, returns the list
["bwsk"] call axr_fnc_validate;  // only models / classes containing "bwsk"
[] call axr_fnc_dumpAuto;        // every auto-detected family -> RPT and clipboard
[] call axr_fnc_selfTest;        // PASS / FAIL lines -> RPT (run again with the Arsenal open)
```

## Build and launch

Only while Arma is closed:

```powershell
hemtt check
```

```powershell
hemtt launch
```

```powershell
hemtt launch compat
```

```powershell
hemtt launch bwsk
```

```powershell
hemtt launch bwsklight
```

`hemtt launch` starts Arma with CBA and ACE and this mod; `compat` adds the ACEX data mod for vanilla / ACE gear;
`bwsk` adds BWMod and the BWSK weapons, gear and vehicles mods from their local release builds (paths in
`.hemtt/launch.toml`), so it shows BWSK as of its last `hemtt release`, not its current source; `bwsklight` leaves
the gear mod out (with it the game did not reach the main menu within an hour on 2026-12-19, with or without this mod). Arsenal Extended
Core is never loaded: this mod stands in for it.

## Test list (in this order)

1. **Starts clean.** `hemtt launch`, open the editor, play. RPT has `[AXR] index built: ...` and no script
   error. `[] call axr_fnc_selfTest` in the debug console: all lines PASS.
2. **Left panel.** ACE Arsenal, select a uniform / helmet / vest with variants (BWSK or `hemtt launch compat`):
   one row per family, panel with buttons under the list, a click swaps the item, the row and the check marks.
3. **Whitelisted Arsenal.** A box with a few variants only: values that are not in the box are not offered,
   weak matches stay inside the box.
4. **Right panel.** Select a weapon, open optics / rail / muzzle / bipod: variants grouped, the mounted one
   keeps its row, clicking a value mounts it. Then open loadouts, close them, hide the UI (backspace), switch
   to a container tab and to magazines: the panel disappears and comes back correctly.
5. **Containers.** Uniform / vest / backpack tab: grouped rows, amounts and + / - still work.
6. **Loadouts.** Save and load a loadout with texture options (name tape etc.); 3DEN: edit a unit's loadout,
   leave, re-open, texture options still there.
7. **In-game menu.** ACE self interaction > Gear: roll sleeves / visor on an item that allows it.
8. **Auto-detection.** `[] call axr_fnc_dumpAuto`, check the families make sense; blacklist one with a wildcard
   in the settings, re-open the Arsenal.
9. **Mod checklist.** Sort "by mod (checklist)": tick mods off, both sides, sync.
10. **Conflict.** Load the original ACEX Core as well: RPT errors, message, vanilla ACE Arsenal behaviour.
11. **BWSK scale.** With the call sign helmets loaded: time to open the Arsenal and to click a value; the
    self-test prints the time per lookup in the largest model.

12. **Gear button.** At the end of the left search bar: the window opens in the middle (the game does not draw the Arsenal
    behind a window of its own; the lists show each change when the window closes); after
    closing the window the same value stands in CBA's settings and survives a restart. Esc closes only the window.
13. **Greyed values.** Mouse over a grey value: the tooltip names the option that blocks it and what to press.
    Pressing exactly that makes the value available.
14. **Broad pattern.** With BWSK Gear, type `*` into "never group" and press Enter: an orange note, nothing changes;
    Enter again applies it (and lists every class singly). The same for `*` in "exclude from auto-detection" and for
    switching "group variants" or auto-grouping off (second click). With the grouping off no note appears.
15. **Stored changes.** Change two switches, then confirm a broad pattern and end Arma in the Task Manager while it
    freezes: after a restart the two switches are stored, the broad pattern is not.

16. **Fold.** Click an option title: its values go, the title stays, its arrow turns; click again. Click the model
    label at the top of the panel: only the header stays. Pick another item with the same option: still folded.
17. **Resize.** Mouse over the right edge of the left list: a light strip and the pointer becomes a double arrow
    (<->); drag it right, then the left edge of the
    right list to the left. Lists, sort / search bars move along (weight and info box in the bottom row stay
    where ACE put them, beside its button bar), the stats box stays beside the left list (also after selecting other items). Double-click
    each grip: default width. Container tab with the checklist sort ("by mod") chosen: the "Mods" field moves along.
18. **Stored.** Close the Arsenal, open it again (also after a game restart): widths and folds are back.
    Gear button > "Reset layout": everything back to ACE's / Arsenal Extended's look. Switch "Resize and fold" off:
    default look at once, grips gone; on again: the stored layout returns. Change the interface size in the game
    options: the lists fit the screen.

### Only by hand (the test rig sends no real mouse input)

The scripted test drives clicks and drags through the same handlers the mouse runs (`axr_fnc_uiFold`,
`axr_fnc_layoutGrip`, `axr_fnc_layoutDragTo`, `axr_fnc_setOpen`), so these need a real pointer once:

- the pointer as a double arrow while it rests on a list edge and during a drag (the test only sees that the control
  is set, not the pointer);
- a real drag: the grip follows the mouse, the drag ends when the button is let go, ACE's camera does not turn;
- a real double click on a grip (the game reports the second press of a fast double click only as a double click);
- clicks on a block title, the panel header, the gear button and "Reset layout" landing on the right control;
- the tooltip of the symbols in the rows and a click on one;
- the arrow keys up and down in every list, held down as well (the tests call the function behind them).

## Offline verification

[tools/verify/README.md](tools/verify/README.md). It compares a Python port of ACEX with a Python mirror of this
mod's lookup logic over every reachable XtdGear config. It checks the algorithm, not the shipped SQF.

## Renaming

`python tools/rename.py <newprefix> "<New Name>"` (dry run; add `--apply`). The `aceax_*` names never change.

## Licence

GPL-2.0 ([LICENSE](LICENSE)). Based on ACE3 Arsenal Extended by GrueArbre (Julien Etelain): `aceax_arsenal` is
GPL-2.0, `aceax_gearinfo` and `aceax_ingame` are MIT ([docs/LICENSE-MIT-ACEX.txt](docs/LICENSE-MIT-ACEX.txt)).
The pictures under `addons/aceax_*/data` are copied unchanged from ACEX so that existing data keeps its paths.
