#!/usr/bin/env python3
"""Validate Salve's catalogue and generate its built-in data library."""

from __future__ import annotations

import argparse
import csv
import json
import re
import sys
from collections import defaultdict
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
MODULES_PATH = ROOT / "data" / "modules.json"
DEBUFFS_PATH = ROOT / "data" / "debuffs.csv"
MOVEMENT_PATH = ROOT / "data" / "movement.csv"
GAME_DATA_PATH = ROOT / "data" / "forever_game_data.csv"
VALID_DISPELS = {"Magic", "Curse", "Disease", "Poison"}
FOLDER_RE = re.compile(r"^Salve_Data_[A-Za-z0-9_]+$")
DISPEL_SCOPES = (("instance", "instances"), ("map", "maps"), ("global", "global_sounds"))


def lua_string(value: str) -> str:
    return json.dumps(value, ensure_ascii=False)


def load_sources() -> tuple[dict, dict[str, list[dict]], dict[str, list[dict]], dict[str, dict]]:
    config = json.loads(MODULES_PATH.read_text(encoding="utf-8"))
    main_toc = (ROOT / "Salve.toc").read_text(encoding="utf-8")
    version_match = re.search(r"^## Version:\s*(\S+)\s*$", main_toc, re.MULTILINE)
    interface_match = re.search(r"^## Interface:\s*(\d+)\s*$", main_toc, re.MULTILINE)
    toc_version = version_match.group(1) if version_match else None
    # Local `-devN` builds identify the copied test addon in-game without
    # regenerating or version-bumping the bundled release catalogue.
    data_version = re.sub(r"-dev\d+$", "", toc_version or "")
    if not toc_version or data_version != config.get("version"):
        raise ValueError("data version does not match Salve.toc")
    if not interface_match or int(interface_match.group(1)) != int(config.get("interface", 0)):
        raise ValueError("data interface does not match Salve.toc")

    modules: dict[str, dict] = {}
    scope_owner: dict[tuple[bool, str, int, int], str] = {}

    for module in config.get("modules", []):
        folder = module.get("folder", "")
        if not FOLDER_RE.fullmatch(folder) or folder in modules:
            raise ValueError(f"invalid or duplicate module folder: {folder!r}")
        if not str(module.get("manifest_source", "")).startswith("https://"):
            raise ValueError(f"authoritative manifest source is required for {folder}")
        module["priority"] = int(module["priority"])
        forever_only = module.get("forever_only", False)
        if not isinstance(forever_only, bool):
            raise ValueError(f"forever_only must be a boolean for {folder}")
        all_ids: set[int] = set()
        for scope_type, field in DISPEL_SCOPES:
            for scope in module.get(field, []):
                scope["id"] = int(scope["id"])
                valid_id = (forever_only and scope["id"] == 0) if scope_type == "global" else scope["id"] > 0
                if not valid_id or scope["id"] in all_ids:
                    raise ValueError(f"invalid or duplicate scope in {folder}: {scope['id']}")
                all_ids.add(scope["id"])
                priority_key = (forever_only, scope_type, scope["id"], module["priority"])
                if priority_key in scope_owner:
                    raise ValueError(
                        f"{scope_type} {scope['id']} has equal-priority owners: "
                        f"{scope_owner[priority_key]} and {folder}"
                    )
                scope_owner[priority_key] = folder
        modules[folder] = module

    records: dict[str, list[dict]] = defaultdict(list)
    movement: dict[str, list[dict]] = defaultdict(list)
    seen: set[tuple[str, int, int]] = set()
    with DEBUFFS_PATH.open(newline="", encoding="utf-8") as handle:
        reader = csv.DictReader(handle)
        required = {
            "module", "instance_id", "spell_id", "spell_name", "dispel_type",
            "source", "source_build", "verified", "self_alert",
        }
        if set(reader.fieldnames or []) != required:
            raise ValueError("debuffs.csv headers do not match the required schema")
        for line_number, row in enumerate(reader, start=2):
            folder = row["module"]
            if folder not in modules:
                raise ValueError(f"line {line_number}: unknown module {folder}")
            row["instance_id"] = int(row["instance_id"])
            row["spell_id"] = int(row["spell_id"])
            valid_scopes = {item["id"] for _, field in DISPEL_SCOPES for item in modules[folder].get(field, [])}
            if row["instance_id"] not in valid_scopes:
                raise ValueError(
                    f"line {line_number}: instance {row['instance_id']} is not in {folder}"
                )
            if row["spell_id"] <= 0 or row["dispel_type"] not in VALID_DISPELS:
                raise ValueError(f"line {line_number}: invalid spell ID or dispel type")
            if row["verified"] not in {"true", "false"}:
                raise ValueError(f"line {line_number}: verified must be true or false")
            if row["self_alert"] not in {None, "", "true", "false"}:
                raise ValueError(f"line {line_number}: self_alert must be true or false")
            row["self_alert"] = row["self_alert"] == "true"
            if not row["source"] or not row["source_build"]:
                raise ValueError(f"line {line_number}: provenance is required")
            key = (folder, row["instance_id"], row["spell_id"])
            if key in seen:
                raise ValueError(f"line {line_number}: duplicate spell record {key}")
            seen.add(key)
            records[folder].append(row)

    for folder, rows in records.items():
        global_schools = {row["spell_id"]: row["dispel_type"] for row in rows if row["instance_id"] == 0}
        for row in rows:
            global_school = global_schools.get(row["spell_id"])
            if global_school and row["dispel_type"] != global_school:
                raise ValueError(f"{folder}: conflicting global and local schools for spell {row['spell_id']}")

    movement_seen: set[tuple[str, int, int]] = set()
    with MOVEMENT_PATH.open(newline="", encoding="utf-8") as handle:
        reader = csv.DictReader(handle)
        required = {"module", "instance_id", "spell_id", "spell_name", "source", "source_build", "verified"}
        if set(reader.fieldnames or []) != required:
            raise ValueError("movement.csv headers do not match the required schema")
        for line_number, row in enumerate(reader, start=2):
            folder = row["module"]
            if folder not in modules:
                raise ValueError(f"line {line_number}: unknown module {folder}")
            row["instance_id"] = int(row["instance_id"])
            row["spell_id"] = int(row["spell_id"])
            valid_scopes = {item["id"] for item in modules[folder].get("instances", [])}
            valid_scopes.update(item["id"] for item in modules[folder].get("maps", []))
            if row["instance_id"] not in valid_scopes:
                raise ValueError(f"line {line_number}: instance {row['instance_id']} is not in {folder}")
            if row["spell_id"] <= 0 or row["verified"] not in {"true", "false"}:
                raise ValueError(f"line {line_number}: invalid spell ID or verified value")
            if not row["source"] or not row["source_build"]:
                raise ValueError(f"line {line_number}: provenance is required")
            key = (folder, row["instance_id"], row["spell_id"])
            if key in movement_seen:
                raise ValueError(f"line {line_number}: duplicate movement record {key}")
            movement_seen.add(key)
            movement[folder].append(row)

    return config, records, movement, modules


