"""Check model dimensions, door approaches and balcony positions on Wałowa."""
import json
import math
import re
import struct
import sys
import unittest
from pathlib import Path


ASSETS = Path(__file__).resolve().parents[1] / "v660"
SCRIPT = (ASSETS / "walowa_39.gd").read_text("utf-8-sig")
LOTS = {r[0]: r for r in json.loads((ASSETS / "blocks.json").read_bytes())}
TERRAIN = (ASSETS / "terrain.bin").read_bytes()
X, Z, W, _ = struct.unpack_from("<4i", TERRAIN)


def table(name):
    return json.loads(re.search("const " + name + r"=(\{[^}]+\})", SCRIPT)[1])


FACES = table("FACES")
DOORS = table("DOORS")
BALCONIES = table("BALCONIES")


def ground(a, b, x, depth):
    dx, dz = [(q-p)/math.dist(a, b) for p, q in zip(a, b)]
    ix = round(a[0]+x*dx-depth*dz) - X
    iz = round(a[1]+x*dz+depth*dx) - Z
    return struct.unpack_from("<f", TERRAIN, 16+12*(iz*W+ix))[0]


def centre(key,index):
    axis=FACES[key][4][index]
    return axis+.537 if key=="D7A6" and index==0 else axis

def audit(lines):
    elevations = set()
    approaches = set()
    for line in lines:
        if line.startswith("TW660 walowa39 "):
            key, ax, az, bx, bz, eave, axes, doors, balconies = json.loads(line.split(" ", 2)[2])
            a, b, _, y, xs = FACES[key]
            if (key in elevations or math.dist(a, [ax,az]) > .001 or math.dist(b, [bx,bz]) > .001
                    or abs(y-eave) > .001 or axes != xs or doors != DOORS[key] or balconies != BALCONIES[key]):
                raise ValueError(("changed facade", key))
            elevations.add(key)
        if not line.startswith("TW660 access path "):
            continue
        key, x, z, y, h, nx, nz, scans = json.loads(line.split(" ", 3)[3])
        if key not in FACES:
            continue
        a, b, _, _, axes = FACES[key]
        dx, dz = [(q-p)/math.dist(a, b) for p, q in zip(a, b)]
        for index in DOORS[key]:
            expected = (a[0]+dx*centre(key,index), a[1]+dz*centre(key,index))
            if math.dist((x, z), expected) > .02:
                continue
            if math.dist((nx, nz), (-dz, dx)) > .01 or not any(
                scan[0] is not None and abs(scan[0]-y+h*.5) < .20
                and scan[2] is not None and scan[2] < .10 for scan in scans
            ):
                raise ValueError(("bad approach", key, index))
            approaches.add((key,index))
    if elevations != set(FACES) or approaches != {(k,i) for k,indices in DOORS.items() for i in indices}:
        raise ValueError(("incomplete inspection", elevations, approaches))
    return {"fronts": len(elevations), "doors": len(approaches)}


class Walowa39(unittest.TestCase):
    def test_cosmetics_door_right_of_display(self):
        self.assertAlmostEqual(centre("D7A6",0),2.193)
        self.assertIn("const COSMETICS_OFFSET=.537",SCRIPT)
        self.assertGreater(.537-.903*.5,-.477+.981*.5)
        self.assertLess(.537+.903*.5,2.041*.5)
        self.assertGreater(.986-.691,.28)

    def test_incomplete(self):
        with self.assertRaises(ValueError):
            audit(["TW660 access totals [1,2,4]"])

    def test_survey(self):
        self.assertEqual(set(FACES), {"D7A6", "DB73"})
        for key, (a, b, datum, eave, _) in FACES.items():
            row = LOTS[key]
            self.assertEqual([a, b], row[1][:2])
            self.assertAlmostEqual(eave, row[2]+row[3])
            self.assertEqual(row[6], "horizon")
            self.assertAlmostEqual(datum, ground(a, b, math.dist(a,b)/2, 0), delta=.025)
            ring = row[1]
            area = sum(ring[i-1][0]*p[1]-ring[i-1][1]*p[0] for i,p in enumerate(ring))
            self.assertLess(area, 0, "wall frame must face Wałowa")
        self.assertEqual(FACES["DB73"][1], FACES["D7A6"][0])
        self.assertNotIn("CollisionShape3D", SCRIPT)

    def test_bays(self):
        self.assertEqual(DOORS, {"D7A6": [0,1,2], "DB73": [0,2,4]})
        self.assertEqual(BALCONIES, {"D7A6": [[1],[1]], "DB73": [[2],[1,3]]})
        for key, count in (("D7A6",4), ("DB73",5)):
            a,b,_,_,axes = FACES[key]
            self.assertEqual(len(axes), count)
            self.assertGreater(min(axes[0], math.dist(a,b)-axes[-1]), 1.3)
            for x1,x2 in zip(axes, axes[1:]):
                self.assertGreater(x2-x1, 2.95)
            for level in BALCONIES[key]:
                for index in level:
                    self.assertGreater(min(axes[index], math.dist(a,b)-axes[index]), 1.53)

    def test_access(self):
        for key, indices in DOORS.items():
            a,b,datum,_,axes = FACES[key]
            for i in indices:
                levels = [ground(a,b,centre(key,i),s) for s in (.13,.44,.84,1.21)]
                self.assertLess(max(levels)-min(levels), .115)
                head = (2.984 if i==1 else 3.481-.705) if key == "D7A6" else 3.326-.705
                rise = .162 if key == "DB73" and i == 2 else 0.
                if key=="D7A6" and i==0:
                    rise=.166
                    head=2.677
                self.assertGreater(datum+head-max(levels)-rise, 2.26)
                self.assertLess(abs(levels[1]+rise-levels[2]), .2)


if __name__ == "__main__":
    if len(sys.argv) == 2 and not sys.argv[1].startswith("-"):
        with Path(sys.argv[1]).open(encoding="utf-8-sig") as log:
            print(audit(log))
    else:
        unittest.main()
