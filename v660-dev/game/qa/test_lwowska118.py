"""Survey checks for the Wałowa and Lwowska wings, independent of GPU output."""
from collections import Counter
import json
import math
from pathlib import Path
import re
import sys
import unittest

ASSETS=Path(__file__).resolve().parents[1]/'v660'
SOURCE=(ASSETS/'lwowska_corner_roof.gd').read_text('utf8')
ROW=next(row for row in json.loads((ASSETS/'eastern.json').read_bytes()) if row[0]=='twL02')
RING=ROW[1]
RISE=ROW[4]-ROW[3]

def constant(name):
    return json.loads(re.search('^const '+name+'=(.*)$',SOURCE,re.M)[1])

RUN=constant('RUN')
PLAN=constant('PLAN')
ENDS=constant('ENDS')
DORMERS=constant('DORMERS')
CHIMNEYS=constant('CHIMNEYS')

def local(p):
    a,b=RING[6],RING[0]
    dx,dz=[(j-i)/math.dist(a,b) for i,j in zip(a,b)]
    x,z=p[0]-a[0],p[1]-a[1]
    return (x*dx+z*dz,z*dx-x*dz)

def predicted():
    points=[local(p) for p in RING]
    a,b,_,_,e,f,_=points
    end=a[0]+(b[0]-a[0])*(RUN-a[1])/(b[1]-a[1])
    cross=f[1]+(e[1]-f[1])*(RUN-f[0])/(e[0]-f[0])
    return points+[(end-constant('NORTH_SETBACK'),RUN),(RUN,cross),(RUN,RUN)]

def cross(a,b,c):
    return (b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])

def geometry(points):
    boundary=abs(sum(cross((0,0),points[k],points[(k+1)%7]) for k in range(7)))/2
    total=0.
    edges=Counter()
    slopes=[]
    for tri in PLAN+ENDS:
        a,b,c=(points[i] for i in tri)
        face=abs(cross(a,b,c))/2
        if tri in PLAN:
            if face<.001:raise ValueError('flat projection')
            total+=face
            x,y,z=[RISE if i>=7 else 0. for i in tri]
            gx=((y-x)*(c[1]-a[1])-(z-x)*(b[1]-a[1]))/(2*face)
            gz=((b[0]-a[0])*(z-x)-(c[0]-a[0])*(y-x))/(2*face)
            slopes.append(math.degrees(math.atan(math.hypot(gx,gz))))
        elif face>.002:raise ValueError('gable off party wall')
        edges.update(tuple(sorted((tri[j-1],tri[j]))) for j in range(3))
    boundary_edges={tuple(sorted((i,(i+1)%7))) for i in range(7)}
    if {e for e,n in edges.items() if n==1}!=boundary_edges or max(edges.values())>2:
        raise ValueError('open seam or duplicated face')
    if abs(total-boundary)>.005 or not 35<min(slopes)<=max(slopes)<55:
        raise ValueError(('footprint or pitch',total,boundary,slopes))
    return dict(plan_m2=round(total,4),min_pitch=round(min(slopes),2),max_pitch=round(max(slopes),2))

def audit(lines):
    logs=[]
    for line in lines:
        if line.startswith(('SCRIPT ERROR:', 'ERROR:')):raise ValueError('invalid run')
        if line.startswith('TW_L02_ROOF '):logs.append(json.loads(line.split(' ',1)[1]))
    if len(logs)!=1:raise ValueError('missing or duplicate roof')
    vertices,area,normal,dormers,layers=logs[0]
    if len(vertices)!=10 or dormers!=DORMERS or layers!=2:
        raise ValueError('incorrect ridge or dormers')
    points=[local([x,z]) for x,_,z in vertices]
    for i,(p,q) in enumerate(zip(points,predicted())):
        if math.dist(p,q)>.002 or abs(vertices[i][1]-vertices[0][1]-(RISE if i>=7 else 0))>.002:
            raise ValueError(('unexpected roof vertex',i))
    result=geometry(points)
    if abs(result['plan_m2']-area)>.005 or abs(math.degrees(math.acos(normal))-result['max_pitch'])>.02:
        raise ValueError('surface mismatch')
    return dict(result,dormers=dormers,eave=vertices[0][1],ridge=vertices[7][1])

class CornerRoof(unittest.TestCase):
    def test_survey(self):
        points=predicted()
        self.assertAlmostEqual(geometry(points)['plan_m2'],521.7618,places=3)
        self.assertEqual(points[7][1],points[9][1])
        self.assertEqual(points[8][0],points[9][0])
        self.assertGreater(points[7][0]-points[9][0],37.)

    def test_hip_and_party_wall(self):
        points=predicted()
        a,b=points[:2]
        self.assertGreater(abs(cross(a,b,points[7]))/math.dist(a,b),3.7)
        self.assertEqual(ENDS,[[4,5,8]])
        with self.assertRaises(ValueError):
            geometry(points[:7]+[a]+points[8:])

    def test_two_pairs_toward_square(self):
        split=constant('DIVIDER')
        self.assertEqual([x<split for x in DORMERS],[True,True,False,False])
        self.assertGreater(DORMERS[2],36)
        self.assertLess(max(DORMERS)+.6,predicted()[7][0])
        for x in DORMERS:
            self.assertGreater(min(abs(x-y) for y in CHIMNEYS+[split]),1.12)
        top=RISE+.241
        self.assertLess(top-2.193/2,(4.099-.557/2)*RISE/RUN)
        self.assertGreater(top+2.193/2,RISE+1.251-.141/2)

    def test_camera_sides_and_receipts(self):
        views=(ASSETS/'views.gd').read_text('utf8')
        for suffix in ('hip','junction-east','pitch','walowa'):
            key='twL02-'+suffix
            row=json.loads(re.search(r'\["'+key+r'",[^\]]+\]',views)[0])
            self.assertLess(local((row[1],row[3]))[1],0.)
        with self.assertRaises(ValueError):audit([])
        with self.assertRaises(ValueError):audit(['SCRIPT ERROR: failed'])

if __name__=='__main__':
    if len(sys.argv)==2 and not sys.argv[1].startswith('-'):
        with Path(sys.argv[1]).open(encoding='utf-8-sig') as log:
            print(audit(log))
    else:unittest.main()
