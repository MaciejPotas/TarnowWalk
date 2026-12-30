"""Fit the surveyed ground to selected entrances while retaining the outer grid."""
import json
import math
import struct
import sys
from pathlib import Path
from access_index import survey
from buildings import verify,qa


SLOTS={"0755/6/4","E0CF/3/3","E0D2/5/4","1161/3/0","D724/8/0","11AF/8/0"}


def triangle(x,z):
    a,b=math.floor(x),math.floor(z)
    return (a,b),((a+1,b) if x-a>z-b else (a,b+1)),(a+1,b+1)


def slope(face,heights):
    a,b,c=face
    return math.hypot(heights[a]-heights[b],heights[c]-heights[b])


def fit(data,centre,positions,sill,*,bank=False):
    # Project onto height and slope constraints in alternating passes.
    # Keep every change within the unpaved public tile, away from roads.
    x,z=centre
    region=[(i+s,j+1-s) for i in range(math.floor(x)-4,math.ceil(x)+4)
            for j in range(math.floor(z)-4,math.ceil(z)+4) for s in (.25,.75)]
    source={p:data(*p)[0] for xy in region for p in triangle(*xy)}
    trial=source.copy()
    free={p for p in source if math.dist(p,centre)<4.25 and data(*p)[1]<-6 and data(*p)[2]>=0}
    targets={triangle(*xy) for xy in positions}
    limits={t:min(.70,max(.41,slope(t,source)+.06)) for t in (triangle(*xy) for xy in region)}
    # At the edge of the hotel cut, retain the original hillside outside
    # the landing. Even an unmodified boundary can already exceed 70%.
    if bank:
        limits={t:max(.41,slope(t,source)) for t in limits}
    excursion=.50 if bank else .34
    limits.update({t:.34 for t in targets})
    constraints=[]
    for px,pz in positions:
        a,b,c=triangle(px,pz)
        u,v=px-a[0],pz-a[1]
        constraints.append({a:1-max(u,v),b:abs(u-v),c:min(u,v)})

    def project(gradient,distance):
        scale=sum(f*f for p,f in gradient.items() if p in free)
        if scale<1e-8:return
        for p,f in gradient.items():
            if p in free:
                trial[p]=max(source[p]-excursion,min(source[p]+excursion,trial[p]-f*distance/scale))

    def difference(weights):
        return sum(f*trial[p] for p,f in weights.items())-sill-.035

    for _ in range(360 if bank else 120):
        for weights in constraints:
            gap=difference(weights)
            project(weights,gap-max(-.145,min(.145,gap)))
        for (a,b,c),limit in limits.items():
            d,e=trial[a]-trial[b],trial[c]-trial[b]
            actual=math.hypot(d,e)
            if actual>limit:
                project({a:d,c:e,b:-d-e},(actual-limit)*actual)
    verify(max(abs(difference(w)) for w in constraints)<.17,"threshold height")
    verify(max(slope(face,trial) for face in targets)<.365,"threshold slope")
    verify(all(slope(t,trial)<=limit+.016 for t,limit in limits.items()),"excessive transition")
    return [[*p,round(source[p],6),round(trial[p],6)] for p in sorted(free) if abs(trial[p]-source[p])>.0001]


def generate():
    rings,cells,bays,*_=survey("W660C96")
    terrain=(qa/"W660C96/snapshot/game/v660/terrain.bin").read_bytes()
    x0,z0,w,h=struct.unpack_from("<4i",terrain)
    def data(x,z):
        verify(x0<=x<x0+w and z0<=z<z0+h,"terrain bounds")
        return struct.unpack_from("<fff",terrain,16+((z-z0)*w+x-x0)*12)
    axes={tuple(c[:2]):c[8:10] for c in cells}
    result={}
    for k,i,f,j,door,x,z,y,width,height in bays:
        name=f"{k}/{i}/{j}"
        if not door or name not in SLOTS:continue
        nx,nz=axes[k,i]
        a,b=x+nx*.325,z+nz*.325
        half=width*.5-.31
        points=[(a+nz*t*half,b-nx*t*half) for t in (-1,-.5,0,.5,1)]
        result[name]=fit(data,(a,b),points,y-height*.5)
    verify(result.keys()==SLOTS and all(result.values()),"missing sill corrections")
    coords=[tuple(p[:2]) for group in result.values() for p in group]
    verify(len(coords)==len(set(coords)),"overlapping corrections")
    return result


if __name__=="__main__":
    path=Path(sys.argv[1])/"v660/threshold_grades.json"
    result=generate()
    if path.exists():verify(json.loads(path.read_bytes())==result,"changed grade data")
    else:
        with path.open("x",encoding="utf-8") as file:json.dump(result,file,sort_keys=True)
    print({k:len(v) for k,v in result.items()})
