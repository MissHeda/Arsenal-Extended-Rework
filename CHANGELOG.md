# Changelog

## 1.0.0 (first release)

Stand-alone replacement for ACE3 Arsenal Extended - Core 0.10.0. Reads the same `XtdGearModels` / `XtdGearInfos` /
`XtdGearInfo` data and keeps every public `aceax_*` name, so data mods work unchanged.

- Option panel as in Arsenal Extended, built from one index made at game start: opening the Arsenal, selecting an
  item and clicking a value stay fast with very large mods.
- A thin line between the item list and the option panel; no empty header line above the panel when a model has no
  label (less space than in Arsenal Extended), option titles no longer cut off at the bottom.
- Right panel: optics, rail, muzzle and bipod variants as one row with buttons.
- Grouped variants in the uniform, vest and backpack inventory lists.
- Auto-detection of colour / camouflage variants without XtdGear data (setting, blacklist).
- Mod checklist and "sort by mod".
- Resize and fold: wider item lists, option panel height, folded options and panels; stored per player, double-click
  a grip for its default size, "Reset layout" in the settings window.
- A double arrow beside the mouse pointer over a resize grip and while dragging it.
- Settings window behind the gear button at the top right of the Arsenal; every feature has a CBA setting.
- Broken data in other mods is tolerated and listed once (`[] call axr_fnc_validate`).
- Loaded together with the original ACEX Core it reports the conflict and switches itself off.
