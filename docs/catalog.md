# Catalogue (v14) - interface between data and window

One window over the Arsenal with the items of the open category as tiles. Entries come from ACE's own list of that side
(left 13, right 14 for a weapon's attachments and magazines, 15 for the contents of uniform, vest, backpack) after our grouping and sorting, so a
restricted Arsenal, blacklists and one tile per model are right by construction. Text in ACE's search bar must not thin the
catalogue: it is ignored (list refilled without it, text put back on closing). The mods unticked in the checklist: its
filter pauses while the catalogue is open (`axr_cl_paused`), ACE's lists hold every row, because taking an item needs its row. The window opens with the ticked
mods lit and exactly the rows the Arsenal shows (`fn_catChecked`); "All" shows everything. Closing filters the lists again (`fn_catSearch`).

## Data (functions fn_cat*.sqf below, no controls touched except catTake and the refill in catRead)
Entry: `[class, name, picture, mod key, mod name, has options <BOOL>, natural sort key, config root, greyed <BOOL>, amount]`
- `axr_fnc_catRead [side <STRING> "left"/"right"]` -> entries in the order of the list, "Empty" as class "" first when ACE has it.
  Empties ACE's search bar; whoever read a side calls `axr_fnc_catSearch [side, true]` once when the window is gone. The config
  root is a name; faces stand below `CfgFaces >> <type>`, insignia can stand in the mission, "" = not found.
- `axr_fnc_catSearch [side, back]` -> false: takes the text out of ACE's search bar, also the last search of an emptied bar (catRead does it), true: puts it back, not
  after a change of the tab. Does nothing without an Arsenal display.
- `axr_fnc_catRow [side, class]` -> `[row, whether it is the class's own]`: the row of a class or of its model, -1 none.
- `axr_fnc_catMods [entries]` -> `[[mod key, name, logo, count], ...]`, Vanilla first, then by name; without "All" and without mods that have nothing here.
- `axr_fnc_catSorts [side]` -> `[[id, title], ...]` ACE's sorts for the tab that apply (their own conditions), as in ACE's field; "Sort by checklist" only while the Arsenal sorts that side by it (then it is the one selected).
- `axr_fnc_catFilter [entries, mod key ("" = all) or several keys, search text, only with options, sort id, ascending, wait (default true), kept classes]` -> indices into entries.
  Entries: the array catRead returned itself, no copy (order and search texts are kept with it). Ascending as ACE calls it: Z to A.
  Search in name, class, mod name, and in names and classes of the variants grouped into the entry; every word must match, plain text (no patterns).
  With `wait` false the variants count only as far as `axr_fnc_catNames` has read them.
- `axr_fnc_catNames [side, seconds]` -> all read. Reads the names of the variants for the search, -1 all at once, 0 only asks. Kept per
  model for the game while the Arsenal offers the same classes.
- `axr_fnc_catGrey` -> whether an entry of the contents changed: carries ACE's greying over after catTake changed the free space.
- `axr_fnc_catCurrent [side, itself]` -> class to mark on opening (worn / mounted / selected), "" for none. An item without a
  row: the class shown for its model, with `itself` true the item.
- `axr_fnc_catTake [side, class, amount]` -> left and attachments: selects the class through ACE as a click on the row (a variant of
  the row's model through the same way as axr_fnc_uiPick); contents: ACE's + and - button, one piece, five from an amount of 5 on. Returns true when it worked. Greyed and amount of the class change in place
  in the last array of catRead, greyed of the others with catGrey in the next frame; a variant without a row of its own gets one: read again then.

## Window
A child display of the Arsenal (`axr_catDisplay`); Esc closes only it. Sizes in ACE's grid, tiles in whole pixels.
- `fn_catButton`: the button in the line of the left search bar; the right side has none, its search bar stays as ACE made it (place: `fn_arsenalOpened`).
- Row of categories at the top: a click notes the tab in "goto", `fn_catTick` calls `fn_catGoto` in the next frame, which opens ACE's tab and has
  `fn_catOpen` build the same window anew (a button must not delete itself).
- One row of tabs: ACE's left ones, or on the right side its right ones. The switch in the head (`fn_catSwitch`) goes from gear to contents / attachments and back; on the right
  side the column on the right starts with the choice of container (with free space) or weapon. `fn_catGoto` stays on the right side
  from container to container and from weapon to weapon. `fn_catState` updates which of them ACE offers, and the free space.
- Everything with words that is pressed is a plate with words below a see-through `axr_ui_catHit`: the engine draws a clicked button over its neighbours.
- `fn_catStats`: ACE's stats of the marked item, all pages, at the bottom of the right side; takes at most half the room when there are options.
- "frame": white outline of the marked tile. "wornLine": line along the lower edge of the tile that shows the class worn ("wornCls", nil for contents), follows every take.
- `fn_catChecks`: with "Sort by checklist" the field "Mods (x/y)" and the checklist itself stand in the place of the direction; ticks go through `axr_cl_fnc_onListSel`, ACE's lists follow on closing.
- Setting `axr_catOneClick` (off): `fn_catClick` and `fn_catVariant` go on to `fn_catSelect` at once; not for the contents of a container, where every click would add a piece.
- `fn_catOver`: setting `axr_searchAll`, a search text shows all matches; the filters from before ("before") return with the empty text.
- `fn_catOpen` creates everything, state in the hashmap `axr_cat`. `fn_catClose` / `fn_catClosed` clear it; `fn_catTick` (every frame)
  closes it when the category changes, the loadout screen opens or the interface is hidden, runs the search 0.25 s after the
  last letter, glides the tiles, reads variant names (5 ms per frame, then the tiles they add), and after closing puts ACE's search text
  back and gives the keyboard to the list of that side.
- `fn_catList` (filter) -> `fn_catDraw` (tiles). Only the rows in view and one more exist; row r of the list always uses tile row
  r mod rows, so scrolling fills only what comes in. `fn_catScroll`, `fn_catMouse` (wheel, scroll bar), `fn_catKey`.
- `fn_catTabs` draws the mod tabs (whole tabs only, arrows and wheel move them), `fn_catTab` picks one.
- `fn_catMark` -> `fn_catDetail` (right side), `fn_catVariant` (option picked), `fn_catClick`, `fn_catSelect` (takes; the window stays open).
- The options are the panel functions `axr_fnc_ui*` with a third side: `axr_ars "cat"` holds what "left" and "right" hold, plus
  "display" (the window) and "folded" (own folds, until the window closes). `fn_uiPick` only changes the marked class there.
  IDCs 9500000 to 9599999. Texture options are left out: they change the unit at once.
