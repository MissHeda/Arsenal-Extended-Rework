# Offline comparison: ACEX 0.10.0 against Arsenal Extended Rework

Checks the lookup algorithm without the game: which buttons a panel lists, which are checked / grey, which class
every click selects, which class stands for a model in the list, which in-game actions exist.

| file | role |
|---|---|
| `cfg.py`, `extract_configs.mjs`, `dataset.py` | read configs (source `config.cpp` with preprocessor, or debinarized PBOs) into normalized datasets, cached in `local/datasets/*.pkl` |
| `acex_port.py` | the oracle: a port of ACEX's SQF, every line cites its source; where ACEX iterates a hashmap it returns the set of possible answers |
| `test_port.py` | hand-made cases for the oracle |
| `analysis.py` | data defects of a dataset (oracle side) |
| `axr_mirror.py` | a Python mirror of this mod's SQF (`fn_buildIndex`, `fn_modelOf`, `fn_tupleOf`, `fn_find`, `fn_options`, `fn_uiBuild`, `fn_uiRefresh`, `fn_uiClick`, `fn_filterVirtual`, `fn_ingameActions`) and `known_differences()`, the rules that name an intended difference |
| `compare.py` | the driver |

Datasets: `acex_core`, `compat_acebi`, `compat_rhs`, `compat_usp` (Workshop PBOs), `bwsk_weapons`, `bwsk_gear`,
`bwsk_vehicles` (the three BWSK worktrees, read only). Paths are set at the top of `dataset.py` or by `VERIFY_*`
environment variables. Scenarios per model: full Arsenal, one faction, three whitelists (random tenth, first five,
all classes with one value); sampled (3000 / 300 classes per model) unless `--full`.

    python -X utf8 -I tools/verify/compare.py --self                 # the oracle alone: statistics, invariants
    python -X utf8 -I tools/verify/compare.py [--dataset NAME ...]   # compare; exit 1 on unexplained differences
    python -X utf8 -I tools/verify/compare.py --rebuild              # rebuild the datasets first

Run it on Mia's PC only through the shared wrapper (one heavy job at a time, memory cap):

    python -X utf8 -I %USERPROFILE%\.claude\tools\heavy.py --name "axr compare" --max-gb 4 -- python -X utf8 -I tools/verify/compare.py

Unexplained differences are written to `local/verify_diff_<dataset>.jsonl`.

## What it does not prove

- It compares two Python programs. The mirror was written from the SQF by the builder; a slip in the SQF that
  the mirror does not repeat stays invisible. `axr_fnc_selfTest` in the game compares the shipped index with a
  brute-force search over the live config.
- Auto-detected families have their own tool: `auto_check.py` ports the rules of `fn_autoBuild.sqf` and lists
  the families found and the near misses per group of addons (`--groups base bwsk_weapons`, `--strict` = the
  rule before 2026-12-14, `--compare`). Keep its rules in step with the SQF by hand.
- Not modelled here: auto-detected families, the blacklist settings, texture options, the right panel, container
  rows, everything visual, event order, timing.
- `aceListed` (which classes ACE lists in which tab) is derived from config by `dataset.py`, not taken from a
  running ACE.
