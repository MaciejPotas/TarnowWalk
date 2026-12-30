"""Check the eastern end against Ratusz_w_Tarnowie_-_3.jpg, never the west."""
import ast
import json
import math
from pathlib import Path
import re
import sys
import unittest

ROOT=Path(__file__).resolve().parents[1]/"v660"

def axes(attic,openings):
    niches,vents,piers,heads,finials=attic
    windows,door,pipe,start,end=openings
    def check(value,why):
        if not value: raise ValueError(why)
    check((len(niches),len(vents),len(piers))==(6,3,7),"east, not west")
    check(heads==6 and finials==8,"north and east crowns")
    check(piers[0][0]==0 and piers[-1][-1]==16.06,"extent")
    for j,x in enumerate(niches):
        check(abs(x-piers[j][1]-.65)<.001 and abs(piers[j+1][0]-x-.65)<.001,"arch jambs")
    for x,(a,b) in zip(vents,piers[1::2]):
        check(a+.37<x<b-.37 and abs(x-(a+b)/2)<.01,"oculus in solid pier")
    check(len(windows)==3 and all(abs(x/16.06-u)<.012 for x,u in zip(windows,[.23,.44,.79])),"upper windows")
    check(abs(door-windows[1])<.15 and abs(pipe/16.06-.61)<.01,"door and downpipe")
    check(windows[1]+1.4<pipe<windows[2]-1.4,"downpipe clearance")
    for actual,corner in [(start,(254.765,6.47157,-77.508)),(end,(248.73,6.47157,-92.38))]:
        check(math.dist(ast.literal_eval(actual),corner)<.06,"corner join")
    return "D7D1 east - six niches, three vents, three windows, aligned gate and drainage"

def audit(text):
    if any(t in text for t in ("SCRIPT ERROR:","ERROR:","QA FAIL")) or "TW_START END 72 failures []" not in text:
        raise ValueError("incomplete or failed headless start")
    def record(label):
        matches=[row[len(label):] for row in text.splitlines() if row.startswith(label)]
        if len(matches)!=1: raise ValueError(label)
        return json.loads(matches[0])
    return axes(record("TW_HALL_EAST "),record("TW_HALL_OPENINGS "))

class Elevation(unittest.TestCase):
    def setUp(self):
        def read(name,key):
            text=(ROOT/name).read_text("utf-8-sig")
            return ast.literal_eval(re.search("^const "+key+"=(.+)$",text,re.M)[1])
        self.a=[read("hall_crest.gd",k) for k in ("NICHE","OCULUS","PIER")]+[6,8]
        self.b=[read("hall_east.gd",k) for k in ("AXES","GATE","PIPE")]+["(254.765,6.47157,-77.508)","(248.6834,6.47157,-92.37197)"]

    def test_survey(self):
        axes(self.a,self.b)
    def test_west_rejected(self):
        self.a[0]=self.a[0][:4]
        self.assertRaises(ValueError,axes,self.a,self.b)
    def test_reject_vent_over_arch(self):
        self.a[1][1]=self.a[0][3]
        self.assertRaises(ValueError,axes,self.a,self.b)
    def test_reject_missing_bay(self):
        self.b[0].pop(0)
        self.assertRaises(ValueError,axes,self.a,self.b)
    def test_truncated_telemetry(self):
        self.assertRaises(ValueError,audit,'TW_HALL_EAST []')
        self.assertRaises(ValueError,audit,'SCRIPT ERROR: bad\nTW_START END 72 failures []')
    def test_wrong_corner(self):
        self.b[-1]="(249.8,6.47,-92.38)"
        self.assertRaises(ValueError,axes,self.a,self.b)

if __name__=="__main__":
    print(audit(Path(sys.argv[1]).read_text('utf-8-sig')))

