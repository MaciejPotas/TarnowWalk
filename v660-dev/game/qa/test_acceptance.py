import hashlib
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

import acceptance


class TestAcceptance(unittest.TestCase):
    def setUp(self):
        self.a = dict(architecture_gate="PASS",architecture="80",
                      reference_urls="fixture",evidence="profile and gate")
        self.v = dict(visual="80",reason="five real views")
        self.t = dict(decision="PASS")
        self.s = dict(samples=10,ground=10,direct_contacts=10,
                      issues=[],unverified_edges=[],materials=[])
        self.d = dict(lot=dict(individual_facade=True,landmarks=True,reason="asymmetric gate"))

    def evaluate(self):
        with patch("building_policy.limit", return_value=80):
            return acceptance.accepted("lot",self.a,self.v,self.t,self.s,self.d)

    def test_decision_is_mandatory(self):
        self.assertTrue(self.evaluate())
        self.d.clear()
        self.assertFalse(self.evaluate())

    def test_independent_failures(self):
        for target,key,value in (
            (self.a,"architecture","79"),(self.v,"visual","79"),
            (self.a,"architecture_gate","FAIL"),(self.a,"reference_urls"," "),
            (self.a,"evidence",""),(self.t,"decision","FAIL"),
            (self.t,"decision","PENDING"),(self.s,"direct_contacts",9),
            (self.s,"ground",8),(self.s,"unverified_edges",[0]),
            (self.s,"issues",["bad roof"]),(self.s,"materials",["missing texture"]),
            (self.d["lot"],"individual_facade",False),(self.d["lot"],"landmarks",False),
            (self.d["lot"],"reason","")):
            with self.subTest(key=key,value=value), patch.dict(target,{key:value}):
                with self.assertRaises(ValueError):
                    self.evaluate()

    def test_hash_and_review_binding(self):
        with tempfile.TemporaryDirectory() as tmp, patch.object(acceptance,"docs",Path(tmp)):
            files={}
            for category in ("architecture","visual","technical"):
                f=Path(tmp)/(category+"-test.csv")
                f.write_bytes(category.encode())
                files[category]=hashlib.sha256(f.read_bytes()).hexdigest()
            path=Path(tmp)/"acceptance-test.json"
            path.write_text(json.dumps(dict(batch="test",pck="package1",reviews=files,
                                            buildings=[dict(id="lot",**self.d["lot"])])))
            self.assertIn("lot",acceptance.decisions("test","package1"))
            with self.assertRaises(ValueError):
                acceptance.decisions("test","package2")
            f.write_bytes(b"modified")
            with self.assertRaises(ValueError):
                acceptance.decisions("test","package1")


if __name__ == "__main__":
    unittest.main()
