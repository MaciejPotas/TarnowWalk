"""Validate the blind gable, hedge and retained elevations facing the square."""
from collections import Counter
import json
import math
from pathlib import Path
import re
import sys
import unittest
import shop47

ROOT = Path(__file__).resolve().parents[1] / "v660"
RING = next(r[1] for r in json.loads((ROOT / "blocks.json").read_bytes()) if r[0] == "E093")
A, B = RING[:2]
MID = [(a+b)*.5 for a,b in zip(A,B)]
NORMAL = [(A[1]-B[1])/math.dist(A,B), (B[0]-A[0])/math.dist(A,B)]
CONTACTS = ["E093_Planting", "Lot_E093"] * 3

def audit(lines):
    lines=list(lines)
    shop47.check(lines,False)
    shop47.check_roof(lines,False)
    cells, openings, entrances, checks = [], Counter(), [], []
    for line in lines:
        if line.startswith(("ERROR:", "SCRIPT ERROR:", "TW_START FAIL ")):
            raise ValueError("invalid run")
        if line.startswith('TW660 cell ["E093",'):
            cells.append(json.loads(line.split(" ",2)[2]))
        if line.startswith('TW660 bay ["E093",'):
            _,index,level,*_=json.loads(line.split(" ",2)[2])
            if index==5 and level!=0:raise ValueError("south wall must be blind upstairs")
            openings[index]+=1
        if line.startswith('TW660 access path ["E093",'):
            entrances.append(json.loads(line.split(" ",3)[3]))
        if line.startswith("TW_WALOWA_47 "):
            checks.append(json.loads(line.split(" ",1)[1]))
    if sorted(row[1] for row in cells) != list(range(len(RING))):
        raise ValueError("missing or duplicate structural wall")
    wall = next(row for row in cells if row[1] == 1)
    if math.dist(wall[2:6], A+B) > .002 or math.dist(wall[8:10], NORMAL) > .002:
        raise ValueError("wrong wall")
    if openings != {0:12, 2:3, 3:6, 5:4}:
        raise ValueError(("openings", openings))
    if len(entrances)!=4 or any(math.dist(row[5:7], NORMAL)<.01 for row in entrances):
        raise ValueError("unexpected doors")
    if checks != [[209, CONTACTS]]:
        raise ValueError(("planting or wall",checks))
    return dict(cells=len(cells), other_bays=sum(openings.values()), other_doors=len(entrances),
                square_bays=0, sprays=checks[0][0], ray_hits=checks[0][1])


class Gable(unittest.TestCase):
    def test_camera_faces_gable(self):
        views=(ROOT/"views.gd").read_text("utf8")
        _,x,y,z,tx,ty,tz,fov=json.loads(re.search(r'\["E093-square",[^\]]+\]',views)[0])
        distance=math.dist((x,z),(tx,tz))
        self.assertLess(math.dist((tx,tz),MID),.01)
        self.assertLess(math.dist([(x-tx)/distance,(z-tz)/distance],NORMAL),.002)
        pitch=math.atan2(ty-y,distance)
        for level in (1.75,18.65):
            self.assertLess(abs(math.degrees(math.atan2(level-y,distance)-pitch)), fov/2)

    def test_reject_empty_and_errors(self):
        for log in ([],["TW_WALOWA_47 "+json.dumps([209, CONTACTS])],["SCRIPT ERROR: Parse Error"]):
            with self.assertRaises(ValueError):
                audit(log)

if __name__=="__main__":
    if len(sys.argv)==2 and not sys.argv[1].startswith("-"):
        with Path(sys.argv[1]).open(encoding="utf-8-sig") as log:
            print(audit(log))
    else:
        unittest.main()
