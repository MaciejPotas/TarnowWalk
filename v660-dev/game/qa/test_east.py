"""Recheck measured eastern facades and five walks over the hotel steps."""
import json
import math
from pathlib import Path
import unittest

ASSETS = Path(__file__).resolve().parents[1] / "v660"
EDGES = {"twKU1": [1], "twKU3": [1], "twKU5": [1, 2, 3],
         "twWR9": [1, 2, 3, 4, 5], "twWR10": [1]}


def plans(name):
    return {row[0]: row for row in json.loads((ASSETS / (name + ".json")).read_bytes())}


def check_east(log, samples):
    def record(prefix):
        line, = [s for s in log.splitlines() if s.startswith(prefix)]
        return json.loads(line[len(prefix):])
    fronts = record("TW660 Kupiecka ")
    walks = record("TW660 hotel traversal ")
    if set(fronts) != set(EDGES):
        raise ValueError("missing Kupiecka or Warynskiego building")
    survey, lots, views = map(plans, ["eastern", "parcels", "views"])
    total = 0
    for key, edges in EDGES.items():
        row = survey[key]
        if (row[1] != lots[key][1] or row[4] != lots[key][3] or
                row[4] != views[key][6] or row[5] != 3):
            raise ValueError(("changed footprint, height or storey count", key))
        point = samples[key]
        if point["issues"] or point["unverified_edges"] or not (
                point["direct_contacts"] == point["samples"] == point["ground"] == len(row[1])):
            raise ValueError(("eastern wall contact", key))
        if [entry[0] for entry in fronts[key]] != edges:
            raise ValueError(("lost edge", key))
        for edge, levels, measured in fronts[key]:
            expected = math.dist(row[1][edge], row[1][edge-1])
            if levels != 3 or not abs(measured - expected) < .001:
                raise ValueError(("wrong elevation", key, edge))
            total += 1
    if len(walks) != 5:
        raise ValueError("hotel traversal count")
    for run in walks:
        if not (run["air"] == 0 and abs(run["climb"] - 3.533) < .04 and
                abs(run["high"] + 12.0069) < .025 and abs(run["end_m"]) < .03 and
                abs(run["end_y"] + 13.252) < .025):
            raise ValueError(("lost hotel landing or street contact", run))
    return dict(fronts=total, hotel_paths=walks)


class TestEast(unittest.TestCase):
    def setUp(self):
        plan = plans("eastern")
        self.samples, self.fronts = {}, {}
        for key, edges in EDGES.items():
            points = plan[key][1]
            n = len(points)
            self.samples[key] = dict(direct_contacts=n, samples=n, ground=n, issues=[], unverified_edges=[])
            self.fronts[key] = [[i, 3, math.dist(points[i], points[i-1])] for i in edges]
        self.walks = [dict(high=-12.004, air=0, climb=3.533, end_m=0, end_y=-13.252) for _ in range(5)]

    def check(self):
        return check_east("TW660 Kupiecka " + json.dumps(self.fronts) +
                          "\nTW660 hotel traversal " + json.dumps(self.walks), self.samples)

    def test_all_elevations(self):
        self.assertEqual(self.check()["fronts"], 11)

    def test_missing_return(self):
        self.fronts["twKU5"].pop()
        with self.assertRaises(ValueError):
            self.check()

    def test_lost_entrance(self):
        self.samples["twWR9"]["direct_contacts"] -= 1
        with self.assertRaises(ValueError):
            self.check()

    def test_short_walk_or_missing_landing(self):
        for key, value in [("air", 1), ("high", -12.166), ("climb", 2.719), ("end_m", .4), ("end_y", -13.)]:
            with self.subTest(key=key):
                original = self.walks[3][key]
                self.walks[3][key] = value
                with self.assertRaises(ValueError):
                    self.check()
                self.walks[3][key] = original

    def test_fewer_paths(self):
        self.walks.pop()
        with self.assertRaises(ValueError):
            self.check()
