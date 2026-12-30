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

COURT=(ROOT/"bima_court.gd").read_text("utf-8-sig")
def constant(name):
    return ast.literal_eval(re.search("^const "+name+"=(.*)$",DETAIL+"\n"+COURT,re.M)[1])

EDGE,HALF,COURSES,TREAD,START,TOP,LOW,OPEN=map(constant,["EDGE","HALF","COURSES","TREAD","START","TOP","LOW","OPEN"])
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
    for z in range(-198,-166):
        for x in range(310,351):
            if (x,z) in protected:continue
            u,v=x-316.542,z+189.447
            s,t=u*.998535+v*.054106,u*.054106-v*.998535
            i,j=x-339.866,z+190.377
            side,run=i*.815573+j*.578655,i*.578655-j*.815573
            w=smooth(-5.41,-.5,s)*(1-smooth(25.8,32,s))*smooth(-10.4,-3.72,t)*(1-smooth(1.02,2.60,t))
            h=ground.at(x,z)*(1-w)+w*(4.789-.136*smooth(16.6,22.9,s))
            h+=(4.642-h)*smooth(-7.3,-2,run)*(1-smooth(-.31,1.31,run))*(1-smooth(1.12,4.75,abs(side)))
            cut=(1-smooth(1.44,2.21,abs(side)))*smooth(-.21,.86,run)*(1-smooth(3.47,4.57,run))
            h+=min(0,4.68-1.58*min(1,max(0,(run-.9)/3.6))-.337-h)*cut
            toe=smooth(3.55,4.42,run)*(1-smooth(4.7,5.51,run))*(1-smooth(1.19,1.95,abs(side)))
            h+=(LOW-.009-h)*toe
            a,b=local(x,z)
            h=Y-.323+(h-Y+.323)*smooth(6.51,9.42,max(abs(a),abs(b)))
            struct.pack_into('<f',raw,16+12*((z-ground.z)*ground.w+x-ground.x),h)
    return ground

def flight(x,z):
    return 339.866+z*.578655+x*.815573,-190.377-z*.815573+x*.578655


class Bima(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.terrain=graded()

    def test_treads_above_grade(self):
        for j in range(COURSES):
            for lateral in (-1.18,-.79,0.,.79,1.18):
                p=flight(lateral,START+(j+.5)*TREAD)
                h=TOP-(j+.5)*(TOP-LOW)/COURSES
                self.assertGreater(h-self.terrain.at(*p),.005,(j,lateral))

    def test_last_riser_meets_lane(self):
        for lateral in (-.91,0.,.91):
            pos=flight(lateral,START+COURSES*TREAD+.036)
            self.assertLess(abs(LOW-self.terrain.at(*pos)),.15)

    def test_perimeter_aisle(self):
        self.assertGreater(HALF,1.2)
        self.assertGreater(OPEN,1.)
        self.assertGreater(EDGE-1.36,3.45)
        x,z=local(319.,-167.)
        self.assertGreater(max(abs(x),abs(z)),9.42)

    def test_outer_platform_clear(self):
        for j in range(-10,11):
            a=j*.54
            for b,c in [(a,5.55),(a,-5.55),(5.55,a),(-5.55,a)]:
                self.assertLess(self.terrain.at(*transform(b,c)),Y-.27)

    def test_lower_path_exposes_retaining_wall(self):
        for s in (-1.,4.,8.,12.,16.,20.,26.,29.,33.):
            x=316.542+s*.998535+2.72*.054106
            z=-189.447+s*.054106-2.72*.998535
            self.assertLess(self.terrain.at(x,z),4.56)
        for x in (-5.1,-4,-3,-2,2,3,4,5.1):
            self.assertLess(abs(self.terrain.at(*transform(x,-6.41))-(Y-.323)),.045)

    def test_stair_foundation_embedded(self):
        datum=float(re.search(r'var depth=y-([.0-9]+)',COURT)[1])
        for j in range(COURSES):
            for x in (-1.25,-.65,0.,.65,1.25):
                for f in (.08,.5,.92):
                    at=flight(x,START+(j+f)*TREAD)
                    self.assertLess(datum,self.terrain.at(*at)-.07)
