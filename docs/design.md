# Arsenal Extended Rework (AXR) - design

Working name "Arsenal Extended Rework", prefix `axr`. Standalone replacement for
ACE3 Arsenal Extended (ACEX 0.10.0, "ACE3 Arsenal Extended - Core").
Status of every statement below: derived from source reading and offline checks.
Written before the mod first ran in Arma; see "Verification" for what that means.

## 1. Goals (in order)

1. Drop-in for ACEX: same config format, same public names (docs/compat.md).
2. No cost per click and none per Arsenal opening that grows with the class count of a model.
3. Option selector for weapon attachments in the right panel.
4. Auto-detected families for classes without XtdGear data.
5. Mod checklist, option order and friends moved here from BWSK.
6. Things ACEX does badly, done properly.

## 2. Out of scope (this round)

- BIS Virtual Arsenal (only the ACE Arsenal is hooked, like ACEX).
- Option buttons for the magazine tabs of a weapon (3002 / 3004).
- Editing other mods' data. BWSK worktrees are read-only for this project.
- Generating value pictures. Missing pictures fall back to the item picture or a text button.
- MRT mode states (magnifier up / down, laser modes) as buttons: ACE resets them to the
  base class on every refill (reference/groundwork/understand_2.md), so only base classes are offered.

## 3. Layout of the project

HEMTT project, plain configs, CfgFunctions + `fn_*.sqf`, CBA XEH. One code addon, four thin
addons that carry the ACEX names.

| folder | PBO prefix | CfgPatches | content |
|---|---|---|---|
| `addons/core` | `axr_core` | `axr_core` | all code (`axr_fnc_*`), settings, UI classes, stringtable |
| `addons/checklist` | `axr_checklist` | `axr_checklist` | `ace_arsenal_sorts` entry of the mod checklist (needs `ace_arsenal`, skips without) |
| `addons/aceax_main` | `z\aceax\addons\main` | `aceax_main` | name only, `script_mod.hpp` / `script_macros.hpp` for mods that include them |
| `addons/aceax_gearinfo` | `z\aceax\addons\gearinfo` | `aceax_gearinfo` | `XtdGearModels` base classes, camo / faction pictures at their old paths, `STR_aceax_gearinfo_*`, 3DEN attribute |
| `addons/aceax_arsenal` | `z\aceax\addons\arsenal` | `aceax_arsenal` | checkbox pictures at their old paths, ACEX control classes |
| `addons/aceax_ingame` | `z\aceax\addons\ingame` | `aceax_ingame` | `ACE_SelfActions >> aceax_ingame_gear`, `STR_aceax_ingame_Gear` |

Load order: `axr_core` <- `aceax_main` <- `aceax_gearinfo` <- `aceax_arsenal`, `aceax_ingame`.
Anything that requires an `aceax_*` addon therefore loads after the code, and the code's XEH runs first.
`axr_core` requires only CBA. ACE is detected at run time; without ACE the mod loads and does nothing.

Rename: `python tools/rename.py <newprefix> "<New Name>"` rewrites the prefix `axr` in file
names and contents and the display name. The `aceax_*` names never change.

## 4. Data model

### 4.1 Sources of a class's model and option values, highest priority first

1. Root `XtdGearInfos >> <root> >> <class>` (not filtered by scope, like ACEX).
2. Per-class `<root> >> <class> >> XtdGearInfo` (inherited by subclasses, like ACEX).
3. Auto-detection (section 8), only for classes with neither 1 nor 2.

`<root>` is `CfgWeapons`, `CfgVehicles` or `CfgGlasses`. A class belongs to exactly one model.
Different from ACEX: when a class has both 1 and 2, ACEX lists it under both models
(`getModelConfigs`) although the class itself reports the root one (`getConfigModel`). Here the
root entry wins everywhere.

### 4.2 The index (`uiNamespace`, variable `axr_index`)

(Without interface - dedicated server, headless client - nothing is built until the first lookup, `fn_indexNeed`.)
Built once per game start in XEH preStart (config cannot change afterwards), rebuilt at preInit only
if it is missing. One pass over the root `XtdGearInfos` and one over the three class roots; every
class is read exactly once. No string-condition `configClasses`.

Per model (key `<root>/<lower-case model>`):

- `options[]` as in config.
- per option an interner: value string -> id. Ids 0..n-1 are `values[]` in order, further ids
  are strings that classes carry but `values[]` does not list. Case-sensitive, like ACEX's hashmap keys.
