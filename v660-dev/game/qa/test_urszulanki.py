import json
import math
import unittest
from pathlib import Path

ASSETS=Path(__file__).resolve().parents[1]/"v660"


def check_stairs(rows):
    if [r[0] for r in rows] != [5.89,8.927,10.25,11.548,14.61]:
        raise ValueError("Missing or repeated lane")
    for axis,track in rows:
        if [r[0] for r in track]!=list(range(14,-4,-1)):
            raise ValueError("Missing stair station")
        for i,y,normal in track:
            if not (math.isfinite(y) and .88<normal<=1.001):
                raise ValueError(("Missing floor",axis,i))
            if i<=0 and abs(y+3.69)>.01:
                raise ValueError(("Wrong landing",axis,i,y))
        for a,b in zip(track,track[1:]):
            if not -.05<=b[1]-a[1]<=.18:
                raise ValueError(("Excessive step",axis,b[0],b[1]-a[1]))
    return dict(lanes=len(rows),samples=sum(len(t) for _,t in rows),
                highest_step=max(b[1]-a[1] for _,t in rows for a,b in zip(t,t[1:])))


class ApproachTests(unittest.TestCase):
    def test_survey(self):
        samples=[[x,[[j,-3.69-.142*max(j,0),1.] for j in range(14,-4,-1)]]
                 for x in [5.89,8.927,10.25,11.548,14.61]]
        self.assertEqual(check_stairs(samples)["samples"],90)
        with self.assertRaises(ValueError):
            check_stairs(samples[:-1])
        for i,datum in [(0,[14,-7.2,1.]),(6,[8,-99.,0.]),(17,[-3,-3.6,1.])]:
            rows=json.loads(json.dumps(samples))
            rows[1][1][i]=datum
            with self.assertRaises(ValueError):
                check_stairs(rows)

    def test_surveyed_party_wall_and_cameras(self):
        ring={row[0]:row[1] for row in json.loads((ASSETS/"parcels.json").read_bytes())}
        self.assertEqual(ring["11F6"][2],ring["11FA"][4])
        self.assertEqual(ring["11FA"][2:4],[[-116.74,174.6],[-105.87,206.38]])
        cameras=json.loads((ASSETS/"street_cameras.json").read_bytes())["11F6"]
        self.assertEqual(set(cameras),set("01234"))
        self.assertLess(cameras["0"][0],-111.)
        self.assertGreater(cameras["4"][1],225.)
        self.assertEqual(len({tuple(c[:2]) for c in cameras.values()}),5)