def load_game_data(modules: dict[str, dict], records: dict[str, list[dict]]) -> dict[str, list[int]]:
    """Dispel type -> Forever spell IDs known from client data, not from play.

    IDs already in the Forever-wide reviewed list are left out. A reviewed
    school that disagrees with the client data is an error, not a choice.
    """
    reviewed, forever_wide = {}, set()
    for folder, module in modules.items():
        if module.get("forever_only", False):
            for row in records.get(folder, []):
                reviewed[row["spell_id"]] = row["dispel_type"]
                if row["instance_id"] == 0 and row["verified"] == "true":
                    forever_wide.add(row["spell_id"])

    result: dict[str, list[int]] = defaultdict(list)
    seen: set[int] = set()
    with GAME_DATA_PATH.open(newline="", encoding="utf-8") as handle:
        reader = csv.DictReader(handle)
        if set(reader.fieldnames or []) != {"spell_id", "spell_name", "dispel_type", "source_build"}:
            raise ValueError("forever_game_data.csv headers do not match the required schema")
        for line_number, row in enumerate(reader, start=2):
            where = f"forever_game_data.csv line {line_number}"
            spell_id, school = int(row["spell_id"]), row["dispel_type"]
            if spell_id <= 0 or school not in VALID_DISPELS or spell_id in seen:
                raise ValueError(f"{where}: invalid or duplicate spell ID, or invalid dispel type")
            if not row["spell_name"] or not row["source_build"]:
                raise ValueError(f"{where}: name and source build are required")
            if reviewed.get(spell_id, school) != school:
                raise ValueError(f"{where}: spell {spell_id} was reviewed as {reviewed[spell_id]}")
            seen.add(spell_id)
            if spell_id not in forever_wide:
                result[school].append(spell_id)
    return {school: sorted(ids) for school, ids in sorted(result.items())}


