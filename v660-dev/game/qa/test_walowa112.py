"""Cross-check street windows against measured terrain and actual bay lists."""
import json
import math
import re
import struct
import unittest
from pathlib import Path


ASSETS = Path(__file__).resolve().parents[1] / "v660"
SCRIPT = (ASSETS / "walowa_27.gd").read_text("utf-8-sig")
SHOPS = (ASSETS / "walowa_shops.gd").read_text("utf-8-sig")
RINGS = {row[0]: row[1] for row in json.loads((ASSETS / "blocks.json").read_bytes())}
TERRAIN = (ASSETS / "terrain.bin").read_bytes()
X, Z, W, _ = struct.unpack_from("<4i", TERRAIN)


def grade(key, i, x, depth=.27):
    a, b = RINGS[key][i - 1], RINGS[key][i]
    dx, dz = [(q - p) / math.dist(a, b) for p, q in zip(a, b)]
    col = round(a[0] + x * dx - depth * dz) - X
    row = round(a[1] + x * dz + depth * dx) - Z
    return struct.unpack_from("<f", TERRAIN, 16 + 12 * (row * W + col))[0]


class WalowaDetails(unittest.TestCase):
    def test_displays_and_clear_doors(self):
        layouts = [json.loads(row) for row in re.findall(r"for row in (\[\[.*\]\]):", SCRIPT)]
        self.assertEqual(len(layouts), 3)
        seen = []
        for layout, (key, i, default) in zip(layouts, [("DBAB", 1, None), ("D648", 0, 0), ("D648", 12, 1)]):
            edge = 0.
            for x, w, *kind, door in layout:
                self.assertGreater(x - w/2 - edge, .16)
                edge = x + w/2
                if door:
                    continue
                seen.append(kind[0] if kind else default)
                self.assertGreater(8.13 - grade(key, i, x) - .317, 2.2)
            self.assertLess(edge, math.dist(RINGS[key][i - 1], RINGS[key][i]))
        self.assertEqual(seen, [2, 3, 3, 0, 0, 0, 1, 1, 1])
        self.assertEqual(re.findall(r"^  [0-3]:(\w+)\(", SHOPS, re.M),
                         ["grocery", "atelier", "cafe", "games"])
        self.assertNotIn("CollisionShape3D", SHOPS)
        self.assertNotIn("entrance_points", SHOPS)

    def test_basteja_sill_above_stepped_plinth(self):
        stations = json.loads(re.search(r"var rhythm=(\[[\d.,]+\]) if side", SCRIPT)[1])
        deduction = float(re.search(r"var h=8.94-grade\(x\)-([.\d]+)", SCRIPT)[1])
        start, end = RINGS["D648"][:2]
        length = math.dist(start, end)
        count = math.ceil(length / .46)
        step = length / count
        for ix, station in enumerate(stations):
            if ix == 3:
                continue
            h = 8.94 - grade("D648", 1, station) - deduction
            self.assertGreater(h - .14, .7)
            sill_bottom = 8.81 - h + .07 - .088 - .141/2
            for k in range(count):
                x = step * (k + .5)
                if abs(x - station) < (1.163 + .504 + step) / 2:
                    self.assertGreater(sill_bottom, grade("D648", 1, x) + .489 + .054/2)


if __name__ == "__main__":
    unittest.main()
