"""Small synthetic inventory. No captures or previous builds required."""
import unittest
from edge_crosscheck import REPORTS, check


class EdgeCrosscheck(unittest.TestCase):
    def setUp(self):
        r = self.reports = {k: dict(tag="W660C1", pck="a"*64) for k in REPORTS}
        ids = [("D7D1", i) for i in (4, 5, 6)] + [("T", i) for i in (1, 4, 5, 7)]
        ids += [("S", 0), ("A", 0), ("M", 0)]
        walls = [dict(id=k, edge=i, reason="test") for k, i in ids]
        pairs = [[[1, 1, "wall"], [1, 1, "wall"]] for _ in range(3)]
        r["edges"].update(total=10, edges=[dict(w, measurements=pairs) for w in walls])
        r["context"].update(raw_count=10, counts=dict(inspect_wall=10), groups=dict(inspect_wall=walls))
        r["aliases"].update(raw_count=10, sites=dict(A=dict(profiles=[1], canonical_contacts=1, osm_edges=[0])))
        direction = dict(stations=[dict(actual_m=1)]*3)
        r["mapped"].update(raw_count=10, profiles=[dict(source="M", edge=0, directions=[direction]*2)])
        r["shop"].update(id="S", edge=0, stations=[dict(station=i, front_m=1, rear_m=1) for i in (1, 2, 3)])
        r["tower"].update(id="T", raw_edges=[1, 4, 5, 7],
                          edge_1=dict(max_radius_in_plan_m=1, minimum_drum_apothem_m=2),
                          edge_7=dict(owner="wall", contacts=[dict(fraction=i/4, hit_m=1)
                                                              for i in (1, 1, 2, 2, 3, 3)]))
        r["drum"].update(samples=[dict(edge=e, fraction=i/4, contact_m=1)
                                  for e in (4, 5) for i in (1, 2, 3)])
        hall = {str(i): dict(casts=57) for i in (4, 5, 6)}
        r["evidence-yard"].update(approach=dict(tertil=dict(hall=hall, junction=dict(count=18))))

    def test_inventory(self):
        result = check("W660C1", self.reports)
        self.assertEqual(len(result["edges"]), 10)
        self.assertEqual(result["wall_sources"]["hall"], 3)

    def test_mixed_versions(self):
        for name, field in (("shop", "pck"), ("evidence-yard", "tag")):
            report = self.reports[name]
            old, report[field] = report[field], "b"*64
            self.assertRaises(ValueError, check, "W660C1", self.reports)
            report[field] = old

    def test_duplicate(self):
        rows = self.reports["edges"]["edges"]
        rows[0] = rows[1]
        self.assertRaises(ValueError, check, "W660C1", self.reports)

    def test_missing_contact(self):
        self.reports["drum"]["samples"].pop()
        self.assertRaises(ValueError, check, "W660C1", self.reports)

    def test_changed_contact(self):
        self.reports["shop"]["stations"][1]["front_m"] = 0.25
        self.assertRaises(ValueError, check, "W660C1", self.reports)

    def test_unmatched_wall(self):
        self.reports["aliases"]["sites"].clear()
        self.assertRaises(ValueError, check, "W660C1", self.reports)


if __name__ == "__main__":
    unittest.main()
