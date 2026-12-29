"""Audit actual street cameras in plan. A warning needs a render check.

An overhanging roof, arcade or elevated camera can overlap the plan in 2D
without obstructing the view. Never use proximity alone to award a PASS.
"""
import json
import math
from pathlib import Path


def prepare(parcels):
    for key,ring,*_ in parcels:
        xs,zs=zip(*ring)
        yield key, min(xs),max(xs),min(zs),max(zs),list(zip(ring,ring[1:]+ring[:1]))


def distance(x,z,segments):
    minimum=math.inf
    inside=False
    for (a,b),(c,d) in segments:
        u,v=c-a,d-b
        if (b>z)!=(d>z) and x<a+u*(z-b)/v:
            inside=not inside
        square=u*u+v*v
        t=max(0,min(1,((x-a)*u+(z-b)*v)/square)) if square else 0
        minimum=min(minimum,math.hypot(x-a-t*u,z-b-t*v))
    return 0.0 if inside else minimum


def audit(frames,parcels=None,radius=1.2):
    if parcels is None:
        parcels=json.loads((Path(__file__).parents[1]/'v660/parcels.json').read_bytes())
    bounds=list(prepare(parcels))
    near={}
    stations={}
    repeats={}
    for name,row in sorted(frames.items()):
        if not name.startswith("views/"):
            continue
        key,view=name[6:].rsplit("-",1)
        x,y,z=row["camera"]
        if not all(map(math.isfinite,(x,y,z))):
            raise ValueError("invalid camera "+name)
        if view in ("front","left","right","control"):
            for other,a,b in stations.setdefault(key,[]):
                if math.hypot(x-a,z-b)<.05:
                    repeats.setdefault(key,[]).append([other,view])
            stations[key].append((view,x,z))
        for owner,x0,x1,z0,z1,segments in bounds:
            if x0-radius<=x<=x1+radius and z0-radius<=z<=z1+radius:
                gap=distance(x,z,segments)
                if gap<radius:
                    near.setdefault(name,{})[owner]=round(gap,4)
    return dict(radius_m=radius,near=near,repeated_stations=repeats)

