"""Street elevations from the cadastral ring. Optional argument is a --inspect log."""
import json
import math
import re
import struct
import sys
import unittest
from pathlib import Path

GAME = Path(__file__).resolve().parents[1]
ASSETS = GAME/'v660'
SCRIPT = (ASSETS/'walowa_27.gd').read_text('utf-8-sig')
RINGS = {r[0]:r[1] for r in json.loads((ASSETS/'blocks.json').read_bytes())}
EDGES = json.loads(re.search('const EDGES=(.*)',SCRIPT)[1])
EXPECTED = {('D648',0):(18,2),('D648',1):(23,1),('D648',12):(10,1),
            ('DBAB',0):(0,0),('DBAB',1):(8,2),('DBAB',7):(8,3)}
# top-window count includes lower windows on the returns but excludes doors
def points(key,edge):
    p = RINGS[key]
    return p[edge-1],p[edge]

def audit(log):
    panels,access = {},[]
    for line in log.splitlines():
        if line.startswith('TW660 walowa27 '):
            key,i,ax,az,bx,bz,bottom,top,windows,doors = json.loads(line.split(' ',2)[2])
            a,b = points(key,i)
            if (key,i) in panels or max(math.dist(a,(ax,az)),math.dist(b,(bx,bz)))>.001 or top-bottom<10:
                raise ValueError('bad or duplicate facade')
            panels[key,i] = windows,doors
        if line.startswith('TW660 access path '):
            key,x,z,y,height,nx,nz,scans = json.loads(line.split(' ',3)[3])
            if key not in EDGES: continue
            if not any(test[0] is not None and abs(test[0]-y+height*.5)<.2 and
                       test[2] is not None and test[2]<.1 for test in scans):
                raise ValueError(('invalid threshold',key,x,z))
            access.append(key)
    if panels!=EXPECTED: raise ValueError(('elevations',panels))
    if access.count('D648')<4 or access.count('DBAB')<5: raise ValueError(('entries',access))
    return {'facades':len(panels),'windows':sum(x for x,_ in panels.values()),'entries':len(access)}

class Walowa(unittest.TestCase):
    def test_survey(self):
        self.assertEqual(set(EXPECTED),{(k,i) for k,edges in EDGES.items() for i in edges})
        self.assertEqual(points('DBAB',2),points('D648',11)[::-1])
        for key in EDGES:
            p=RINGS[key]
            self.assertLess(sum(x*w-z*v for (x,z),(v,w) in zip(p,p[1:]+p[:1])),0)
        self.assertAlmostEqual(math.dist(*points('DBAB',0)),1.715,places=2)
        self.assertAlmostEqual(math.dist(*points('D648',0)),24.642,places=2)
        district=(ASSETS/'district.gd').read_text('utf-8-sig').split('func block(row):')[1]
        self.assertLess(district.index('faces.append_array'),district.index('walowa_27.gd'))
        self.assertLess(district.index('walowa_27.gd'),district.index('box(mid+Vector3.UP*(low+high)'))

    def test_windows(self):
        grids = re.findall(r'\[[\d.,]+\]', '\n'.join(s for s in SCRIPT.splitlines() if 'var rhythm=' in s))
        self.assertEqual(len(grids),5)
        for raw,edge in zip(grids,[('DBAB',7),('DBAB',1),('D648',1),('D648',12),('D648',0)]):
            positions=json.loads(raw)
            self.assertGreater(min(b-a for a,b in zip(positions,positions[1:])),2)
            self.assertGreater(min(positions[0],math.dist(*points(*edge))-positions[-1]),1.2)

    def test_sloping_approaches(self):
        raw=(ASSETS/'terrain.bin').read_bytes()
        x0,z0,w,_=struct.unpack_from('<4i',raw)
        entries=[('D648',0,4.64),('D648',0,14.944),('D648',1,11.417),('D648',12,8.403),
                 ('DBAB',1,2.308),('DBAB',1,8.314),('DBAB',7,1.973),('DBAB',7,5.083),('DBAB',7,8.243)]
        heights=[]
        for k,i,station in entries:
            a,b=points(k,i)
            dx,dz=[(t-s)/math.dist(a,b) for s,t in zip(a,b)]
            def at(offset):
                x=round(a[0]+dx*station-dz*offset)
                z=round(a[1]+dz*station+dx*offset)
                return struct.unpack_from('<f',raw,16+12*((z-z0)*w+x-x0))[0]
            levels=[at(s) for s in (.27,.46,.85,1.22)]
            self.assertLess(max(levels)-min(levels),.15)
            self.assertGreater(8.13-levels[0],2.08)
            heights.append(levels[0])
        self.assertGreater(max(heights)-min(heights),.9)

    def test_reject_incomplete_evidence(self):
        with self.assertRaises(ValueError):audit('TW660 access totals [10,20,30]')

if __name__=='__main__':
    if len(sys.argv)==2: print(audit(Path(sys.argv[1]).read_text('utf-8-sig')))
    else: unittest.main()

