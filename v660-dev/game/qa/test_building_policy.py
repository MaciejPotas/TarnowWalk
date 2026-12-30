import unittest
from unittest.mock import patch

import acceptance
import building_policy as policy
from progress import refresh_geometry


class BuildingPolicyTest(unittest.TestCase):
    def test_inventory_geometry_keeps_identity_and_old_review(self):
        row=dict(id="A",physical_id="site",accepted_pck="prior",height_m="7.5",
                 floors="2",footprint_xz="[[0,0],[4,0],[4,3]]")
        ring=[[0,0],[4,0],[4,3]]
        plan=[["A",ring,0,9,10.3,3,"PLAN","",[],"abc","church","plan"]]
        lots={"A":["A",ring,"node",10.3]}
        self.assertEqual(refresh_geometry([row],plan,lots),{"A"})
        self.assertEqual((row["height_m"],row["floors"],row["physical_id"],row["accepted_pck"]),
                         (10.3,3,"site","prior"))
        self.assertEqual(refresh_geometry([row],plan,lots),set())
        lots["A"][3]=20
        with self.assertRaises(ValueError):
            refresh_geometry([row],plan,lots)

    def setUp(self):
        self.arch=dict(architecture="70", architecture_gate="APPROXIMATE", reference_urls="plan",
                       evidence="plan and five renders", photo_search="missing street image",
                       footprint="rectangular", height="6m", roof="gable", context="service yard")
        self.visual=dict(visual="70", reason="front and two returns")
        self.technical=dict(decision="PASS")
        self.sample=dict(samples=4, ground=4, direct_contacts=4, issues=[], materials=[], unverified_edges=[])
        self.note=dict(approximate=True, context_reviewed=True, reason="reviewed courtyard")

    def accept(self, key="twPR5", **kwargs):
        return acceptance.accepted(key,self.arch,self.visual,self.technical,self.sample,
                                   {key:self.note},**kwargs)

    def test_inventory_and_aliases(self):
        self.assertEqual(len(policy.rules()),985)
        self.assertEqual(policy.limit("D825"),policy.limit("osm-213811574"))
        self.assertEqual(policy.limit("D825"),80)
        self.assertEqual(policy.limit("D7D1"),85)
        self.assertEqual(policy.limit("twB24a"),85)
        self.assertEqual(policy.limit("twL05"),80)
        self.assertEqual(policy.limit("osm-1034601500"),70)
        for shop in ["osm-942539756","osm-229322837"]:
            self.assertEqual(policy.limit(shop),75)
        self.assertEqual(policy.classify("unknown",[""]),75)
        with self.assertRaises(KeyError):
            policy.limit("missing")

    def test_equal_limit_and_either_score_too_low(self):
        self.arch.update(architecture_gate="PASS")
        self.note=dict(individual_facade=True,landmarks=True,reason="verified")
        for n in (70,75,80,85):
            with patch("building_policy.limit",return_value=n):
                self.arch["architecture"]=self.visual["visual"]=str(n)
                self.assertTrue(self.accept())
                for row,column in [(self.arch,"architecture"),(self.visual,"visual")]:
                    with patch.dict(row,{column:str(n-1)}),self.assertRaises(ValueError):
                        self.accept()

    def test_approximation_requires_evidence_and_unmodified_technical_gates(self):
        self.assertTrue(self.accept())
        for field in ("reference_urls","evidence","photo_search","height","roof","footprint","context"):
            with patch.dict(self.arch,{field:" "}),self.assertRaises(ValueError):
                self.accept()
        for row,field,value in ((self.sample,"ground",3),(self.sample,"direct_contacts",3),
                                (self.sample,"unverified_edges",[1]),(self.technical,"decision","PENDING"),
                                (self.note,"approximate",False),(self.note,"context_reviewed",False)):
            with patch.dict(row,{field:value}),self.assertRaises(ValueError):
                self.accept()

    def test_no_approximate_landmark_or_legacy_acceptance(self):
        self.arch["architecture"]=self.visual["visual"]="99"
        for n in (75,80,85):
            with patch("building_policy.limit",return_value=n),self.assertRaises(ValueError):
                self.accept()
        with self.assertRaises(ValueError):
            self.accept(legacy=True)

    def test_score_summary_and_missing_marks(self):
        scores=dict(architecture={"D7D1":84,"twPR5":70,"D825":80},
                    visual={"D7D1":98,"twPR5":70})
        self.assertEqual(policy.qualified(scores["architecture"],scores),["twPR5"])
        self.assertEqual(policy.summary(scores["architecture"])["below"],{"D7D1":84})
