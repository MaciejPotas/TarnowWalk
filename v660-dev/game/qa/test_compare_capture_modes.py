import unittest
from compare_capture_modes import compare_records


class ComparisonTests(unittest.TestCase):
    def test_rounding_and_body_order_stay_visible(self):
        base={"A":{"verified_bodies":{"a":1},"wall_offset_m":[.1]}}
        other={"A":{"verified_bodies":{"b":1},"wall_offset_m":[.10002]}}
        report=compare_records(base,other)
        self.assertAlmostEqual(report["max_offset_delta_m"],.00002)
        self.assertEqual(report["diagnostic_differences"]["verified_bodies"],["A"])

    def test_regression_fails(self):
        for field,a,b in [("wall_offset_m",[0],[.01]), ("wall_offset_m",[None],[0]),
                          ("verified_bodies",{"a":1},{}), ("unverified_edges",[],[1]),
                          ("direct_contacts",4,3),("issues",[],["missing"])]:
            with self.subTest(field=field),self.assertRaises(ValueError):
                compare_records({"a":{field:a}},{"a":{field:b}})
