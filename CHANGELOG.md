# Changelog

## 1.2.1

- Fixed: the variant buttons below the left list (weapons, uniforms, vests and so on) and below the items of a vehicle did nothing in 1.2.0.

## 1.2.0

- Vehicle Arsenal: vehicles in a window that looks and works like the ACE Arsenal.
  - Left: all vehicles of the game and of every mod (cars, armor, helicopters, planes, ships, static weapons) with search and sorting by name,
    mod, faction, speed, armor, seats, fuel, cargo space, pylons and lift capacity, ascending or descending. The three settings for remembered
    sortings apply here too. Versions of a vehicle (M-ATV, HMG, GMG) share a row, with buttons below the list.
  - Right, next to the list: paint, parts, pylons (one or all at once, presets, mirroring, pilot or gunner), crew seat by seat, inventory.
  - Catalog of the vehicles with photos, search, sorting, versions and values. A click on a mod shows all its vehicles; so does a click on the box with
    the name and the mod at the bottom right.
  - Equipment of the crew in a panel below the seats, for everybody at once or for one person: "Edit" (or a double click, also in the picture) opens the ACE Arsenal for somebody,
    "Apply to unit" leads back. Players are never changed.
  - Zeus: a double click on a vehicle has a button for the Vehicle Arsenal, also in the windows of ZEN.
  - Right, two more columns: the kinds of items of the left and of the right side of the ACE Arsenal, also tabs that mods add there, with - and + at the
    marked row and a load bar. Items of one group share a row, with the option panel below the list.
  - Loadouts of vehicles as ACE has them for soldiers: own ones, default ones of the mission (editor, Zeus) and public ones that every player can put
    onto their vehicle. Paint, parts, pylons, inventory and the crew with its equipment.
  - Stats on two pages, export and import, hidden interface, night vision, as in the ACE Arsenal.
  - An entry wherever ACE has one for its Arsenal: right click in the editor (beside the game's garage), attributes of a vehicle in the
    editor, Zeus modules (open, add, remove), interaction menu of a vehicle, functions for scripts.
  - ACE's test mission: the switch at the top leads here and back, no longer to the game's Virtual Garage.
- ACE's test mission: time of day (dawn, morning, noon, afternoon, dusk, night) in ACE's self interaction menu, on foot and in a vehicle.
- Whitelist and blacklists: a wildcard inside an entry works without a `*` in front: `AK12*545` finds `arifle_AK12_GL_545_F`. Until now such
  an entry had to match the whole class name and found nothing. `H_*` (starts with) and `*_tna_F` (ends with) stay as they were.
- Setting "Remember the last sorting" (on by default, as it was until now) with two settings of its own, both off by default:
  - "Remember sorting after a restart as well": now every sorting with its direction, not only "Sort by checklist".
  - "Own sorting per category": weapons, helmets, optics and so on each keep their own sorting and direction.
- "Sort by checklist" picked while a list was sorted ascending: the list follows "Sort ascending" of the checklist at once,
  not only after another category was opened.

## 1.1.0

- Whitelist "always group": enter parts of class names, every entry puts all matching items of a list into one row.
  Order when several rules want the same item: "never group", data of a mod, first matching entry of the whitelist,
  auto-detection. An item is never in two rows.
- Both blacklists take parts of class names too: `pilot` now means what `*pilot*` meant. Entries from 1.0.0 without `*` or
  `?` matched one class exactly and can match more now.
- Settings: "Picture size" stands at the end of the Arsenal section.

## 1.0.0 (first release)

Stand-alone replacement for ACE3 Arsenal Extended - Core 0.10.0. Reads the same `XtdGearModels` / `XtdGearInfos` /
`XtdGearInfo` data and keeps every public `aceax_*` name, so data mods work unchanged.

- Option panel as in Arsenal Extended, built from one index made at game start: opening the Arsenal, selecting an
  item and clicking a value stay fast with very large mods.
- Option panel with a header bar right below the list (name, author, fold arrow) on a surface of its own,
  one even spacing, values clear of the scroll bar; the list ends on a whole row.
- Setting: three small squares left of the picture of every item that has options (on by default). Setting "Group name on the right": the grey name
  a mod gave a group of variants, at the end of the row (on by default).
- The search also finds variants that are grouped into one row, by name or class.
- Catalog: a button with a list icon beside the left search bar opens the items of the open category as large tiles, one per group of variants, with a tab
  for every mod, a search, sorting, "Only with options" and one long page to scroll. A row at the top switches between all categories of the left list; the switch
  "Gear (left side panel) / Contents (right side panel)" in the head leads to the attachments and magazines of the weapon or the contents of uniform, vest and backpack, there with the free space of each. It opens with the mods ticked in the checklist;
  "All" shows everything, Ctrl + click adds or hides a mod. The item worn has a white line below it, the selected one a white outline. Author, mod, options and all stats stand on the right,
  the class name in the tooltip. "Select" or a double click puts an item on and the catalog stays open, "Back" closes it.
  While the Arsenal sorts by checklist, the catalog does too: same order, and the same "Mods (x/y)" list with all its ticks beside it.
- Setting "Search overrides filter" (on by default): a search in the Arsenal and in the catalog shows every match, also of mods that are unticked.
- Setting "One click equips in the catalog" (off by default): a click on a tile or on an option puts the item on at once.
- ACE's test mission ("ACE Arsenal" in the main menu): a switch at the top leads to the game's Virtual Garage and back, as in the game's own Virtual Arsenal.
  "Close" there leads back too, targets and target vehicles blink and stand up again after a few seconds. The vehicle stands
  47 m from the start, in the middle of a square that fits it; planes look east for the take-off, everything else north to the targets.
  "Try" works for drones too: you stand at the start, connected to the drone with a terminal, which goes again when you disconnect.
  You are Zeus there (setting, on by default). The mission's own objects are not shown in Zeus unless a setting says so.
- Opening Zeus while the Arsenal is up closes the Arsenal properly (with plain ACE its camera stays and it cannot be opened any more).
  "Try" there puts you into the vehicle, the pause menu leads back to the garage, where the vehicle stands anew: engine off, full, undamaged, with its crew.
- The bright bar and the squares stay on their rows at every interface size and picture size.
- The bright bar of an item that does not fit any more has no dark line in it.
- Arrow keys up and down stay in the list used last and keep the selected row in view.
- The tooltip of an option is its name, nothing else. A blocked one says first, in amber, what to select, then a blank line and the name.
- Every list is sorted by name, numbers by their size ("3.2 meters" before "12.2 meters"), letters with marks with their plain letter (Ü with U); "sort by checklist" by mod, then name.
- Smoke and flare rounds of one kind are one row with their colours as options; magazines only when nothing but the magazine's own
  colour differs (same rounds, ammunition, tracers, speed and weight).
- Space in uniform, vest and backpack in numbers (used / whole); the space an item needs is the last line of the first stats page, for attachments in a container too.
- Container list: + and - keep their place when the scroll bar comes and are there on every row, the last one too; pictures start right at the - button, names behind them, the +
  stands at the scroll bar. Every row shows the logo of its mod on the right as in the left list (ACE's setting for mod icons counts), the selected one its + there.
- All item lists: rows look the same whether the list scrolls or not; without a scroll bar its place stays free.
- Extra tabs of a container (ACE's tools, medical, food, tabs of other mods) are grouped too.
- Automatic grouping: chemlights, trip flares and magazines that differ in the colour of their tracers.
- A click on a row no longer shows squares and the bright bar in wrong places for a frame.
- The name of an item is no longer cut off by the model name on small screens.
- Options that do not go with the current choice are dark with slanted stripes (setting, on).
- The chosen value has a highlight border (setting, on) and a tick (setting, off); dark letters on light values; values without a picture are plain dark instead of see-through.
- Right panel: optics, rail, muzzle and bipod variants as one row with buttons.
- Grouped variants in the uniform, vest and backpack inventory lists.
- Auto-detection of colour / camouflage variants without XtdGear data (setting, blacklist).
- Mod checklist and "sort by mod".
- A list that no longer fits when the option panel opens gets its scroll bar.
- Fold options and panels; everything is open again the next time the Arsenal opens. The panel is exactly as high as its content.
- Both sides end at the same height; the load bar of a container stands at the bottom, with the space used in
  per cent.
- Settings for the picture size (70 to 200 %, default 120 %) and for remembering the last sorting after a restart (off: alphabetical first). Until the game is closed the Arsenal keeps the sorting either way.
- The Arsenal gets its camera back when a picture-in-picture script of another mod took it.
- Settings window behind the gear button at the end of the left search bar; every feature has a CBA setting.
- Preview box in the settings window instead of tooltips: point at a setting and it says what it does, for most with two
  pictures from the game, off and on. The blacklists stand last, under a heading of their own.
- Models without any option do not hide their variants behind one row.
- No index build on dedicated servers and headless clients until a script asks for a model.
- A worn variant that has no row of its own stays on, with everything in it, when the loadout screen closes.
- ACE's favourites view: every favourite has a row of its own, also when its group shares one in the full list.
- Gear change in the field: when the time is over it checks again that the item is still worn and what it uses is still there; an item
  that comes back and fits nowhere is put into the vehicle or on the ground instead of being lost.
- The search on the right finds grouped variants also when grouping on the left is off, and magazines by their exact class name.
- Eden Editor: a texture option goes to every selected unit.
- Broken data in other mods is tolerated and listed once (`[] call axr_fnc_validate`).
- Loaded together with the original ACEX Core it reports the conflict and switches itself off.
