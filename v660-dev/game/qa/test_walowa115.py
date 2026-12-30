"""Frontage, cameras and actual entrance probes east of Wałowa 41."""
import json
import math
import re
import sys
import unittest
from pathlib import Path

ASSETS = Path(__file__).resolve().parents[1] / 'v660'
SOUTH = (ASSETS / 'walowa_south.gd').read_text('utf8')
CAMERAS = (ASSETS / 'views.gd').read_text('utf8')
RINGS = {row[0]:row[1] for row in json.loads((ASSETS / 'blocks.json').read_bytes())}
FRONTS = {'DB74': (0,1), 'DD15': (3,5)}


def frame(key):
    a,b = (RINGS[key][i] for i in FRONTS[key])
    w = math.dist(a,b)
    return a, w, [(j-i)/w for i,j in zip(a,b)]


def audit(lines):
    doors = {**{k:[] for k in FRONTS}, 'chamfer':[]}
    for line in lines:
        if not line.startswith('TW660 access path '):
            continue
        key,x,z,y,h,nx,nz,hits = json.loads(line.split(' ',3)[3])
        if key not in FRONTS:
            continue
        a,_,(dx,dz) = frame(key)
        if math.dist((nx,nz),(-dz,dx)) > .01:
            if key!='DD15':
                continue
            key='chamfer'
            a,b=RINGS['DD15'][2:4]
            dx,dz=[(j-i)/math.dist(a,b) for i,j in zip(a,b)]
            if math.dist((nx,nz),(-dz,dx)) > .01:
                continue
        if abs((x-a[0])*dz-(z-a[1])*dx) > .02:
            raise ValueError((key,'wrong facade'))
        if h < 2 or not any(g is not None and abs(g-y+h/2)<.20 and
                           back is not None and back<.10 for g,_,back,_ in hits):
            raise ValueError((key,'blocked or unsupported',x,z))
        doors[key].append((x-a[0])*dx+(z-a[1])*dz)
    length = frame('DB74')[1]
    expected = {'DB74':[length*i/6 for i in (2.5,5.5)],
                'DD15':[9.167,14.666,34.0],
                'chamfer':[math.dist(*RINGS['DD15'][2:4])/2]}
    for key,axes in expected.items():
        if len(doors[key])!=len(axes) or math.dist(sorted(doors[key]),axes)>.02:
            raise ValueError((key,doors[key]))
    return {k:[round(x,3) for x in sorted(v)] for k,v in doors.items()}


class WalowaDetails115(unittest.TestCase):
    def test_chamfer_observed_along_normal(self):
        _, x, y, z, tx, ty, tz, fov = json.loads(re.search(
            r'\["DAC3-corner",[^\]]+\]', CAMERAS)[0])
        a,b = RINGS['DAC3'][-1], RINGS['DAC3'][0]
        self.assertLess(math.dist([(i+j)/2 for i,j in zip(a,b)],(tx,tz)),.01)
        dx,dz = (b[0]-a[0], b[1]-a[1])
        distance = math.hypot(tx-x,tz-z)
        self.assertLess(abs(dx*(tx-x)+dz*(tz-z))/distance,.01)
        self.assertGreater((z-tz)*dx-(x-tx)*dz,0)
        pitch = math.atan2(ty-y,distance)
        for level in (4.11,17.46):
            self.assertLess(abs(math.degrees(math.atan2(level-y,distance)-pitch)), fov/2)

    def test_street_side_of_db74(self):
        self.assertEqual(RINGS['DB73'][0],RINGS['DB74'][1])
        self.assertEqual(json.loads(re.search(r'const STREET=(\{.*\})',SOUTH)[1])['DB74'],[1])
        a,w,(dx,dz) = frame('DB74')
        for view in ('front','roof','door'):
            _,x,_,z,tx,_,tz,_ = json.loads(re.search(
                r'\["DB74-'+view+r'",[^\]]+\]',CAMERAS)[0])
            self.assertGreater((z-tz)*dx-(x-tx)*dz,6.)
            self.assertLess(math.dist([tx,tz],[a[0]+w*dx/2,a[1]+w*dz/2]),.01)

    def test_dd15_downpipe_clearance(self):
        front = (ASSETS/'walowa_east.gd').read_text('utf8').split('func hungarian_square():')[1]
        pipes = json.loads(re.search(r'for x in (\[7[.0-9,]+\]):low_drain',front)[1])
        centers = json.loads(re.search(r'var axes=(\[[.0-9,]+\])',front)[1])
        self.assertEqual([sum(a<x<b for x in centers) for a,b in
                          zip([0]+pipes,pipes+[frame('DD15')[1]])], [3,6,5])
        self.assertGreater(min(b-a for a,b in zip(centers,centers[1:])),1.743)
        for pipe in pipes:
            for center in centers:
                self.assertGreater(abs(pipe-center),1.743/2+.09)
            for x,w in [(6.461,1.466),(9.167,1.349),(18.711,4.726)]:
                self.assertGreater(abs(pipe-x),w/2+.18)

    def test_doors_require_actual_hits(self):
        with self.assertRaises(ValueError):
            audit([])
        for key in FRONTS:
            (x,z),_,(dx,dz) = frame(key)
            with self.assertRaisesRegex(ValueError,'blocked'):
                audit(['TW660 access path '+json.dumps([key,x,z,3.8,2.4,-dz,dx,[[2.6,'',.21,'']]])])


if __name__ == '__main__':
    if len(sys.argv)==2 and not sys.argv[1].startswith('-'):
        with Path(sys.argv[1]).open(encoding='utf-8-sig') as log:
            print(audit(log))
    else:
        unittest.main()
