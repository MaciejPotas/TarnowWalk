import unittest

from targeted import check_shelters


class ShelterTests(unittest.TestCase):
    def setUp(self):
        self.canopy=dict(posts=14,spans=12,roofs=6,clearance=[2.6]*6)
        self.gate=dict(gate_posts=4,open_bays=3,parking_back_wall=True)

    def test_shelters(self):
        self.assertEqual(check_shelters(self.canopy,self.gate)["gate"]["posts"],4)

    def test_partial_or_failed_measurement(self):
        for field,value in (("posts",13),("spans",11),("roofs",5),("clearance",[2.7]*5),
                            ("clearance",[2.6]*5+[float("nan")]),("clearance",[2.]*6)):
            with self.subTest(field=field,value=value),self.assertRaises(ValueError):
                check_shelters({**self.canopy,field:value},self.gate)
        for field,value in (("gate_posts",3),("open_bays",2),("parking_back_wall",False)):
            with self.subTest(field=field),self.assertRaises(ValueError):
                check_shelters(self.canopy,{**self.gate,field:value})
