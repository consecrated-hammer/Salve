#!/usr/bin/env python3
"""Regression checks for the local staging and catalogue-maintenance tools."""

from __future__ import annotations

import importlib.util
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch


ROOT = Path(__file__).resolve().parents[1]


def load_tool(name: str):
    spec = importlib.util.spec_from_file_location(name, ROOT / "tools" / f"{name}.py")
    assert spec and spec.loader
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


stage = load_tool("stage_addon")
importer = load_tool("import_db2_candidates")
generator = load_tool("generate_data_modules")
forever = load_tool("import_forever_sounds")


class StageAddonTests(unittest.TestCase):
    def test_runtime_allowlist_rejects_secret_and_source_files(self):
        for name in (".env", ".env.production", "release.token", "tools/build.py", "README.md"):
            self.assertFalse(stage.should_copy(Path(name)), name)
        self.assertTrue(stage.should_copy(Path("Features/Sound.lua")))
        self.assertTrue(stage.should_copy(Path("Textures/Salve.tga")))

    def test_dev_versions_are_compact_and_increment(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            source = root / "Salve.toc"
            existing = root / "Installed.toc"
            source.write_text("## Version: 1.5.23\n", encoding="utf-8")
            existing.write_text("## Version: 1.5.23-dev2\n", encoding="utf-8")
            self.assertEqual(stage.staged_version(source, existing, True), "1.5.23-dev3")

    def test_selected_camelot_toc_keeps_its_client_specific_name(self):
        with tempfile.TemporaryDirectory() as directory:
            source, destination = Path(directory) / "source", Path(directory) / "destination"
            source.mkdir()
            destination.mkdir()
            (source / "Salve.toc").write_text("retail", encoding="utf-8")
            (source / "Salve_Camelot.toc").write_text("camelot", encoding="utf-8")
            stage.copy_client_tocs(source, destination)
            self.assertEqual((destination / "Salve.toc").read_text(encoding="utf-8"), "retail")
            self.assertEqual((destination / "Salve_Camelot.toc").read_text(encoding="utf-8"), "camelot")


class ImportTests(unittest.TestCase):
    def test_default_import_keeps_map_only_module(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            catalogue = root / "debuffs.csv"
            original = importer.DEBUFFS_PATH.read_text(encoding="utf-8")
            forever_rows = [row for row in original.splitlines() if row.startswith("Salve_Data_Forever_Outdoor,")]
            self.assertTrue(forever_rows)
            catalogue.write_text(original, encoding="utf-8")
            for name in ("JournalInstance", "JournalEncounter", "JournalEncounterSection", "SpellCategories", "SpellName"):
                (root / (name + ".csv")).write_text("ID\n", encoding="utf-8")
            with patch.object(importer, "DEBUFFS_PATH", catalogue), patch.object(sys, "argv", [
                "import_db2_candidates.py", "--db2-dir", str(root), "--build", "test",
            ]):
                self.assertEqual(importer.main(), 0)
            actual = catalogue.read_text(encoding="utf-8").splitlines()
            self.assertTrue(all(row in actual for row in forever_rows))

    def test_atomic_writer_preserves_self_alert_column(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "debuffs.csv"
            importer.write_csv_atomically(path, [{field: "" for field in importer.FIELDS}])
            header = path.read_text(encoding="utf-8").splitlines()[0]
            self.assertEqual(header.split(","), importer.FIELDS)
            self.assertFalse(list(Path(directory).glob("*.tmp")))


class ForeverSoundTests(unittest.TestCase):
    MODULES = {"Forever": {"forever_only": True}, "Retail": {"forever_only": False}}

    def load(self, body, records):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "game.csv"
            path.write_text("spell_id,spell_name,dispel_type,source_build\n" + body, encoding="utf-8")
            with patch.object(generator, "GAME_DATA_PATH", path):
                return generator.load_game_data(self.MODULES, records)

    @staticmethod
    def row(spell_id, school, scope=0):
        return {"spell_id": spell_id, "dispel_type": school, "instance_id": scope, "verified": "true"}

    def test_reviewed_ids_are_not_repeated(self):
        data = self.load("5,A,Curse,1\n6,B,Curse,1\n7,C,Magic,1\n",
                         {"Forever": [self.row(5, "Curse"), self.row(6, "Curse", 1431)]})
        self.assertEqual(data, {"Curse": [6], "Magic": [7]})

    def test_reviewed_school_must_agree(self):
        with self.assertRaisesRegex(ValueError, "reviewed as Poison"):
            self.load("5,A,Curse,1\n", {"Forever": [self.row(5, "Poison", 1431)]})
        self.assertTrue(self.load("5,A,Curse,1\n", {"Retail": [self.row(5, "Poison", 9)]}))

    def test_bad_rows_are_rejected(self):
        for body in ("5,A,Bleed,1\n", "0,A,Curse,1\n", "5,A,Curse,1\n5,A,Curse,1\n", "5,,Curse,1\n"):
            with self.assertRaises(ValueError, msg=body):
                self.load(body, {})

    def test_selection_rules(self):
        # id, name, school, aura, target, flags, duration index
        spells = [
            (1, "Poison Bolt", 4, 3, 6, 0, 1),        # hostile
            (2, "Self Boon", 1, 8, 1, 0, 1),          # friendly
            (3, "Cursed Self", 2, 3, 1, 0x04000000, 1),  # flagged as a debuff
            (4, "Frost Slow", 1, 33, 6, 0, 1),        # only a slow
            (5, "Class Dot", 1, 3, 6, 0, 1),          # player Magic without control
            (6, "Class Fear", 1, 7, 6, 0, 1),         # player Magic with control
            (7, "Test Curse", 2, 3, 6, 0, 1),         # junk name
            (8, "Blink Curse", 2, 3, 6, 0, 2),        # too short
            (8067, "Party Time!", 2, 3, 6, 0, 1),     # excluded by hand
        ]
        files = {
            "SpellName": ["ID,Name_lang"] + [f"{s[0]},{s[1]}" for s in spells],
            "SpellCategories": ["SpellID,DispelType,DifficultyID"] + [f"{s[0]},{s[2]},0" for s in spells],
            "SpellEffect": ["SpellID,EffectAura,ImplicitTarget_0,ImplicitTarget_1"]
                + [f"{s[0]},{s[3]},{s[4]},0" for s in spells],
            "SpellMisc": ["SpellID,Attributes_0,DurationIndex,DifficultyID"]
                + [f"{s[0]},{s[5]},{s[6]},0" for s in spells],
            "SpellDuration": ["ID,Duration", "1,10000", "2,1000"],
            "SkillLineAbility": ["Spell", "5", "6"],
            "ItemEffect": ["SpellID"],
        }
        with tempfile.TemporaryDirectory() as directory:
            for name, lines in files.items():
                (Path(directory) / f"{name}.csv").write_text("\n".join(lines) + "\n", encoding="utf-8")
            self.assertEqual(set(forever.select(Path(directory))), {1, 3, 6})


if __name__ == "__main__":
    unittest.main()
