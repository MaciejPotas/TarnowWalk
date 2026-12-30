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
ROUTE=json.loads(re.search(r'^  var walk=(\[\[.*\]\])$',VIEWS,re.M)[1])
N=3*(1+sum(math.ceil(math.dist(p,q)/.42) for p,q in zip(ROUTE,ROUTE[1:])))
SOUTH=(ROOT/'walowa_south.gd').read_text('utf8')
EDGES=json.loads(re.search(r'const STREET=(\{.*\})',SOUTH)[1])

def audit(log):
    walk=[]
    doors={key:[] for key in ('DAC3','DAC4','DC5F','DB72')}
    for line in log:
        if line.startswith('TW_WALOWA_WALK '):
            walk.append(json.loads(line.split(' ',1)[1]))
        if line.startswith('TW660 access path '):
            key,x,z,y,h,nx,nz,scans=json.loads(line.split(' ',3)[3])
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
    return dict(samples=count,max_step_m=rise,obstructions=len(obstructions),doors=doors)

class Walk(unittest.TestCase):
    def test_from_rybna(self):
        points=historic.route(historic.read(historic.ASSETS/'ways.json'))
        self.assertEqual(ROUTE,[p for p in points if 281.0<p[0]<402.])
        self.assertEqual(N,990)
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
            with self.assertRaisesRegex(ValueError,'989|0.22|wall'):
                audit(['TW_WALOWA_WALK '+json.dumps(obs)])

    def test_missing_doors(self):
        with self.assertRaisesRegex(ValueError,'DAC3'):
            audit(['TW_WALOWA_WALK '+json.dumps([N,.014,[]])])

if __name__=='__main__':
    if len(sys.argv)==2 and not sys.argv[1].startswith('-'):
        with Path(sys.argv[1]).open(encoding='utf-8-sig') as lines:print(audit(lines))
    else:unittest.main()
