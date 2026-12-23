# Changelog

## 1.0.0 (first release)

Stand-alone replacement for ACE3 Arsenal Extended - Core 0.10.0. Reads the same `XtdGearModels` / `XtdGearInfos` /
`XtdGearInfo` data and keeps every public `aceax_*` name, so data mods work unchanged.

- Option panel as in Arsenal Extended, built from one index made at game start: opening the Arsenal, selecting an
  item and clicking a value stay fast with very large mods.
- Option panel with a header bar right below the list (name, author, fold arrow) on a surface of its own,
  one even spacing, values clear of the scroll bar; the list ends on a whole row.
- A symbol beside the mod icon marks every item that has options (item list, attachments, container contents): its tooltip names them, a
  click selects the item. The grey model label can be switched on instead or as well.
- The search also finds variants that are grouped into one row, by name or class (in containers by name).
- Arrow keys up and down stay in the list used last and keep the selected row in view.
- Settings for the font size and the picture size of lists and option panels.
- Values have a thin outline, bright around the chosen one; values without a picture are plain dark instead of see-through.
- Right panel: optics, rail, muzzle and bipod variants as one row with buttons.
- Grouped variants in the uniform, vest and backpack inventory lists.
- Auto-detection of colour / camouflage variants without XtdGear data (setting, blacklist).
- Mod checklist and "sort by mod".
- Resize and fold: wider item lists, folded options and panels; stored per player, double-click
  a grip for its default size, "Reset layout" in the settings window.
- The mouse pointer turns into a double arrow over the edge of a list and while dragging it.
- Settings window behind the gear button at the end of the left search bar; every feature has a CBA setting.
- Models without any option do not hide their variants behind one row.
- No index build on dedicated servers and headless clients until a script asks for a model.
- Broken data in other mods is tolerated and listed once (`[] call axr_fnc_validate`).
- Loaded together with the original ACEX Core it reports the conflict and switches itself off.
