"""Offline asset-tool tests: no credentials or remote writes."""
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import assets


class AssetTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.cache = Path(self.tmp.name) / "cache"
        self.data = b"wildhaven-test"
        self.a = {"asset_id": "TEST", "version": "v1.0", "category": "concept", "tags": ["characters"], "drive_file_id": "fileid", "drive_url": "https://drive.google.com/file/d/fileid/view", "remote_path": "Concept/v1.0/file.bin", "local_path": "Concept/v1.0/file.bin", "size_bytes": len(self.data), "sha256": hashlib.sha256(self.data).hexdigest(), "runtime_allowed": False, "rights": "test"}
        self.doc = {"schema_version": 1, "storage": {"provider": "google_drive", "root_folder_id": "rootid"}, "assets": [self.a]}

    def tearDown(self):
        self.tmp.cleanup()

    def registry(self, doc):
        p = Path(self.tmp.name) / "registry.json"
        p.write_text(json.dumps(doc), encoding="utf-8")
        return assets.load_registry(p)

    def test_real_registry(self):
        self.assertGreaterEqual(len(assets.load_registry()["assets"]), 6)

    def test_descriptive_version_directory(self):
        self.a["remote_path"] = "Concept/v1.0-review/file.bin"
        self.a["local_path"] = "Concept/v1.0-review/file.bin"
        self.assertEqual(self.registry(self.doc)["assets"], [self.a])

    def test_version_prefix_is_not_an_exact_version(self):
        self.a["remote_path"] = "Concept/v1.00-review/file.bin"
        with self.assertRaises(ValueError):
            self.registry(self.doc)

    def test_version_in_filename_is_not_a_versioned_directory(self):
        self.a["remote_path"] = "Concept/file-v1.0.bin"
        with self.assertRaises(ValueError):
            self.registry(self.doc)

    def test_private_dated_review_folder(self):
        self.a["asset_id"] = "ANFA_P03_TEST"
        self.a["immutable_review_folder"] = "P03-test-20261211"
        self.a["remote_path"] = "01 - Character Assets/Anfa/P03-test-20261211/file.bin"
        self.a["local_path"] = self.a["remote_path"]
        self.assertEqual(self.registry(self.doc)["assets"], [self.a])
        self.a["runtime_allowed"] = True
        with self.assertRaises(ValueError):
            self.registry(self.doc)
        self.a["runtime_allowed"] = False
        self.a["local_path"] = "01 - Character Assets/Anfa/P03-other-20261211/file.bin"
        with self.assertRaises(ValueError):
            self.registry(self.doc)

    def test_private_folder_does_not_override_unrelated_asset(self):
        self.a["immutable_review_folder"] = "P03-test-20261211"
        self.a["remote_path"] = "01 - Character Assets/Anfa/P03-test-20261211/file.bin"
        self.a["local_path"] = self.a["remote_path"]
        with self.assertRaises(ValueError):
            self.registry(self.doc)

    def test_registry_and_select(self):
        self.assertEqual(assets.choose(self.registry(self.doc), "characters"), [self.a])
        with self.assertRaises(ValueError):
            assets.choose(self.doc, "missing")

    def test_traversal(self):
        for p in ("../bad", "/absolute", "a/../b", "C:/bad", "a\\b"):
            with self.assertRaises(ValueError):
                assets.safe_rel(p)

    def test_duplicate(self):
        self.doc["assets"].append(self.a.copy())
        with self.assertRaises(ValueError):
            self.registry(self.doc)

    def test_pull_and_reuse(self):
        def fake(cmd, check):
            self.assertEqual(cmd[0:2], ["rclone", "copyto"])
            self.assertIn("--drive-root-folder-id", cmd)
            Path(cmd[3]).write_bytes(self.data)
            return subprocess.CompletedProcess(cmd, 0)
        with patch.object(assets.subprocess, "run", side_effect=fake) as run:
            self.assertEqual(assets.pull(self.doc, self.a, "wildhaven", self.cache), "downloaded and verified")
            self.assertEqual(assets.pull(self.doc, self.a, "wildhaven", self.cache), "already verified")
            self.assertEqual(run.call_count, 1)
        self.assertTrue(assets.matches(assets.local_file(self.a, self.cache), self.a))

    def test_bad_download_not_published(self):
        def fake(cmd, check):
            Path(cmd[3]).write_bytes(b"bad")
        with patch.object(assets.subprocess, "run", side_effect=fake):
            with self.assertRaises(ValueError):
                assets.pull(self.doc, self.a, "wildhaven", self.cache)
        self.assertFalse(assets.local_file(self.a, self.cache).exists())

    def test_local_change_not_overwritten(self):
        dst = assets.local_file(self.a, self.cache)
        dst.parent.mkdir(parents=True)
        dst.write_bytes(b"my edits")
        with patch.object(assets.subprocess, "run") as run:
            with self.assertRaises(ValueError):
                assets.pull(self.doc, self.a, "wildhaven", self.cache)
            run.assert_not_called()
        self.assertEqual(dst.read_bytes(), b"my edits")


if __name__ == "__main__":
    unittest.main()
