"""One GPU session can supply the seventeen existing photographic reviews."""
from contextlib import redirect_stdout
import io
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

from capture_districts import groups, partition, series


class Sessions(unittest.TestCase):
    def test_schedule(self):
        plan = list(groups("DEMO"))
        self.assertEqual(len(plan), 17)
        self.assertEqual(sum(p[3] for p in plan), 1)
        with tempfile.TemporaryDirectory(dir=Path(__file__).resolve().parents[2]) as tmp, patch("capture_districts.qa", Path(tmp)), \
                patch("capture_districts.capture") as capture, patch("capture_districts.partition"):
            series(Path(tmp), "DEMO", "hash")
            self.assertEqual(capture.call_count, 2)
            args = capture.call_args_list[0].args[-1]
            self.assertIn("--crosscheck", args)
            self.assertEqual(len(set(args.split("--only=")[1].split(","))), 985)
            self.assertEqual(capture.call_args_list[1].args[-1], "--all-places")

    def setUp(self):
        tmp = tempfile.TemporaryDirectory(dir=Path(__file__).resolve().parents[2])
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.src = self.root / "all"
        (self.src / "views").mkdir(parents=True)
        (self.src / "engine.log").write_bytes(b"engine")
        (self.src / "pck.sha256").write_text("abc")
        self.stream = self.src / "view-0000.jsonl"
        self.plan = [("one", ["abc"], 772, False), ("two", ["abc-2"], 0, True)]
        self.groups = []
        for label, ids, _, cross in self.plan:
            keys = ["views/" + ids[0] + "-" + side for side in "front left right detail control".split()]
            if cross:
                keys.extend(f"proof-f{i}" for i in range(91))
            lines = []
            for name in keys:
                (self.src / (name + ".jpg")).write_bytes(name.encode())
                lines.append(json.dumps(dict(id=name, profile=2, quality=2, fullscreen=3,
                                             renderer="forward_plus", size=[1920,1080])) + "\n")
            self.groups.append("".join(lines).encode())
        self.stream.write_bytes(b"".join(self.groups))

    def test_partition_and_resume(self):
        name = "views/abc-front.jpg"
        (self.root / "one/views").mkdir(parents=True)
        (self.src / name).rename(self.root / "one" / name)
        with redirect_stdout(io.StringIO()):
            for _ in range(2):
                partition(self.src, "abc", self.plan)
        for i, (label, _, offset, _) in enumerate(self.plan):
            out = self.root / label
            self.assertEqual((out / f"view-{offset:04}.jsonl").read_bytes(), self.groups[i])
            self.assertEqual((out / "pck.sha256").read_text(), "abc")
            self.assertEqual(len(list(out.rglob("*.jpg"))), [5,96][i])

    def test_reject_foreign_package_duplicate_incomplete_and_wrong_profile(self):
        with self.assertRaises(ValueError):
            partition(self.src, "xyz", self.plan)
        raw = self.stream.read_bytes()
        for bad in (raw + self.groups[0], self.groups[0], self.groups[1],
                    raw.replace(b'"profile": 2', b'"profile": 1', 1)):
            self.stream.write_bytes(bad)
            with self.assertRaises(ValueError):
                partition(self.src, "abc", self.plan)
            self.assertFalse((self.root / "one").exists())
