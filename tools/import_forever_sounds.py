#!/usr/bin/env python3
"""Select Forever's dispel-alert sound IDs from downloaded wago.tools CSVs.

The result is a list of debuffs the client's own data says can be cured. Nobody
has confirmed them in play, so they only ever make a sound: they never light a
cell or prompt a self-dispel.
"""

from __future__ import annotations

import argparse
import csv
import os
import re
import tempfile
from collections import defaultdict
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
OUTPUT_PATH = ROOT / "data" / "forever_game_data.csv"
FIELDS = ["spell_id", "spell_name", "dispel_type", "source_build"]
DISPEL_TYPES = {"1": "Magic", "2": "Curse", "3": "Disease", "4": "Poison"}

# SpellEffect.ImplicitTarget values that can only be an enemy of the caster.
ENEMY_TARGETS = {"2", "6", "8", "15", "16", "24", "28", "53", "54", "104"}
# SpellMisc.Attributes_0: the client shows the aura as a debuff.
DEBUFF_FLAG = 0x04000000
# Slows and attack-speed changes alone: constant, and rarely worth a dispel.
SLOW_AURAS = {"31", "33", "65", "129", "138", "193", "216", "319"}
# Loss of control. Players' own Magic is kept only when it has one of these.
CONTROL_AURAS = {"2", "5", "6", "7", "12", "25", "26", "27", "56", "60", "95", "128", "177"}
JUNK_NAME = re.compile(
    r"\b(?:test|old|unused|dnd|deprecated|nyi|visual|copy of)\b|Forsaken Skill", re.IGNORECASE)
JUNK_EXACT_CASE = re.compile(r"TEST|^OLD")
MIN_SECONDS = 3
# Flagged like debuffs, but wanted, harmless or not real.
EXCLUDED = {
    3574, 8067, 15822, 16499, 24360, 28608, 420825, 447892,
}


def read_csv(path: Path):
    with path.open(newline="", encoding="utf-8") as handle:
        yield from csv.DictReader(handle)


def select(directory: Path) -> dict[int, tuple[str, str]]:
    """Spell ID -> (name, dispel type) for every debuff worth a sound."""
    names = {int(row["ID"]): row["Name_lang"] for row in read_csv(directory / "SpellName.csv")}
    schools = {
        int(row["SpellID"]): DISPEL_TYPES[row["DispelType"]]
        for row in read_csv(directory / "SpellCategories.csv")
        if row["DispelType"] in DISPEL_TYPES and row["DifficultyID"] == "0"
    }
    effects = defaultdict(list)
    for row in read_csv(directory / "SpellEffect.csv"):
        if int(row["EffectAura"]):
            effects[int(row["SpellID"])].append(row)
    misc = {
        int(row["SpellID"]): row
        for row in read_csv(directory / "SpellMisc.csv") if row["DifficultyID"] == "0"
    }
    durations = {
        row["ID"]: int(row["Duration"]) / 1000 for row in read_csv(directory / "SpellDuration.csv")
    }
    players = {int(row["Spell"]) for row in read_csv(directory / "SkillLineAbility.csv")}
    players |= {int(row["SpellID"]) for row in read_csv(directory / "ItemEffect.csv")}

    selected = {}
    for spell_id, school in schools.items():
        name, auras = names.get(spell_id), effects.get(spell_id)
        if not name or not auras or spell_id in EXCLUDED:
            continue
        if JUNK_NAME.search(name) or JUNK_EXACT_CASE.search(name):
            continue
        info = misc.get(spell_id, {})
        flagged = bool(int(info.get("Attributes_0") or 0) & DEBUFF_FLAG)
        hostile = all(
            row["ImplicitTarget_0"] in ENEMY_TARGETS or row["ImplicitTarget_1"] in ENEMY_TARGETS
            for row in auras
        )
        if not flagged and not hostile:
            continue
        if 0 < durations.get(info.get("DurationIndex"), 0) < MIN_SECONDS:
            continue
        if school == "Magic":
            kinds = {row["EffectAura"] for row in auras}
            if kinds <= SLOW_AURAS or (spell_id in players and not kinds & CONTROL_AURAS):
                continue
        selected[spell_id] = (name, school)
    return selected


def write_csv_atomically(path: Path, rows: list[dict[str, str]]) -> None:
    with tempfile.NamedTemporaryFile(
        "w", newline="", encoding="utf-8", dir=path.parent,
        prefix=f".{path.name}.", suffix=".tmp", delete=False,
    ) as handle:
        temporary = Path(handle.name)
        writer = csv.DictWriter(handle, fieldnames=FIELDS, lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)
    try:
        temporary.chmod(0o644)
        os.replace(temporary, path)
    except BaseException:
        temporary.unlink(missing_ok=True)
        raise


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--db2-dir", required=True, type=Path)
    parser.add_argument("--build", required=True)
    args = parser.parse_args()

    selected = select(args.db2_dir)
    write_csv_atomically(OUTPUT_PATH, [
        {"spell_id": spell_id, "spell_name": name, "dispel_type": school, "source_build": args.build}
        for spell_id, (name, school) in sorted(selected.items())
    ])
    print(f"selected {len(selected)} debuffs from {args.build}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
