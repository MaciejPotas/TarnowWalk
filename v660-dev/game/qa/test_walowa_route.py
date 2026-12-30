"""Verify the Rybna to Lwowska QA walk against the project OSM centreline."""
import json
import math
from pathlib import Path
import re
import sys
import unittest

import historic
import test_walowa39

ROOT=Path(__file__).resolve().parents[1]/'v660'
VIEWS=(ROOT/'views.gd').read_text('utf8')
START=(ROOT/'start.gd').read_text('utf8')
ROUTE=json.loads(re.search(r'^const WALOWA_EAST=(\[\[.*\]\])$',START,re.M)[1])
N=3*(1+sum(math.ceil(math.dist(p,q)/.42) for p,q in zip(ROUTE,ROUTE[1:])))
SOUTH=(ROOT/'walowa_south.gd').read_text('utf8')
EDGES=json.loads(re.search(r'const STREET=(\{.*\})',SOUTH)[1])

# First two doors on each even-numbered elevation. Measurements are
# taken in the street frame, independent of doors generated on rear wings.
FRONTS={
    'DABB':[((310.97,-241.22),(314.83,-239.71),.5),
            ((316.93,-238.54),(327.22,-234.37),2.841)],
    'DABA':[((331.55,-233.41),(342.39,-229.09),5.973),
            ((342.23,-228.67),(348.07,-226.3),.5)]}

def target(edge):
    a,b,u=edge
    length=math.dist(a,b)
    dx,dz=[(j-i)/length for i,j in zip(a,b)]
    x=length*.5 if u==.5 else u
    return (a[0]+x*dx,a[1]+x*dz),(-dz,dx)

def match(key,point,normal):
    for i,edge in enumerate(FRONTS[key]):
        where,out=target(edge)
        if math.dist(where,point)<.015 and math.dist(out,normal)<.01:return i
    return None

def audit(log):
    walk=[]
    even={key:[] for key in FRONTS}
    doors={key:[] for key in ('DAC3','DAC4','DC5F','DB72')}
    for line in log:
        if line.startswith(('SCRIPT ERROR:', 'ERROR:', 'TW_START FAIL ')):
            raise ValueError(('invalid run',line.strip()))
        if line.startswith('TW_WALOWA_WALK '):
            walk.append(json.loads(line.split(' ',1)[1]))
        if line.startswith('TW660 access path '):
            key,x,z,y,h,nx,nz,scans=json.loads(line.split(' ',3)[3])
            if key in even:
                index=match(key,(x,z),(nx,nz))
                if index is not None:
                    if not any(probe[0] is not None and abs(probe[0]-y+h*.5)<.2 and
                               probe[2] is not None and probe[2]<.10 for probe in scans):
                        raise ValueError(('blocked front',key,index))
                    even[key].append(index)
            # Omit rear and side entrances facing Waska and Rybna.
            # Street faces and the chamfer both point north (nz < -.8).
            if key in doors and nz < -.8:
                doors[key].append(any(probe[0] is not None and abs(probe[0]-y+h*.5)<.2
                                      and probe[2] is not None and probe[2]<.10 for probe in scans))
    if len(walk)!=1:raise ValueError('Missing or duplicated route')
    count,rise,obstructions=walk[0]
    if count!=N or obstructions or not 0<=rise<=.21:
        raise ValueError((count,rise,obstructions[:4]))
    for key,n in zip(doors,[2,2,1,2]):
        if doors[key]!=[True]*n:raise ValueError((key,doors[key]))
    for key,seen in even.items():
        if sorted(seen)!=[0,1]:raise ValueError(('front access',key,seen))
    return dict(even=even,samples=count,max_step_m=rise,obstructions=len(obstructions),doors=doors)

class Walk(unittest.TestCase):
    def test_front_in_place_and_facing_street(self):
        for key,edges in FRONTS.items():
            for i,edge in enumerate(edges):
                pos,direction=target(edge)
                self.assertGreater(direction[1],.9)
                self.assertEqual(match(key,pos,direction),i)
                self.assertIsNone(match(key,pos,[-a for a in direction]))
                self.assertIsNone(match(key,[pos[0]+.16,pos[1]],direction))

    def test_reject_incomplete_scene(self):
        for msg in ('SCRIPT ERROR: Parse Error', 'ERROR: Failed to load script', 'TW_START FAIL DB74'):
            with self.assertRaisesRegex(ValueError,'invalid run'):
                audit(['TW_WALOWA_WALK '+json.dumps([N,.014,[]]),msg])

    def test_from_rybna(self):
        points=historic.route(historic.read(historic.ASSETS/'ways.json'))
        self.assertEqual(ROUTE,[p for p in points if p[0]>281.0])
        self.assertEqual(ROUTE[-1],historic.read(historic.ASSETS/'ways.json')['P6'][2][0])
        self.assertEqual(N,1431)
        self.assertTrue(all(b[0]>a[0] for a,b in zip(ROUTE,ROUTE[1:])))

    def test_street_faces(self):
        prev=None
        for key in ('DAC3','DAC4','DC5F','DB72','D7A6','DB73'):
            poly=test_walowa39.LOTS[key][1]
            for i in reversed(EDGES[key]):
                lo,hi=poly[i],poly[i-1]
                if prev:self.assertLess(math.dist(prev,lo),.001)
                self.assertGreater(hi[0],lo[0])
                prev=hi
            self.assertTrue(all('["'+key+'-'+view+'"' in VIEWS for view in ('front','roof','door')))

    def test_lost_sample_obstacle_and_jump(self):
        for obs in ([N-1,.015,[]],[N,.22,[]],[N,.015,[['wall',313,-231]]]):
            with self.assertRaisesRegex(ValueError,'1430|0.22|wall'):
                audit(['TW_WALOWA_WALK '+json.dumps(obs)])

    def test_missing_doors(self):
        with self.assertRaisesRegex(ValueError,'DAC3'):
            audit(['TW_WALOWA_WALK '+json.dumps([N,.014,[]])])

if __name__=='__main__':
    if len(sys.argv)==2 and not sys.argv[1].startswith('-'):
        with Path(sys.argv[1]).open(encoding='utf-8-sig') as lines:print(audit(lines))
    else:unittest.main()
