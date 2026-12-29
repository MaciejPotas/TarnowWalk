"""Verify every twLE footprint pair on the assembled, registered map.
Integrate intersection lengths between event x-coordinates. Both endpoints
of an interval are linear between events, so the midpoint is exact.
"""
from pathlib import Path
import itertools
import json

root = Path(__file__).resolve().parents[2]

def edges(r):
    return [(r[i-1],r[i]) for i in range(len(r))]

def cross(a,b):
    return (a.conjugate()*b).imag

def slices(lines,x):
    y = sorted(a.imag+(b.imag-a.imag)*(x-a.real)/(b.real-a.real)
               for a,b in lines if (a.real<x)!=(b.real<x))
    assert len(y)%2==0
    return list(zip(y[::2],y[1::2]))

def overlap(r,s):
    p,q = edges(r), edges(s)
    boundaries = {a.real for a in r+s}
    for (a,b),(c,d) in itertools.product(p,q):
        den = cross(b-a,d-c)
        if abs(den)<1e-10:
            continue
        t = cross(c-a,d-c)/den
        u = cross(c-a,b-a)/den
        if 0<t<1 and 0<u<1:
            boundaries.add((a+t*(b-a)).real)
    x = sorted(boundaries)
    area = 0.
    for a,b in zip(x,x[1:]):
        if b-a<1e-9:
            continue
        u = (a+b)*.5
        for (c,d),(e,f) in itertools.product(slices(p,u),slices(q,u)):
            area += max(0.,min(d,f)-max(c,e))*(b-a)
    return area

if __name__=="__main__":
    rows = json.loads((root/'v660/eastern.json').read_bytes())
    lots = {k:[complex(x,z) for x,z in v] for k,v,*_ in rows if k.startswith('twLE')}
    assert len(lots)>=12
    pairs = list(itertools.combinations(lots,2))
    results = [(a,b,overlap(lots[a],lots[b])) for a,b in pairs]
    for a,b,area in results:
        print(a,b,format(area,'.6f'))
    print('pairs',len(pairs),'max area',max(r[-1] for r in results))
    assert all(r[-1]<.0001 for r in results)

