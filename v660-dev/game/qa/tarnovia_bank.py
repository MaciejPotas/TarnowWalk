"""Reproduce the DD3F terrain cut before fitting the neighbouring DD3D landing."""
import json
import math
import struct
import sys
from pathlib import Path
from access_index import survey
from buildings import qa,verify
from sill_grades import fit


WING=((-759.21,355.44),(-764.76,342.62),(-727.87,316.58),(-733.33,308.73),
      (-733.54,307.86),(-719.35,305.05),(-719.57,303.91),(-678.94,296.22))


def cut(x,z,value):
    def edge(p,q):
        u,v=q[0]-p[0],q[1]-p[1]
        f=max(0,min(1,((x-p[0])*u+(z-p[1])*v)/(u*u+v*v)))
        return math.hypot(x-p[0]-u*f,z-p[1]-v*f)
    def smooth(a,b,d):
        t=max(0,min(1,(d-a)/(b-a)))
        return t*t*(3-2*t)
    distance=min(edge(p,q) for p,q in zip(WING,WING[1:]))
    grade=-12.894-.358*(1.-smooth(8.,23.,math.hypot(x+723.66,z-304.176)))
    if value<=grade or distance>=22:return value
    return struct.unpack("<f",struct.pack("<f",grade+(value-grade)*smooth(5.15,22.,distance)))[0]


def generate():
    rings,cells,bays,*_=survey("W660C98")
    terrain=(qa/"W660C98/snapshot/game/v660/terrain.bin").read_bytes()
    x0,z0,w,h=struct.unpack_from("<4i",terrain)
    def data(i,j):
        verify(x0<=i<x0+w and z0<=j<z0+h,"terrain bounds")
        level,street,surface=struct.unpack_from("<fff",terrain,16+((j-z0)*w+i-x0)*12)
        return (cut(i,j,level) if surface>=0 else level),street,surface
    [(_,_,_,_,door,x,z,y,width,height)]=[r for r in bays if (r[0],r[1],r[3])==("DD3D",10,1) and r[4]]
    [(nx,nz)]=[c[8:10] for c in cells if c[:2]==["DD3D",10]]
    a,b=x+nx*.325,z+nz*.325
    half=width*.5-.31
    pts=[(a+nz*t*half,b-nx*t*half) for t in (-1,-.5,0,.5,1)]
    pts.extend((x+nx*q,z+nz*q) for q in (.46,.85,1.22,1.55))
    return fit(data,(a,b),pts,y-height*.5,bank=True)


if __name__=="__main__":
    path=Path(sys.argv[1])/"v660/tarnovia_bank.json"
    result=generate()
    if path.exists():verify(json.loads(path.read_bytes())==result,"changed bank")
    else:
        with path.open("x",encoding="utf-8") as file:json.dump(result,file)
    print(len(result))
