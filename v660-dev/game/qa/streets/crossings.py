"""Broad-phase check of mapped path centrelines against lot perimeters.
The result is a replay shortlist, not a pass/fail verdict."""
from pathlib import Path
import math,json,argparse
src=Path(__file__).resolve().parents[2]/'v660'
parser=argparse.ArgumentParser()
parser.add_argument('--all',action='store_true',help='Include existing lots as well as additions.')
parser.add_argument('--ids',action='store_true',help='List only selectable route IDs.')
opts=parser.parse_args()
def point_segment(p,a,b):
    x,y=p
    u,v=b[0]-a[0],b[1]-a[1]
    t=max(0,min(1,((x-a[0])*u+(y-a[1])*v)/max(u*u+v*v,.000001)))
    return math.hypot(x-a[0]-t*u,y-a[1]-t*v)
def box(points):
    x,z=zip(*points)
    return min(x),min(z),max(x),max(z)
def apart(b1,b2,r):
    return b1[0]>b2[2]+r or b1[1]>b2[3]+r or b2[0]>b1[2]+r or b2[1]>b1[3]+r
def determinant(p,a,b):
    return (p[0]-a[0])*(b[1]-a[1])-(p[1]-a[1])*(b[0]-a[0])
def distance(a,b,c,d):
    if determinant(a,c,d)*determinant(b,c,d)<0 and determinant(c,a,b)*determinant(d,a,b)<0:return 0.
    return min(point_segment(a,c,d),point_segment(b,c,d),point_segment(c,a,b),point_segment(d,a,b))
ways=json.loads((src/'ways.json').read_bytes())
lots=[r[0] for r in json.loads((src/'infill.json').read_bytes())]
if opts.all:lots+=json.loads((src/'blocks.json').read_bytes())
geometry=[(r[0],box(r[1]),r[1]) for r in lots if r[0]!='osm-910126414']
hits=[]
for key,(name,kind,line,surf) in ways.items():
    radius=1.28 if kind in {'residential','service','tertiary','living_street','unclassified'} else .52
    bounds=box(line)
    candidates=[]
    for site,rect,ring in geometry:
        if apart(bounds,rect,radius):continue
        smallest=min((distance(a,b,ring[i-1],c) for a,b in zip(line,line[1:]) if not apart(box([a,b]),rect,radius) for i,c in enumerate(ring)),default=999.)
        if smallest<=radius:candidates.append((site,round(smallest,3)))
    if candidates:
        hits.append(key)
        if not opts.ids:print(key,name,kind,candidates)
if opts.ids:print(' '.join(hits))
