"""Cross-check D719 portico dimensions against the parcel and C111 height survey."""
import ast
import json
import math
from pathlib import Path
import re
import unittest

GAME = Path(__file__).resolve().parents[1]
MODEL = (GAME/"v660/cathedral_porch.gd").read_text("utf-8-sig")
SOURCE = (GAME/"v660/landmarks.gd").read_text("utf-8-sig")


def json_file(path):
    return json.loads((GAME/path).read_bytes())


def midpoint(a,b):
    return tuple((x+y)/2 for x,y in zip(a,b))


def anchor(name):
    value = re.search(r"^const "+name+r"=Vector3(\(.+?\))$",MODEL,re.M)
    x,_,z = ast.literal_eval(value[1])
    return x,z


def steps():
    return ast.literal_eval(re.search(r"^const STEPS=(.+)$",MODEL,re.M)[1])


class Cathedral(unittest.TestCase):
    def setUp(self):
        self.p = next(row[1] for row in json_file("v660/parcels.json") if row[0]=="D719")

    def test_return_and_square_have_distinct_anchors(self):
        self.assertLess(math.dist(anchor("SOUTH"),midpoint(*self.p[86:88])),.002)
        self.assertLess(math.dist(anchor("RECESS"),midpoint(*self.p[81:83])),.002)
        self.assertLess(MODEL.index("align(SOUTH,"),MODEL.index(" shrine()"))
        self.assertLess(MODEL.index(" shrine()"),MODEL.index("align(RECESS,"))
        self.assertLess(MODEL.index("align(RECESS,"),MODEL.index(" portal()"))

    def test_door_faces_survey_axis(self):
        x,z = anchor("RECESS")
        a,b = ast.literal_eval(re.search(r"align\(RECESS,atan2(\(.+?\))\)",MODEL)[1])
        yaw = math.atan2(a,b)
        direction = math.sin(yaw),math.cos(yaw)
        self.assertLess(math.dist([x+direction[0],z+direction[1]],midpoint(self.p[80],self.p[83])),.01)
        eye = json_file("docs/v660/cathedral111.json")["metrics"]["proposed_eye"]
        self.assertLess(math.dist((eye[0],eye[2]),(x+9.5*direction[0],z+9.5*direction[1])),.002)

    def test_three_matching_colliders(self):
        rows = steps()
        self.assertEqual(len(rows),3)
        self.assertEqual(rows[0][0],0.)
        for left,right in zip(rows,rows[1:]):
            self.assertEqual(left[1],right[0])
            self.assertAlmostEqual(left[2]-right[2],.15)
            self.assertGreater(right[3],left[3])
            self.assertGreaterEqual(right[1]-right[0],.35)
        self.assertIn('solid(0.,top-.33,(row[0]+row[1])*.5,row[3],.66,length,stone,"D719_EastStep"',MODEL)
        self.assertIn("h.d.barrier(h.base+h.frame*Vector3(x,y,z),Vector3(w,height,depth))",MODEL)

    def test_bottom_step_meets_pavement(self):
        rows = json_file("docs/v660/cathedral111.json")["samples"]
        last = steps()[-1]
        delta = [last[2]-(r[2][1]-1.63) for r in rows if 2.5<=r[0]<=3.]
        self.assertEqual(len(delta),6)
        self.assertTrue(all(.09<rise<.18 for rise in delta))

    def test_south_no_longer_owns_door_or_steps(self):
        shrine = MODEL.split("func shrine():")[1].split("func portal():")[0]
        self.assertIn("statue(",shrine)
        self.assertNotIn("STEPS",shrine)
        self.assertNotIn("leaf=",shrine)
        self.assertIn("if ix<4:aisle_window(",SOURCE)
        self.assertNotIn("tread=.106-.15*i",SOURCE)

    def test_end_gable_follows_short_east_edge(self):
        gable = SOURCE.split("func east_gable():")[1].split("func crown():")[0]
        ends = [ast.literal_eval(raw) for raw in re.findall(r"var [pq]=Vector3(\(.+\))",gable)]
        self.assertEqual([[x,z] for x,_,z in ends],[self.p[76],self.p[75]])
        self.assertIn("for j in 10:",gable)
        self.assertIn("var y=10.578+.483*j",gable)
        self.assertGreater(ends[0][2],ends[1][2])

    def test_registers_and_fan_fit_round_opening(self):
        relief = (GAME/"v660/cathedral_relief.gd").read_text("utf-8-sig")
        self.assertIn("for row in 6:",relief)
        self.assertIn("for i in range(-8,9):",relief)
        for i in range(-8,9):
            x=.955*math.sin(i*.084)
            y=3.032-.973*math.cos(i*.084)
            self.assertLess(y+.12,2.226+math.sqrt(.864**2-x*x))
        self.assertIn("14 IV 1972",MODEL)
        self.assertIn("SANKTUARIUM MATKI BOŻEJ BOLESNEJ",MODEL)

    def test_pointed_blind_recess(self):
        self.assertIn("blind(u,5.744,1.144,.236)",MODEL)
        self.assertIn("blind(0.,6.099,1.191,.401)",MODEL)
        for r in (.236,.401):
            widths=[2*(math.sqrt(4*r*r-((j+.5)*math.sqrt(3)*r/14)**2)-r) for j in range(14)]
            self.assertTrue(all(a>b>0 for a,b in zip(widths,widths[1:])))
            self.assertLess(widths[-1],.21*r)
