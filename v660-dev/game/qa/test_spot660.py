import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
import spot660

class SpotTest(unittest.TestCase):
    def test_outside_and_existing_folder(self):
        with tempfile.TemporaryDirectory() as tmp, patch.object(spot660,'WORK',Path(tmp)):
            with self.assertRaises(ValueError):spot660.prepare(Path(tmp)/'..'/'outside')
            with self.assertRaises(ValueError):spot660.prepare(Path(tmp)/'W660C999')
            seen=Path(tmp)/'existing'
            seen.mkdir()
            with self.assertRaises(FileExistsError):spot660.prepare(seen)

    def test_qa_boot_uses_copy(self):
        with tempfile.TemporaryDirectory() as tmp, patch.object(spot660,'WORK',Path(tmp)/'qa'),patch.object(spot660,'GAME',Path(tmp)/'game'):
            root=spot660.GAME
            for sub in ('qa','k63','citylife','v660'):(root/sub).mkdir(parents=True)
            for name in ('build660.py','DIAGNOSTYKA.txt','Diagnostyka.cmd','qa/diag_geometry.cjs','qa/diag_metrics.cjs','v660/boot.gd'):
                (root/name).write_bytes(b'original')
            (root/'qa/spot660.gd').write_bytes(b'local')
            def inspect(cmd,check):
                self.assertTrue(check)
                self.assertEqual((Path(cmd[2]).parent/'v660/boot.gd').read_bytes(),b'local')
                self.assertEqual((root/'v660/boot.gd').read_bytes(),b'original')
            with patch.object(spot660.subprocess,'run',side_effect=inspect) as call:
                spot660.prepare(spot660.WORK/'test')
                call.assert_called_once()

    def test_reject_incomplete_or_full_run(self):
        with tempfile.TemporaryDirectory() as tmp:
            d=Path(tmp)
            (d/'isolation.json').write_text(json.dumps(dict(preview=True,exit=0,foreground_samples=10,
                 secondary_verified=True,no_activate=True,hidden_samples=1,game_focused=False)))
            for log in ('TW_BOOT ready_ms=78420','TW_SPOT shot twL02-hip 10389','SCRIPT ERROR: bad'):
                (d/'preview-corner.log').write_text(log)
                with self.assertRaises(ValueError):spot660.verify(d,'corner')
            (d/'isolation.json').write_text('{}')
            with self.assertRaisesRegex(ValueError,'window'):spot660.verify(d,'corner')