def render_data(modules: dict[str, dict], records: dict[str, list[dict]],
                movement: dict[str, list[dict]], game_data: dict[str, list[int]] | None = None) -> str:
    """Render one table, retaining only the highest-priority source per scope."""
    selected: dict[tuple[bool, str], tuple[dict, dict, list[dict]]] = {}
    for folder, module in modules.items():
        by_scope: dict[int, list[dict]] = defaultdict(list)
        for record in records[folder]:
            by_scope[record["instance_id"]].append(record)
        for scope_type, field in DISPEL_SCOPES:
            for scope in module.get(field, []):
                key = module.get("forever_only", False), f"{scope_type}:{scope['id']}"
                current = selected.get(key)
                if not current or module["priority"] > current[0]["priority"]:
                    selected[key] = (module, scope, by_scope[scope["id"]])

    movement_ids = sorted({
        record["spell_id"]
        for source in movement.values()
        for record in source
        if record["verified"] == "true"
    })

    lines = [
        "-- Generated by tools/generate_data_modules.py. Edit data/, not this file.",
        "if not Salve then return end",
        "",
    ]
    if movement_ids:
        lines.extend([
            "if Salve.Escape and Salve.Escape.RegisterMovement then",
            f"    Salve.Escape:RegisterMovement(\"Salve\", {{ {', '.join(map(str, movement_ids))} }})",
            "end",
            "",
        ])
    lines.extend([
        "if not Salve.Sound or not Salve.Sound.RegisterData then return end",
        "",
        "local scopes = {",
    ])
    rendering_forever = False
    for forever_only, scope_key in sorted(selected, key=lambda key: (
        key[0], key[1].split(":", 1)[0], int(key[1].split(":", 1)[1])
    )):
        if forever_only and not rendering_forever:
            lines.extend(["}", "", "if Salve.isCamelot then"])
            rendering_forever = True
        module, scope, scope_records = selected[forever_only, scope_key]
        lhs = "scopes" if forever_only else ""
        coverage = module.get("coverage", "Encounter Journal baseline; trash may be absent")
        lines.extend(
            [
                f"    {lhs}[{lua_string(scope_key)}] = {{",
                f"        name = {lua_string(scope['name'])},",
                f"        season = {lua_string(module['title'])},",
                f"        seasonSource = {lua_string(module['manifest_source'])},",
                f"        coverage = {lua_string(coverage)},",
                "        debuffs = {",
            ]
        )
        for record in sorted(scope_records, key=lambda item: item["spell_id"]):
            lines.extend(
                [
                    "            {",
                    f"                spellID = {record['spell_id']},",
                    f"                dispelType = {lua_string(record['dispel_type'])},",
                    f"                name = {lua_string(record['spell_name'])},",
                    f"                verified = {record['verified']},",
                    *(["                selfAlert = true,"] if record["self_alert"] else []),
                    "                provenance = {",
                    f"                    source = {lua_string(record['source'])},",
                    f"                    build = {lua_string(record['source_build'])},",
                    "                },",
                    "            },",
                ]
            )
        lines.append("        },")
        if scope_key == "global:0" and game_data:
            lines.append("        -- From client data, not seen in play. Sounds only.")
            lines.append("        gameData = {")
            for school, ids in game_data.items():
                lines.append(f"            {school} = {{")
                lines.extend(
                    f"                {', '.join(map(str, ids[start:start + 12]))},"
                    for start in range(0, len(ids), 12)
                )
                lines.append("            },")
            lines.append("        },")
        lines.append("    }" if forever_only else "    },")
    lines.extend(["end" if rendering_forever else "}", "", 'Salve.Sound:RegisterData("Salve", scopes)', ""])
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true", help="fail if generated files differ")
    args = parser.parse_args()

    try:
        config, records, movement, modules = load_sources()
        game_data = load_game_data(modules, records)
    except (OSError, ValueError, json.JSONDecodeError) as exc:
        print(f"data validation failed: {exc}", file=sys.stderr)
        return 1

    changed = []
    path = ROOT / "Catalog" / "Curated.lua"
    expected = render_data(modules, records, movement, game_data)
    current = path.read_text(encoding="utf-8") if path.exists() else None
    if current != expected:
        changed.append(path.relative_to(ROOT))
        if not args.check:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(expected, encoding="utf-8", newline="\n")

    if args.check and changed:
        for path in changed:
            print(f"generated file is stale: {path}", file=sys.stderr)
        return 1
    if not args.check:
        print(f"generated one built-in catalogue from {len(modules)} seasons, {sum(map(len, records.values()))} dispel and {sum(map(len, movement.values()))} movement records, plus {sum(map(len, game_data.values()))} Forever sound IDs")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
