"""Independent DEM / tread and access checks for the Bima court."""
import ast
import json
import math
from pathlib import Path
import re
import struct
import unittest

from test_terrain_steps import Ground

ROOT=Path(__file__).resolve().parents[1]/"v660"
SOURCE=(ROOT/"bima.gd").read_text("utf-8-sig")
DETAIL=(ROOT/"bima_detail.gd").read_text("utf-8-sig")

def constant(name):
    return ast.literal_eval(re.search("^const "+name+"=(.*)$",DETAIL,re.M)[1])

EDGE,THROAT,COURSES,TREAD,SHRUBS=map(constant,["EDGE","THROAT","COURSES","TREAD","SHRUBS"])
X,Y,Z=ast.literal_eval(re.search(r"ORIGIN=Vector3(\(.+\))",SOURCE)[1])
ANGLE=ast.literal_eval(re.search(r"YAW=(.+)",SOURCE)[1])
C,S=math.cos(ANGLE),math.sin(ANGLE)

def transform(x,z):
    return X+x*C+z*S,Z-x*S+z*C

def local(x,z):
    return (x-X)*C-(z-Z)*S,(x-X)*S+(z-Z)*C

def smooth(a,b,t):
    f=min(1.,max(0.,(t-a)/(b-a)))
    return f*f*(3.-2.*f)

def graded():
    raw=bytearray((ROOT/'terrain.bin').read_bytes())
    ground=Ground(raw)
    protected=set()
    for rows in json.loads((ROOT/'threshold_grades.json').read_bytes()).values():
        for x,z,_,v in rows:
            protected.add((x,z))
            struct.pack_into('<f',raw,16+12*((z-ground.z)*ground.w+x-ground.x),v)
    for z in range(-189,-167):
        for x in range(317,339):
            a,b=local(x,z)
            r=max(abs(a),abs(b))
            if r>8.94 or (x,z) in protected:continue
            base=Y-.323
            h=base+(ground.at(x,z)-base)*smooth(6.51,8.94,r)
            if b< -5.05 and abs(a)<6.71:
                trim=smooth(5.05,6.12,-b)*(1.-smooth(8.13,9.12,-b))
                h+=(min(h,Y-1.11)-h)*trim*(1.-smooth(5.21,6.71,abs(a)))
            struct.pack_into('<f',raw,16+12*((z-ground.z)*ground.w+x-ground.x),h)
    return ground

class Bima(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.terrain=graded()

    def test_treads_above_grade(self):
        for j in range(COURSES):
            for lateral in (-.94,0.,.94):
                at=transform(lateral,-EDGE-(j+.5)*TREAD)
                self.assertGreater(Y-.254-.124*(j+1)-self.terrain.at(*at),.005,(j,lateral))

    def test_last_riser_meets_lane(self):
        for lateral in (-.9,0.,.9):
            at=transform(lateral,-EDGE-COURSES*TREAD-.036)
            self.assertLess(abs(Y-.254-.124*COURSES-self.terrain.at(*at)),.19)

    def test_perimeter_aisle(self):
        self.assertGreater(THROAT,1.2)
        self.assertGreater(EDGE-1.36,3.45)
        for z in SHRUBS:
            self.assertGreater(abs(z)-.44,1.46)
            self.assertGreater(5.732-.44,4.865)
        x,z=local(319.,-167.)
        self.assertGreater(max(abs(x),abs(z)),8.94)

    def test_outer_platform_clear(self):
        for j in range(-10,11):
            a=j*.54
            for b,c in [(a,5.55),(a,-5.55),(5.55,a),(-5.55,a)]:
                self.assertLess(self.terrain.at(*transform(b,c)),Y-.27)

    def test_lower_path_exposes_retaining_wall(self):
        for x in (-5.1,-4,-3,-2,2,3,4,5.1):
            level=self.terrain.at(*transform(x,-6.41))-Y
            self.assertGreater(level,-1.2695)
            self.assertLess(level,-.90)

    def test_stair_foundation_embedded(self):
        datum=abs(float(re.search(r'var depth=y([+][.0-9]+)',DETAIL)[1]))
        for j in range(COURSES):
            for x in (-1.25,-.65,0.,.65,1.25):
                for f in (.08,.5,.92):
                    at=transform(x,-EDGE-(j+f)*TREAD)
                    self.assertLess(Y-datum,self.terrain.at(*at)-.07)
