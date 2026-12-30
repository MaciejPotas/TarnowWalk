import contextlib
import hashlib
import io
import json
import os
import tempfile
import unittest
import zipfile
from pathlib import Path
from unittest.mock import patch

import retention660 as retention


class RetentionTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name).resolve()
        output = contextlib.redirect_stdout(io.StringIO())
        output.__enter__()
        self.addCleanup(output.__exit__, None, None, None)
        self.old = self.build(99)
        self.recent = [self.build(n) for n in (100, 101, 103)]

    def build(self, n, generic=False):
        tag = f"W660C{n}"
        d = self.root / "qa" / tag
        d.mkdir(parents=True)
        name = "TarnowWalk-6.6.0-dev-Windows-x64.zip" if generic else retention.archive_name(tag)
        archive = d / name
        payload = {"TarnowWalk.exe": b"exe", "TarnowWalk.pck": tag.encode(), "licenses/test": b"license",
                   "Diagnostyka.cmd": b"cmd", "DIAGNOSTYKA.txt": b"help",
                   "diag_geometry.cjs": b"geometry", "diag_metrics.cjs": b"metrics"}
        if n >= 101:
            payload.update({"engine660.py": b"engine", "render_queue660.py": b"queue", "preview660.py": b"preview"})
        with zipfile.ZipFile(archive, "x") as z:
            for k, data in payload.items():
                z.writestr(k, data)
                for sub in ("stage", "unpacked"):
                    path = d / sub / k
                    path.parent.mkdir(parents=True, exist_ok=True)
                    path.write_bytes(data)
        record = dict(revision=tag, archive=retention.digest(archive),
                      files={k: hashlib.sha256(v).hexdigest() for k, v in payload.items()})
        (d / "manifest.json").write_text(json.dumps(record))
        return d

    def test_versioned_windows_receipt(self):
        archive = retention.archive_path(self.old)
        retention.remember(self.old, archive)
        plan = retention.plan(self.old, retention.valid(self.old))
        self.assertEqual([key for key, _ in plan].count(archive.name), 1)
        self.assertEqual(plan[-1][0], archive.name)
        (self.old / retention.RECEIPT).write_text(json.dumps({archive.name: '0'*64}))
        self.assertEqual(retention.clean(self.root, True), 0)
        self.assertTrue(archive.exists())

    def test_numeric_order_preview_and_idempotence(self):
        d = self.old
        snap = d / "snapshot/game"
        snap.mkdir(parents=True)
        (snap / "generated").write_text("copy")
        retention.remember(d, d / "snapshot")
        other = [snap / "new", d / "unpacked/save", d / "report.html"]
        for p in other:
            p.write_text("user")
        amount = retention.clean(self.root)
        self.assertGreater(amount, 0)
        self.assertTrue(retention.archive_path(d))
        self.assertEqual(retention.clean(self.root, True), amount)
        self.assertFalse((snap / "generated").exists())
        self.assertFalse((d / "stage").exists())
        self.assertIsNone(retention.archive_path(d))
        self.assertTrue(all(p.exists() for p in other))
        self.assertTrue(all(retention.archive_path(p) for p in self.recent))
        self.assertEqual(retention.clean(self.root, True), 0)

    def test_incomplete_candidates_and_generic_archive(self):
        for name in ("W660C105", "devC105", "W660C105a"):
            d = self.root / "qa" / name
            d.mkdir()
            (d / "work").touch()
        self.build(104, generic=True)
        retention.after_build(self.root, "W660C104")
        self.assertIsNone(retention.archive_path(self.old))
        self.assertIsNone(retention.archive_path(self.recent[0]))
        self.assertEqual(len(list(self.root.glob("qa/*/work"))), 3)
        self.assertEqual(len(retention.candidates(self.root / "qa")), 3)

    def test_manual_changes_skip_entire_build(self):
        (self.old / "unpacked/TarnowWalk.pck").write_bytes(b"changed")
        self.assertEqual(retention.clean(self.root, True), 0)
        self.assertTrue((self.old / "stage/TarnowWalk.exe").exists())

    def test_no_deletion_without_three_verified_successors(self):
        retention.archive_path(self.recent[0]).write_bytes(b"broken")
        retention.after_build(self.root)
        self.assertTrue(retention.archive_path(self.old))

    def test_pin_busy_and_older_replay(self):
        self.assertEqual(retention.clean(self.root, True, self.old.name), 0)
        for marker in (".building", ".keep"):
            p = self.old / marker
            p.touch()
            self.assertEqual(retention.clean(self.root, True), 0)
            p.unlink()
        (self.recent[2] / ".building").touch()
        retention.after_build(self.root)
        self.assertTrue(retention.archive_path(self.old))

    def test_injected_path_rejected(self):
        p = self.old / "manually-created"
        p.touch()
        (self.old / "snapshot").mkdir()
        (self.old / retention.RECEIPT).write_text(json.dumps({"snapshot/../manually-created": retention.digest(p)}))
        self.assertEqual(retention.clean(self.root, True), 0)
        self.assertTrue(p.exists())

    def test_hardlink_blocks_cleanup(self):
        os.link(self.old / "stage/TarnowWalk.exe", self.root / "alias")
        self.assertEqual(retention.clean(self.root, True), 0)

    def test_preexisting_snapshot_and_modified_kit_survive(self):
        p = self.old / "snapshot/original"
        p.parent.mkdir()
        p.touch()
        kit = self.old / "rebuild-kit/game/test.py"
        kit.parent.mkdir(parents=True)
        kit.touch()
        retention.remember(self.old, self.old / "rebuild-kit")
        kit.write_text("work")
        self.assertEqual(retention.clean(self.root, True), 0)
        kit.write_bytes(b"")
        self.assertGreater(retention.clean(self.root, True), 0)
        self.assertTrue(p.exists())
        self.assertFalse(kit.exists())

    def test_concurrent_new_pin(self):
        original = retention.plan
        def race(d, data):
            result = original(d, data)
            (d / ".keep").touch()
            return result
        with patch.object(retention, "plan", race):
            retention.after_build(self.root)
        self.assertTrue(retention.archive_path(self.old))
        self.assertTrue((self.old / "stage/TarnowWalk.exe").exists())

    def test_interactive_confirmation_cannot_expand_preview(self):
        def confirm(prompt):
            self.build(104)
            return "USUN"
        with patch("builtins.input", return_value=""):
            self.assertEqual(retention.clean(self.root, ask=True), 0)
        with patch("builtins.input", confirm), self.assertRaises(ValueError):
            retention.clean(self.root, ask=True)
        self.assertTrue(retention.archive_path(self.old))
        self.assertTrue(retention.archive_path(self.recent[0]))

    def test_failed_checks_block_retirement(self):
        path = self.recent[-1] / "manifest.json"
        record = json.loads(path.read_bytes())
        record["checks"] = {"startup": False}
        path.write_text(json.dumps(record))
        retention.after_build(self.root)
        self.assertTrue(retention.archive_path(self.old))
