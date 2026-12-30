import contextlib
import io
import json
import tempfile
import unittest
import zipfile
from argparse import Namespace
from pathlib import Path
from unittest.mock import patch

import cleanup660 as clean


class CleanupTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()
        self.docs = self.root / "game/docs/v660"
        self.docs.mkdir(parents=True)
        self.qa = self.root / "qa"
        self.args = Namespace(keep=2, ask=True, packages=None)
        self.scores = self.docs / "visual_scores.csv"
        self.scores.write_text("etap,id,status\nRynekAR,B,PASS\n")
        for i, tag in enumerate(("AR", "AS", "AT", "AU")):
            label = "Rynek" + tag
            folder = self.qa / label
            views = folder / "views"
            views.mkdir(parents=True)
            sha = str(i) * 64
            (folder / "pck.sha256").write_text(sha)
            hashes = {}
            for key in ("A", "B", "C"):
                for angle in clean.VIEWS:
                    file = views / f"{key}-{angle}.jpg"
                    file.write_bytes((tag + file.name).encode())
                    hashes[file.name] = clean.digest(file)
            (self.docs / f"evidence-{label}.json").write_text(json.dumps(dict(pck=sha, captures=hashes)))
        (self.docs / "acceptance-RynekAR.json").write_text('{"buildings":[{"id":"C"}]}')
        (self.docs / "validation_results.json").write_text(json.dumps({
            "local_building_campaign": dict(tag="AT", pck="2"*64, groups={"RynekAT": {}})}))
        self.old = self.qa / "RynekAR/views"
        self.current = self.qa / "RynekAT/views"
        self.target = self.old / "A-front.jpg"

    def execute(self, answer="USUN"):
        with patch("builtins.input", return_value=answer), contextlib.redirect_stdout(io.StringIO()):
            clean.run(self.args, self.root)

    def test_preview_cancel_and_invalid_keep(self):
        self.args.ask = False
        self.execute()
        self.args.ask = True
        self.execute("")
        self.args.keep = 0
        with self.assertRaises(ValueError):
            self.execute()
        self.assertTrue(self.target.exists())
        self.assertFalse(list(self.old.parent.glob("archived*")))

    def test_preserve_pass_untracked_new_and_future(self):
        extra = self.old / "other-front.jpg"
        extra.write_bytes(b"manual")
        self.execute()
        self.execute()
        self.assertFalse(self.target.exists())
        self.assertTrue(extra.exists())
        self.assertEqual(len(list(self.old.glob("*.jpg"))), 11)
        for tag in ("AS", "AT", "AU"):
            self.assertEqual(len(list((self.qa / ("Rynek" + tag) / "views").glob("*.jpg"))), 15)
        marker, = self.old.parent.glob("archived-retests*.txt")
        self.assertEqual(marker.read_text().count("newer RynekAT"), 5)

    def test_missing_replacement(self):
        (self.current / "A-control.jpg").unlink()
        self.execute()
        self.assertTrue(self.target.exists())

    def test_modified_frame_protects_set(self):
        (self.old / "A-left.jpg").write_bytes(b"modified")
        self.execute()
        self.assertTrue(self.target.exists())

    def test_modified_while_waiting(self):
        def change(_):
            (self.current / "A-left.jpg").write_bytes(b"modified")
            return "USUN"
        with patch("builtins.input", side_effect=change), contextlib.redirect_stdout(io.StringIO()):
            with self.assertRaises(ValueError):
                clean.run(self.args, self.root)
        self.assertTrue(self.target.exists())

    def test_link_protected(self):
        (self.root / "copy.jpg").hardlink_to(self.target)
        with self.assertRaises(ValueError):
            self.execute()
        self.assertTrue(self.target.exists())

    def test_zip_order_and_corrupt_download(self):
        self.args.packages = self.root
        paths = []
        for number in ("02", "09", "100"):
            path = self.root / f"TarnowWalk-6.6.0-dev-W660C{number}-Windows-x64.zip"
            with zipfile.ZipFile(path, "w") as archive:
                archive.writestr("TarnowWalk.exe", b"exe")
                archive.writestr("TarnowWalk.pck", b"pck")
            paths.append(path)
        sources = self.root / "TarnowWalk-6.6.0-dev-W660C01-Sources.zip"
        sources.write_bytes(b"source")
        corrupt = self.root / "TarnowWalk-6.6.0-dev-W660C101-Windows-x64.zip"
        corrupt.write_bytes(b"partial")
        with self.assertRaises(zipfile.BadZipFile):
            self.execute()
        self.assertTrue(all(path.exists() for path in paths))
        corrupt.unlink()
        self.execute()
        self.assertFalse(paths[0].exists())
        self.assertTrue(all(path.exists() for path in paths[1:] + [sources, self.target]))

    def test_standalone_scans_only_its_directory(self):
        self.assertEqual(clean.default_packages(self.root),self.root)
        self.assertEqual(clean.default_packages(Path(self.root.anchor)),Path(self.root.anchor))
        here=self.root/"game/qa"
        self.assertEqual(clean.default_packages(here),here)
        (here.parent/"build660.py").touch()
        self.assertIsNone(clean.default_packages(here))


if __name__ == "__main__":
    unittest.main()
