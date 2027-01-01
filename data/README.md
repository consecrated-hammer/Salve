# Salve sound data

`modules.json` is the authoritative expansion/season/instance manifest and
links each season to the Blizzard announcement used to select instances.
`debuffs.csv` is the reviewed dispel catalogue and `movement.csv` is the
reviewed root/snare catalogue. `tools/generate_data_modules.py` validates both
and generates the built-in `Catalog/Curated.lua` catalogue included by Salve.

`verified=true` means the row and its dispel school were checked against the
named source. It does **not** claim complete instance coverage. The current DB2
source is an Encounter Journal baseline and does not enumerate ordinary dungeon
trash. An instance with zero rows is kept in the manifest so Salve can report
that Salve has built-in data but no verified candidates are available.

Modules marked `forever_only` supply dispel scopes only on the Camelot client.
The Forever outdoor records pair the aura ID and cure school recorded in game
with client spell data and a source that corroborates the observed zone.
The `global_sounds` scope uses the observed spell IDs and cure schools anywhere
on Forever. It supplies sound registrations only. Local records still control
catalogue-based cell overlays and self-dispel prompts.

`forever_game_data.csv` widens that sound list with debuffs taken from the
Forever client's spell data. Nobody has confirmed them in play, so they are
kept apart from the reviewed records and only ever make a sound. The generator
skips IDs already in `global_sounds` and fails if a reviewed cure school
disagrees. `tools/import_forever_sounds.py` holds the selection rules. For a new
Forever build, download `SpellName`, `SpellCategories`, `SpellEffect`,
`SpellMisc`, `SpellDuration`, `SkillLineAbility` and `ItemEffect`, then run:

```sh
python3 tools/import_forever_sounds.py --db2-dir /path/to/csvs --build 1.60.1.71619
```

For Midnight Season 2 Mythic+, the catalogue also uses the dispel-school spell
metadata in Mythic Dungeon Tools commit `4b8b0b7`. This covers trash and other
enemy spells omitted by the Encounter Journal. Those IDs were checked against
the 12.1.0 DB2 spell categories where available; live `/salve learn` captures
remain the preferred confirmation for the exact aura IDs that reach players.

The 2026-10-27 refresh adds 12 entries from BigWigs v427.8 and LittleWigs
v12.1.22 metadata reviewed against Retail 12.1.5. Living Bomb also has Blizzard
tuning confirmation and successful local combat-log dispels. The delve scopes
2966 (Torment's Rise) and 3079 (Venomfall Deeps) match BigWigs loader data and
DBM 12.1.17 zone declarations. See
[the review](../docs/catalogue-review-2026-10-27.md) for record provenance,
removal caveats and the remaining client checks.

To regenerate after editing either source file:

```sh
python3 tools/generate_data_modules.py
python3 tools/generate_data_modules.py --check
```

New DB2 candidates should enter the CSV as `verified=false`, then be reviewed
before activation. In-game `/salve learn on` discoveries include instance and
dispel-school provenance and can be promoted here after verification.
Automatically captured roots and snares remain in the learned catalogue. Review
and promote only confirmed removals into `movement.csv`; generated verified rows
are the only movement effects allowed to light a Salve cell.

For a new client build, download `JournalInstance`, `JournalEncounter`,
`JournalEncounterSection`, `SpellCategories` and `SpellName` CSVs from
wago.tools into one directory, update `modules.json`, then run:

```sh
python3 tools/import_db2_candidates.py \
  --db2-dir /path/to/csvs --build 12.1.0.69299 \
  --module Salve_Data_Midnight_S2
```

The importer deliberately marks every generated row unverified. Review the
diff and promote approved rows before running the catalogue generator.

`Salve_Data_Older_Dungeons` holds debuffs captured with `/salve learn` in dungeons
outside the current season, with dispel schools checked against client build
12.1.7.71586. It covers what has been met in play, not whole dungeons.
