# Catalogue (v12) - interface between data and window

One window over the Arsenal with the items of the open category as tiles. Entries come from ACE's own list of that side
(left 13, right 14 for a weapon's attachments and magazines, 15 for the contents of uniform, vest, backpack) after our grouping and sorting, so a
restricted Arsenal, blacklists and one tile per model are right by construction. Text in ACE's search bar must not thin the
catalogue: it is ignored (list refilled without it, text put back on closing). Mods unticked in the checklist stay hidden.

## Data (functions fn_cat*.sqf below, no controls touched except catTake and the refill in catRead)
Entry: `[class, name, picture, mod key, mod name, has options <BOOL>, natural sort key, config root, greyed <BOOL>, amount]`
- `axr_fnc_catRead [side <STRING> "left"/"right"]` -> entries in the order of the list, "Empty" as class "" first when ACE has it.
- `axr_fnc_catMods [entries]` -> `[[mod key, name, logo, count], ...]`, Vanilla first, then by name; without "All" and without mods that have nothing here.
- `axr_fnc_catSorts [side]` -> `[[id, title], ...]` ACE's sorts for the tab that apply (their own conditions), as in ACE's field.
- `axr_fnc_catFilter [entries, mod key ("" = all), search text, only with options, sort id, ascending]` -> indices into entries.
  Search in name, class, mod name, and in names and classes of the variants grouped into the entry; every word must match, plain text (no patterns).
- `axr_fnc_catCurrent [side]` -> class to mark on opening (worn / mounted / selected), "" for none.
- `axr_fnc_catTake [side, class, amount]` -> left and attachments: selects the class through ACE as a click on the row (a variant of
  the row's model through the same way as axr_fnc_uiPick); contents: amount +1/-1 as ACE's + and - buttons do. Returns true when it worked.

## Window (fn_catOpen, catButton, catDraw, ..., changes to ui* functions, config classes, texts)
A child display of the Arsenal; Esc closes only it. State in the hashmap `axr_cat`. Only as many tiles as fit are created and
filled anew while scrolling. The option field on the right uses the option panel's own functions (side "cat": a pick changes the
marked class, nothing is put on before Select).
