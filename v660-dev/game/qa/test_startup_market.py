"""Separate a missing gesture sample from a failed or incompatible survey."""
import hashlib
import json
from pathlib import Path
import tempfile
import unittest

import test_burek
from historic_check import startup_market


class StartupEvidence(unittest.TestCase):
    def setUp(self):
        temp=tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        root=Path(temp.name)/'C119'/'unpacked'
        self.folder=root/'captures'
        self.folder.mkdir(parents=True)
        files={}
        for name in ('TarnowWalk.exe','TarnowWalk.pck'):
            (root/name).write_bytes(name.encode())
            files[name]=hashlib.sha256(name.encode()).hexdigest()
        (root.parent/'manifest.json').write_text(json.dumps(dict(revision='C119',files=files)))
        self.survey=('TW660 Burek customers '+json.dumps(test_burek.MarketVisitorTests().layout())+
                     '\nTW_MARKET grounding failures 0\nTW_MARKET colored 12\nTW_MARKET counters [8,6,3,200]\n')
        for d in (root,self.folder):
            (d/'historic.log').write_bytes(self.survey.encode())
        self.start=self.survey+'TW660 Burek animated 12\nTW_START END 75 failures []\n'
        self.menu=root/'menu.log'
        self.menu.write_bytes(self.start.encode())

    def test_only_missing_sample(self):
        result=startup_market(self.folder,self.survey)
        self.assertEqual(result['animated'],12)
        self.assertFalse(result['survey_animation_sample'])
        with self.assertRaises(ValueError):
            startup_market(self.folder,self.survey+'TW660 Burek animated 11\n')

    def test_reject_incomplete_or_different_scene(self):
        for log in (self.start.replace('animated 12','animated 11'),self.start.replace('75','74'),
                    self.start.replace('200]','199]'),self.start+'ERROR: test',self.survey):
            self.menu.write_bytes(log.encode())
            with self.assertRaises(ValueError):
                startup_market(self.folder,self.survey)

    def test_reject_changed_binary_and_log(self):
        for name in ('TarnowWalk.exe','TarnowWalk.pck','historic.log'):
            path=self.folder.parent/name
            original=path.read_bytes()
            path.write_bytes(b'changed')
            with self.assertRaises(ValueError):
                startup_market(self.folder,self.survey)
            path.write_bytes(original)