- `byTuple`: key = the ids of all options joined with `,` -> class name. Last one wins
  (ACEX: `getVariations` uses `set`), order: per-class infos in config order, then root infos.
- `hidden`: same shape, for classes with `scopeHiddenArsenal >= 1` (ACEX `hiddenOptions`; they win
  over `byTuple`). Different from ACEX: keyed per root + model, not per model name alone.
- `firstByValue`: `<option index>:<id>` -> first class in index order with that value (weak match).
- `count`: `<option index>:<id>` -> number of visible classes.
- `classes`: number of classes, `defects`: list for the validator.

Per root: `classModel`: class name (config case) -> model key. This is the only per-class map;
string buffers are shared with `byTuple`.

Visible class = ACEX's rule: `scope == 2`, `scopeArsenal` missing or 2, and for CfgWeapons
`isValidCfgWeapon` (no preset weapon with attachments). Root infos are not filtered. A root info whose
class does not exist is skipped and reported (ACEX stores a null config for it, which can shadow a
valid class with the same tuple).

Budget, from the BWSK measurement (47,231 classes x 12 options read in about 845 ms = 18 us per
class by ACEX's code): one read of 460,000 classes is about 6 to 9 s, once per game start, inside the
loading screen, instead of on every click. Memory about 250 bytes per class (two hashmap entries, class
name and key string), about 115 MB at 460,000 classes. The build logs its time and counts in the RPT.
Measured on 2026-12-16 (RPT, BWSK release builds of 2026-12-13): 104,567 classes in 5,225 ms = 50 us per class,
almost three times the estimate; auto-detection 152 ms. At that rate the BWSK Gear source of 2026-12-17 (708,326
classes with the AMP call sign helmets) would add about 35 s to every game start. Extrapolated, not measured.

Measured against the original on 2026-12-27 (test phase `bench`, same actions, same mods, 70,165 classes with BWSK Gear):

| action | ACEX 0.10.0 | this mod |
|---|---|---|
| open the Arsenal, longest frame | 1,890 to 2,036 ms | 234 to 258 ms |
| click a value, uniform with 18,360 classes | 365 to 511 ms | 10 to 13 ms |
| click a value, helmet with 4,608 classes | 136 to 323 ms | 2 to 5 ms |
| once at game start | - | 3,862 ms |

Without the clicks that load a model the game has not shown yet (up to 2.2 s here, up to 0.85 s in the original's run: the disk, in both).
One run each, other programs beside it. With the data for the base game and ACE only (21 classes in the largest
helmet model) a click costs the original 1 to 15 ms: no difference to feel.

### 4.3 Lookups at run time (all O(options x values) or better)

- Current tuple of a class: read its option strings from config (one `getText` per option), intern.
  A string no indexed class has gets id -1 and can never match, same result as ACEX.
- Exact match for "current tuple with option i set to v": one key, `hidden` then `byTuple`.
- Weak match (only reachable for `alwaysSelectable` options, like ACEX): deterministic.
  First try every tuple that differs from the wanted one in exactly one other option (closest
  variant); if none exists, `firstByValue`. ACEX takes whatever its hashmap iteration returns first.
- A click refreshes all buttons with one lookup per button.

### 4.4 Restricted (whitelisted) Arsenals

"Allowed" classes of a model = the classes of that model in the open Arsenal's virtual items for
the tab, plus hidden classes (ACEX `itemsPerModel`).

- Buttons listed: like ACEX, `values[]` cut down to values some allowed class has, skipped for
  options with `changeingame > 0`. Computed per model on first selection, scanning the allowed classes
  with early exit once every value is seen, cached per Arsenal content. Bounded by the whitelist.
- Different from ACEX: a button is only enabled when its target class is itself allowed. ACEX matches
  against every class of the model and so equips classes the whitelist does not contain.
- A full Arsenal (every tab has as many entries as ACE's own config scan) skips all of this.

## 5. Left panel

No patch of `ace_arsenal_display`. Hooks: CBA events `ace_arsenal_displayOpened`, `leftPanelFilled`,
`rightPanelFilled`, `rightPanelWeapon` / `Container` / `Hide`, `showToggle`, `loadoutsDisplayOpened` /
`Closed`, `displayClosed`, `weaponItemChanged`, plus scripted `LBSelChanged` handlers on the lists and
sort combos, and one `Draw3D` handler while the Arsenal is open (CBA frame functions do not run in 3DEN).

- One list row per model: `ace_arsenal_virtualItems` is replaced by a filtered map (ACEX's method,
  because ACE creates one row per virtual item and the list would not open otherwise).
  - Full Arsenal: the filtered maps are computed once per game session (first preInit after ACE's
    config scan) and copied per opening; cost per opening is the number of rows shown.
  - Restricted Arsenal: one hashmap lookup per whitelisted class, worked out again at every opening (not cached).
  - Every key of ACE's map that is not one of the ten handled tabs is passed through by
    reference, so new ACE categories cannot be dropped (ACEX copies a fixed index list that is one off
    against ACE 3.21 and loses a category).
  - `fnc_refresh` with new virtual items (box content changed while open) replaces ACE's map; this is
    detected in `leftPanelFilled` and filtered again. ACEX shows every class from then on.
- Representative row of a model: the worn class, else the last variant picked for that model
  (profile, setting), else the first class in index order. ACEX: hashmap order.
- Option panel: controls group under the list, created at run time. IDCs follow ACEX's scheme
  (group 9990000, titles 9980000 + k * 40000 + i, values 9900000 + k * 40000 + i * 1000 + v * 4, +1, +2),
  because BWSK's self-test and other tweaks address them.
- Order of blocks: model key `axr_uiOrder[]`, else `bwsk_uiOrder[]`, else options then textureoptions.
- Layout: four values per row; long option lists scroll inside the group.
- Look and behaviour of the panel are ACEX's: title, author line, option titles, 19.5 x 10 grid buttons, the
  tooltip of a button is the name of the value (since 2026-12-25, before: `description`). A value that is not available is grey, its check box is
  disabled and a click does nothing; the button itself stays enabled, because a disabled one gets no mouse events,
  and its tooltip adds what blocks the value and the shortest way to it (`fn_uiHint`, `fn_blocker`: breadth-first
  search over the buttons shown, on hover only, at most 6000 lookups). One silent addition: a button label that is
  wider than its button is set in a smaller font (down to 55 %) instead of running into the next button.
- A click: exact / weak match, then `lbSetData` / text / picture on the row and ACE's own
  `onSelChangedLeft`, as ACEX does.
- Texture options (`textureoptions[]`, `hiddenselection(s)`, `texttexture`, `requires[]`,
  `!DEFAULT!`): ACEX behaviour kept, including the 11-element loadout, the CBA extended loadout key
  `aceax_textureOptions`, the unit variables `<model>_<option>` and the 3DEN attribute.
  Fixed: `applyTextureOptionOnItemArray` tested the undefined `_material` and so never applied arrays.

## 6. Right panel (weapon attachments)

As designed in reference/groundwork/understand_2.md, option C.

- `rightPanelFilled` for tabs 22 / 24 / 26 / 28 with a weapon or binoculars on the left: rows of list
  14 are grouped by model (same index, root `CfgWeapons`). Per model one row stays: the mounted
  variant, else the last picked, else the first row. The mounted class's row is never removed or
  rewritten (ACE would select "Empty" and take the attachment off). "Mounted" is ACE's own
  `ace_arsenal_fnc_baseWeapon` of it, the row ACE selects at the end of the fill. Switchable pairs whose
  baseWeapon names the twin (BWSK ZO4x30I with / without its night sight) are swapped by ACE itself on each
  fill, with or without this mod (in-game test 2026-12-19); that is a data fix (`baseWeapon` = own class).
- After a tab switch the engine keeps the previous tab's row index across ACE's `lbClear`; after the deletes
  it points at another row and ACE's sorting would select that (measured: attachment off and on, or a stray item
  on and off, per fill). Only then (`lbCurSel` >= 0 before the deletes) the selection is put on the mounted
  class's own row (no change), else on its baseWeapon's row (where ACE ends anyway), else "Empty". On a fresh
  list (Arsenal opening, nothing selected) the selection is set back to none: the deletes leave a stray index
  (measured 154 on 25 rows) that ACE's sorting would select, and any extra selection there replaced a hidden CBA
  switch state (BWSK 1.5.8 ZO4 NSV, scope 1) at once. Plain ACE keeps that state until the optic tab is filled;
  with this mod the same now (in-game test 2026-12-19).
- The classes ACE listed are the allowed set: compatibility with the weapon, whitelist and the
  favourites filter are already applied by ACE. Buttons offer nothing else.
- Buttons in a group below the list (list 14 is shortened). A click writes the row and calls
  `ace_arsenal_fnc_onSelChangedRight`.
- Hidden and list height restored on: container view, magazine tabs, hidden UI, loadouts screen, close.
- Container lists (uniform / vest / backpack content, list 15) are grouped the same way for
  item families, with every class that has an amount > 0 keeping its own row. Setting, default on.
  This is where `ACE_Flag_*` and similar auto-detected items live.

## 7. In-game menu

ACE self action "Gear" with the same contract as `aceax_ingame`: `changeingame`, `changedelay`,
`itemingame`, `actionLabel`, hidden options, event `aceax_ingame_optionChanged`. Lookups go through
the index. Setting to switch it off.

## 8. Auto-detection

Runs in preStart after the explicit data, cached with the index. Only scope-2, Arsenal-visible
classes without explicit data.

1. Class names are split at `_`. Classes whose token lists are equal except for one position (or where one
   class lacks that token) form a candidate group when every differing token is in the token dictionary
   (colours, camouflage patterns; `CfgAxrTokens` in config, extendable by mods). A dictionary word glued to
   the end of a token counts when it starts with a capital after a small letter or digit and at least two
   characters stay in front (`ACE_ChalkRed` -> chalk + red; `Titan` is not ti + tan). The variant without the token
   is looked up by the same parts, so `x_HelmetBlack` is found as the base of `x_HelmetBlack_snow` (fixed 2026-12-17).
2. Inside such a group the classes must be the same item otherwise: item kind (`type`, `ItemInfo >> type`),
   `ItemInfo >> armor`, `containerClass`, `magazines[]`, `muzzles[]`, for backpacks `maximumLoad` and
   `vehicleClass`. Model file and mass are not compared: the first version did (2026-12-13) and found not
   one of the 118 colour families of BWSK Weapons, where every colour has its own p3d, and one family lost a
   member to a mass typed differently. Measured with `tools/verify/auto_check.py`: base game + CBA + ACE 115
   -> 133 families, BWSK Weapons 0 -> 119. The 18 new base families were read one by one and are colour or
   camouflage variants; the BWSK list was read through. The price: a variant with other mass joins its family
   (`H_HelmetB_camo`, mass 40, with `H_HelmetB`, mass 30). Not seen in the game yet.
3. A family needs at least 2 members and no two members with the same token. A class belongs to one family;
   larger families and tokens further right win.
4. Display name of the family = the common part of the display names, cut back to whole words and closed
   brackets ("EOTech XPS3 (Schwarz)" / "EOTech XPS3 (Sand)" -> "EOTech XPS3").

Not found on purpose: variants that differ in a word outside the dictionary (a one-letter suffix like `_t`,
mount or laser-mode words). A mod adds its words in `CfgAxrTokens` or ships XtdGear data.
`t` (tan) was measured for `bwsk_ptv_dbalpl` / `bwsk_ptv_dbalpl_t`: in the base game, CBA, ACE and BWSK Weapons it
adds exactly this family and no wrong one. Still left out: one letter means other things elsewhere (X300T = Turbo,
`_T_` = Tanoa), other mods were not measured, and BWSK Weapons has XtdGear data for both DBAL-PL classes since its
commit 179a7d64 (2026-12-15), so the word would only help builds older than that.

Excluded: explicit data (always wins), classes matching the blacklist settings, classes or addons
that opt out in config (`axr_autoDetect = 0` on the class, or in its CfgPatches entry).
Dump: `[] call axr_fnc_dumpAuto` writes every family to the RPT and the clipboard.

## 9. Settings (CBA, category "Arsenal Extended Rework")

`axr_enableArsenal` (left option panel), `axr_enableRightPanel`, `axr_enableContainerGroups`,
`axr_enableAuto`, `axr_enableChecklist`, `axr_enableIngame`, `axr_blacklistAuto` (wildcards, excluded from
detection), `axr_blacklistGroup` (wildcards, never grouped at all), `axr_showIcon` (squares on rows with options, on by default), `axr_showLabel` ("Group name on the right": grey model name, only where the entry comes from an addon other than `aceax_*` / `axr_*`),
`axr_debug`. Wildcards: `*` and `?`, comma or space separated, case-insensitive.

`axr_searchAll` ("Search overrides filter", on by default): with a text in the search bar `axr_cl_fnc_filterPanel` drops nothing and `fn_searchVariants` fills a
thinned list again; catalogue: `fn_catOver`.

Removed 2026-12-27 (Mia): our loadout screen with categories (`fn_lo*`, `axr_enableLoadouts`); ACE's own screen is untouched.

Removed 2026-12-23 (Mia): `axr_rememberVariant`, `axr_textScale`, `axr_pictureScale`, `axr_enableLayout` and the button
"Unfold everything". Folding is always there, pictures are 120 %, text 100 %, nothing is remembered; values CBA still
holds for them, and `profileNamespace "axr_lastVariant"`, are ignored.

ACEX has no CBA settings (checked in its source), so there are none to keep.

Layout (2026-12-18, Mia's wish): per player in `profileNamespace "axr_layout"` =
`[1, folded keys, panel folded [l, r], panel height [l, r], list width [l, r]]`, sizes always -1: they could be dragged until
2026-12-23 (Mia had it removed), the format is kept.
`fn_layoutClean` checks whatever is stored (type, finite, range, size) and falls back per part; the self-test runs
broken values through it. Saved once when the Arsenal closes. `fn_layoutApply` places ACE's controls around the lists:
search 18 / 41 and the gear in one line; both list areas end 14.5 grid above the bottom, because the weight field (8)
gets the 12 grid of the item info (11) opposite, so both sides are alike (Mia 2026-12-23). In the container view ACE's
load bar (7) stands at the very bottom, below the panel, as in ACE (`fn_uiLayout` leaves 6.5 grid; Mia 2026-12-23). `fn_layoutBack` keeps 5, 6 and 7 there every
frame: ACE sets 5 and 6 back whenever the right side changes between attachments and container. `fn_layoutBars` writes the per cent into the load bar
and puts the weight on the left, like the item name opposite. Folding:
an invisible button over each title / the header (`axr_ui_fold`), title controls and IDCs unchanged; a toggle only
hides and lays out, nothing is rebuilt. Folded options are keyed by option name ("o:" / "t:"), for every model.
Panel (rework 2026-12-22, Mia: "schöner und ordentlich"): a header bar, a shade darker than the panel, right
below the list, on the display, so it does not scroll: the model's label on the left (else its author, else
"Options"), the author small and grey on the right when the label is there and room is left, the fold arrow (down /
right); the whole bar folds (no height grip any more, the height follows the content). Below it a darker surface
(`axr_ui_plate`) down to the weight bar. One spacing: margins 2 left / 2.5 right (6.5 when it scrolls, clear of the scroll bar) / 2 top and bottom,
block title 5 (font 4.5, grey, a line below, the header's arrow on the right) + 1.5, values 12 high with 1 between, 3 between blocks; as many columns of at least
19.8 grid as fit. The tick (white on a dark square, for light values) is a small mark in a value's top left corner, above the letters of a centred text. The chosen value has a tick (`axr_showTick`, off) and, if wanted, a white border of one pixel as in ACEX (`axr_showBorder`, on); the others never have an outline (Mia 2026-12-24).
A value that cannot be picked is dark with slanted stripes (`axr_showStripes`, on; `fn_uiStripes`): one picture shown pixel for pixel and cut off by a group, so the stripes never stretch. Direction: the picture in class `axr_ui_stripes`. Light pictures (average colour from `getTextureInfo`) get dark letters without an outline. The
value's text is its own control (`axr_ui_cellText`); the button keeps the text for scripts but draws it invisibly.
A value without picture (or with a missing one) gets a plain dark texture. The list ends on a whole row: a row is
7 grid times the picture size high in whole pixels (`rowHeight` from `axr_checklist`, as ACE's at 100 %; `fn_listMetrics`). The engine rounds a
row to pixels, so other values let marks and scroll position drift; the list gets one pixel more than its rows, else the
engine counts one row less. This holds, whatever font size ACE's setting gives the list at opening
(4.5 grid by default, `ctrlFontHeight`; used to measure whether name and label fit). The panel is
exactly as high as its content; the rest (less than a row) stays empty between list and bar. With only folded titles it
never scrolls. The engine counts hidden controls when it decides about scrolling. Label and author keep their IDCs in the group, hidden.
Marks (`fn_rowIcons`): a listbox draws nothing over its rows, so they are a pool of disabled pictures, three squares
in whole pixels one above the other, as far from the edge as from the picture; `fn_iconInset` moves the list for that
(Mia 2026-12-24;
dropped: brush, sliders, corner, bar, arrow, dots at the end of the row, number of variants), placed again when list, rows or scroll position change. No tooltip, no mouse.
Picture size (`axr_imageScale`, 0.7 to 2, default 1.2): tiles follow at once, rows at the next opening (`rowHeight` is read when the
display is created).
Sorting: kept on both sides until the game is closed (uiNamespace `axr_cl_session`, Mia 2026-12-25). First opening of a game: alphabetical, with
`axr_rememberSort` (default off) the checklist mode from the profile; ticked mods stay stored.
Camera (`fn_cameraBack`): `cameraEffect` with a render target, started by any script, ends the Arsenal's camera (first
person view with HUD after TRY and back, the same with plain ACE); it is given back after a tenth of a second.
Search (`fn_searchVariants`): ACE deletes rows that do not match; a grouped model without a matching row gets one for
its first variant that matches.
The lists' margins (`fn_uiLayout`, `fn_listMetrics`) are in interface units, not grid: they depend on the player's interface size.
Keyboard: hiding a controls group makes the engine hand the focus to the next control, so an item without options sent
the arrow keys to the other list. `fn_key` makes the step itself, `fn_focus` gives the focus back to the list used
last unless the player moved it, `fn_reveal` keeps the selected row in view when the panel shortens the list. The
engine scrolls in whole rows (`fn_listView`).
Hidden (folded) controls stand at
the top of the panel so they do not stretch its scroll range. The fold button lies over each title: a tooltip or mouse
handler another mod puts on a title control no longer gets the mouse.

Gear button (`fn_arsenalOpened`) and window (`fn_setOpen`, a display of its own over the Arsenal): reads and writes
CBA's values, no copy. Source as in CBA's menu: "server" in single player / as host, else "client" (`fn_setSource`).
Order: Arsenal, other, then after a line "Auto-detection and blacklists" (`_plan` in `fn_setOpen`).
Preview box on the right (`fn_setPreview`, since 2026-12-25 in place of tooltips): title and text of the setting under the
mouse, the reason when it is locked, and two pictures `addons/core/ui/preview/<setting>_0.paa` (off, or 90 %) and `_1.paa`
(on, or 150 %), 512 x 512, cut from game screenshots of the test phase `preview` (`tools/ingame_test`). Without both files the text stands alone
(`axr_rememberSort`, `axr_debug`, the blacklists).
Locked with the reason in the row: set by the mission, by the server, or in `userconfig\cba_settings.sqf`.
`fn_tick` compares the values every frame and calls `fn_liveApply`, so every source of a change counts, also in 3DEN,
where CBA raises no event; not while the interface is hidden (ACE's fills would show the right list again).
The window sets the values at once and hands them to CBA when it closes, when the Arsenal closes, and right after a
confirmed risky change (`fn_setFlush`; CBA's store saves the whole profile once per changed setting). A change is
dropped only if CBA's own value for that source changed meanwhile. A blacklist pattern that would single out more
than 10,000 grouped classes of a tab of `ace_arsenal_configItems` (estimate from an even sample of about 2,000) waits
for a second Enter (`fn_setText`, `fn_setBroad`); switching the left grouping or auto-grouping off asks for a second
click on the same measure. Texture options: one search for an item that has every value `requires[]` names.
What is filled again: the left list (and with it the right one) only when its grouping is or was on and grouping,
auto-detection or a blacklist changed; the checklist switch fills only ACE's sort menus; the
right-list switches only the right list. Switching the left grouping off asks for a second click above 10,000
classes in a tab. The hint search also takes other values of the hovered option as steps on the way, and a jump
to a near variant counts as many lookups as `axr_fnc_find` tries (every value of every other option).

## 10. Loaded together with the original ACEX

Not supported: both provide the `aceax_*` addons and PBO prefixes. Detected at preStart and
preInit by the original's markers (CBA versioning class `aceax`, XEH classes `aceax_*`, more than one
mod providing `CfgPatches >> aceax_main`). Then: three `[AXR] ERROR` lines in the RPT, a message on
screen at mission start, and this mod registers no handlers (it stands down) so the two do not both
rewrite the Arsenal.

## 11. Robustness

Every config read is type-checked. Defects are collected while indexing and logged once per game
start: info naming an undefined model, option without `values[]`, value without a class, value
class without label and picture, duplicate tuples, class value not in `values[]`, case differences,
root info for a missing class, picture file missing (checked lazily, when a button is drawn).
`[] call axr_fnc_validate` returns and logs the full list for mod authors (optionally for one addon).

## 12. Verification

- Offline, independent of the builder: `tools/verify/` holds a Python port of ACEX's option logic
  written from the ACEX source by a separate agent, a Python mirror of this mod's lookup logic, and
  a driver that loads every reachable XtdGear config and compares buttons, grey states and the class
  selected by every possible click. Intentional differences are listed in docs/compat.md and counted
  separately. This checks the algorithm, not the shipped SQF.
- In game: `[] call axr_fnc_selfTest` re-runs ACEX's original logic over the live config for small
  models and samples of large ones, compares it with the index and logs PASS / FAIL lines with timings.
- Lint: every SQF file through the a3ref linter; `hemtt check`.
- Not possible without the game: anything visual, event order, timing. Listed in the README test list.

## 13. As built: deviations from this design

- Index pre-filter: one `"isText (_x >> 'XtdGearInfo' >> 'model')" configClasses` pass per root (section 4.2
  said no string-condition `configClasses`); it is the cheapest way to find the classes at all and runs once
  per game start.
- Record fields: `first` and `present` are arrays per option indexed by value id; `n` / `u` count the classes of
  a model (all / those that make no button appear). `count`, `classes`, `firstClass` do not exist.
- `classSeq` (root -> lower-case class -> sequence number) plus `seqRec` replace a per-class record map.
- A class that is not in the index (scope below 2, no hidden option) can still be worn: `axr_fnc_modelOf`
  then reads its model from the config, like ACEX (found by the offline comparison).
- Duplicate tuples: the earlier class is unreachable in ACEX; the weak match (`first`) is repointed to the
  later class so it never leads to a class ACEX cannot reach (found by the offline comparison).
- Every class with XtdGear data is in the index, also classes no Arsenal lists (scope below 2: 13,824 base
  classes in BWSK Gear). They are known by name, make no button appear and no click leads to them, as in ACEX.
- `seqKey` (sequence number -> tuple key) lets `axr_fnc_tupleOf` answer from the index without config reads.
- Restricted Arsenal, weak match: one pass over the allowed classes of the model finds the first reachable
  class per value (`fn_find.sqf`), cached per kind of list (left tabs until the lists are collapsed again, right panel until it is filled again)
  and every hit is checked against the whitelist before use. Worst case one pass over
  the whitelist per model and opening (measured only in game).
- ACE marks the worn class as "unique" in the tab when the Arsenal does not hold it. Such entries keep their
  value in the collapsed lists, do not count for the "full Arsenal" test, and always keep a row.
- Closing the loadout screen collapses the lists again from ACE's full list (ACE updates the unique items there).
- Found by a review without the builder's context (2026-12-13): the last five points and two `exitWith` slips.
- Auto-detection splits class names at `_` only (no camelCase), and every differing token must be a word of
  `CfgAxrTokens`. Display-name-only evidence was dropped as unsafe.
- 2026-12-14, after the first test in the game: the panel was taken back to ACEX's look and behaviour (no
  "apply to all" button, no filter box, tooltip = description only, no messages, unavailable values
  disabled; the model label is written grey into every row of a model as ACEX does, not only shown on the
  selected one), and auto-detection no longer wants the same model file and mass
  (section 8).
- 2026-12-17, from a second review without the builder's context: the panels are hidden while the loadout screen is
  open (they stayed on screen: ACE hides only its own controls and the frame handler rests there).
- A value index of 250 or more gets IDCs from a separate
  range (9700000 left, 9660000 right) instead of colliding with the next option.
- Panel height: `min(content, 120, half the list)`; changes commit at once (ACEX animated over 0.2 s).
- Whitelist rule: a target is refused only if ACE could list it in the tab and the open Arsenal does not hold it.
- Panel state is driven by a per-frame signature check (Draw3D), not by ACE's selection events alone.
- Right panel IDCs: group 9600000 (+1 label, +2 author), titles 9610000 + i, values 9620000 + i * 1000 + v * 4.
- The offline oracle was written by a separate agent; it stopped before writing its own report, so
  `tools/verify/README.md` was written afterwards by the builder from the code.
- Cost per button at the 460,000-class scale is an estimate from the algorithm (hash lookups); it is measured
  only by `axr_fnc_selfTest` in the game. The cost of building the index is measured, see section 4.2.

## Changes of 2026-12-25 (Mia)
- Folds last until the Arsenal closes; `profileNamespace "axr_layout"` of earlier versions is dropped at the next opening.
- Tooltip of a value (`fn_uiHint`): its name (label, else description); for a blocked one what to select first in amber, a blank line, the name. After a
  click it is built again at once, because the mouse still stands on the value.
- Space: `fn_itemMass` (the game's mass) always as last line of ACE's first page (`fn_statPlace`: behind the fourth line shown for the item, magazines have up to eight); `fn_layoutBars` writes used / whole.
- `fn_tableFit`: the container list is as much narrower as the scroll bar while it has none, so + and - never move. It is a whole
  number of rows and two pixels high, and a jump to a lower row is put on the whole row: otherwise the engine draws no + and - on
  the lowest visible row (measured with the test phase `lastrow`). The picture starts right at the - button.
  The + and the mod logos: `fn_rowEnds` (the engine's own + is invisible, ACE still switches it on and off). Lists 13 and 14 leave the same
  room free: `fn_listWide`. `fn_rowIcons` runs last in the frame, after the panels, else its pictures lie over them for one frame.
- Sorting: after a fill ACE's `ace_arsenal_ignoreFirstSortPanelCall` was still set and the rows stood in config order (measured
  2026-12-25; why ACE's own handler does not run then is not known). `fn_sortRows` therefore sorts lists 13 and 14 inside ACE's
  panelFilled events, before ACE selects a row: no second selection, so a hidden CBA switch state stays and the right list is
  filled once. List 15 gets its amounts only after the event: `fn_sortFix` sorts it in the next frame. A sorting the player picks
  goes through `fn_sortNow` (ACE's `sortPanel`; keeps the switch state and the text in the right search bar).
  `fn_sortName` is the key: small letters, whole numbers filled up to six digits, digits after a point as they are.
- `CfgMagazines` families (`fn_autoBuild`): rounds, mass, ammunition, tracers, last tracers and speed must be equal; the
  ammunition counts by its name without colour words, its kind, hit and calibre (trip flares, tracers); for smoke, flares and chemlights by
  its kind and burning time, from an hour on all alike. ACE's prefix in a class name never counts (ACE_Chemlight_White with Chemlight_Green).

## Catalogue (v12)
Window over the Arsenal with the open category as tiles; a button with a list icon for it stands in the line of the left search bar, between magnifier and gear; the contents and attachments are reached by the switch in its head: docs/catalog.md.

## Vehicles in ACE's test mission

`fn_garageInit` (postInit) recognises the mission by its name "Arsenal" and ACE's function `ace_arsenal_fnc_createTarget`, which only it has. `BIS_fnc_garage` opens its switch, TRY and leaving the mission
only in a mission of that name, so ACE's works for it. Ours: the switch in ACE's display (`fn_garageButton`, places and pictures of the game's), the way there and back (`fn_garageOpen`, `fn_garageBack`), hiding what stands around, and the
button of the pause menu while the player sits in a vehicle (`fn_garagePause`). ACE opens its Arsenal only for a player on foot, so the way back takes the player out and to the start. On both ways `fn_garageFresh` replaces the vehicle by a new one at its place, from what `fn_garageNote` noted when the garage closed (class, paint, attachments, crew by seat). All vehicles stand at `axr_garagePos`, `fn_garageSpot` gives the direction by kind. The garage itself shows every vehicle where the last one stood, looking north, so it is placed anew when the garage closes (`fn_garagePlace`: wheels or skids in the middle of a square scaled to the vehicle; a scale needs a simple object). Drones (`fn_drone`; the garage locks TRY for them, `fn_garageInit` unlocks it):
crew, the player at the start with a terminal of their side, connected; ended by disconnecting and before every way back. Zeus (`fn_zeus`, setting `axr_zeus`) with `fn_zeusEdit` each second: the mission's targets, cover and garage vehicle are not editable and so not shown, with `axr_zeusObjects` they are and `axr_targets` follows what Zeus does. Zeus opened over Arsenal or garage: the game drops the display without its unload event, `fn_tick` / `fn_garageInit` run the clean-up. The Zeus module starts only when it is made with the mission running (time > 0) and has its simulation on; the mission turns that off for everything when its Arsenal opens, so it is made after that.
The way to the garage closes Zeus, its display would stay over the vehicle. `fn_arsenalClosed` notes Zeus's camera for ACE when it was opened after the Arsenal. Tests: phases `garage` and `zeus`, run in ACE's mission.
