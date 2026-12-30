"""Verify threshold levels against the one-metre survey, independently of the raster LOD."""
import json
import math
import struct
import sys
import unittest

from access_index import survey,door_key
from buildings import digest,game,qa,verify
from test_west_survey import read


class Ground:
    def __init__(self,data):
        self.data=data
        self.x,self.z,self.w,self.h=struct.unpack_from("<4i",data)
        verify(len(data)==16+12*self.w*self.h and self.w>1 and self.h>1,"terrain dimensions")

    def at(self,x,z):
        x-=self.x
        z-=self.z
        i,j=math.floor(x),math.floor(z)
        verify(0<=i<self.w-1 and 0<=j<self.h-1,"outside terrain")
        u,v=x-i,z-j
        def corner(a,b):
            return struct.unpack_from("<f",self.data,16+12*((j+b)*self.w+i+a))[0]
        if u>v:return (1-u)*corner(0,0)+(u-v)*corner(1,0)+v*corner(1,1)
        return (1-v)*corner(0,0)+(v-u)*corner(0,1)+u*corner(1,1)


def heights(tag):
    rings,cells,bays,entries,_,_,meta=survey(tag)
    root=qa/tag
    plan=root/"snapshot/game/v660/terrain.bin"
    meta["terrain"]=digest(plan)
    verify(json.loads((root/"manifest.json").read_bytes())["source"]["v660/terrain.bin"]==meta["terrain"],
           "wrong terrain")
    raw=bytearray(plan.read_bytes())
    scene=Ground(raw)
    grades=plan.with_name("threshold_grades.json")
    if grades.is_file():
        from sill_grades import generate
        restored=json.loads(grades.read_bytes())
        verify(restored==generate() and digest(grades)==json.loads((root/"manifest.json").read_bytes())
               ["source"]["v660/threshold_grades.json"],"different landing plan")
        for rows in restored.values():
            for x,z,before,after in rows:
                verify(abs(scene.at(x,z)-before)<.00001,"landing datum")
                struct.pack_into("<f",raw,16+12*((z-scene.z)*scene.w+x-scene.x),after)
        meta["graded_surface"]=digest(grades)
    live={door_key(k,x,z,y,h):(nx,nz,scans) for k,x,z,y,h,nx,nz,scans in entries}
    log=(qa/("probe"+tag)/"engine.log").read_text("utf-8-sig")
    paving={tuple(row[:3]):row[4] for row in read(log,"door paving")}
    slots={}
    for k,i,f,j,door,x,z,y,w,h in bays:
        key=door_key(k,x,z,y,h)
        if not door or key not in live:continue
        nx,nz,scans=live[key]
        a,b=x+nx*.325,z+nz*.325
        if not (768<=a-scene.x<816 and 768<=b-scene.z<816):continue
        start,end=rings[k][i-1],rings[k][i]
        length=math.dist(start,end)
        dx,dz=[(q-p)/length for p,q in zip(start,end)]
        delta=[]
        for side,hit in zip((-1,-.5,0,.5,1),paving[k,i,j],strict=True):
            offset=side*(w/2-.31)
            level=scene.at(a+dx*offset,b+dz*offset)
            delta.append(None if hit is None else hit[0]+y-h/2-level)
        for t,ray in zip((.46,.85,1.22),scans,strict=True):
            delta.append(None if ray[0] is None else ray[0]-scene.at(x+nx*t,z+nz*t))
        slots[f"{k}/{i}/{j}"]=dict(errors_m=delta,sill=y-h/2,x=x,z=z)
    return meta,slots


def audit(tag):
    before,original=heights("W660C94")
    after,current=heights(tag)
    verify(original.keys()==current.keys() and len(current)==8 and
           before["terrain"]==after["terrain"] and before["parcels"]==after["parcels"],"tile changed")
    issue=set()
    errors=[]
    for key,old in original.items():
        now=current[key]
        verify(all(old[t]==now[t] for t in ("sill","x","z")),("door moved",key))
        if any(v is None or abs(v)>.001 for v in old["errors_m"]):issue.add(key)
        verify(all(v is not None and abs(v)<.001 for v in now["errors_m"]),("surface mismatch",key,now))
        errors.extend(map(abs,now["errors_m"]))
    verify(issue=={"1161/2/3","1161/3/0"},"baseline")
    report=dict(before=before,after=after,original=original,current=current,count=len(errors),peak_m=max(errors))
    path=game/"docs/v660"/f"terrain-steps-{tag}.json"
    if path.exists():verify(json.loads(path.read_bytes())==report,"preserve terrain report")
    else:
        with path.open("x",encoding="utf-8") as file:json.dump(report,file,indent=2)
    print(tag,len(errors),max(errors))


class TerrainTests(unittest.TestCase):
    def test_triangle_not_bilinear_and_negative_origin(self):
        data=struct.pack("<4i",-2,-3,2,2)+b"".join(struct.pack("<fff",v,99,1) for v in (0,1,2,0))
        ground=Ground(data)
        self.assertEqual(ground.at(-1.5,-2.5),0)
        self.assertEqual(ground.at(-1.25,-2.75),.5)
        self.assertEqual(ground.at(-1.75,-2.25),1)
        with self.assertRaises(ValueError):ground.at(-2.01,-2.4)
        with self.assertRaises(ValueError):Ground(data[:-1])


if __name__=="__main__":
    audit(*sys.argv[1:])
