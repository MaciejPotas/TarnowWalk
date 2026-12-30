"""Verify the cut, the local landing and the unchanged neighbouring approach profiles."""
import json
import math
import struct
import sys
import unittest
from access_index import survey
from buildings import digest,game,qa,verify
from sill_grades import triangle,slope
from tarnovia_bank import cut,generate
from test_terrain_steps import Ground
from test_west_survey import read


SLOT=("DD3D",10,1)
NAME="DD3D/10/1"
DEPTHS=(.52,.70,.92,1.22,1.55,1.85)


def profiles(rows):
    results={}
    for k,i,j,group in rows:
        key=f"{k}/{i}/{j}"
        verify(key not in results and len(group)==len(DEPTHS),key)
        path=[]
        for (depth,names,probes),expected in zip(group,DEPTHS,strict=True):
            verify(abs(depth-expected)<.00001 and len(probes)==5 and len(names)==len(set(names)),key)
            for hit in probes:
                if hit is None:continue
                y,ny,ground,contacts=hit
                verify(-.611<=y<=.501 and abs(ny)<=1.001 and
                       all(type(index) is int and 0<=index<len(names) for index in [ground,*contacts]),key)
            path.append(dict(distance=expected,free=sum(bool(p and not p[3]) for p in probes),
                             level=sum(bool(p and not p[3] and p[1]>=.93 and abs(p[0])<=.23) for p in probes),
                             centre=probes[2],surfaces=names))
        results[key]=path
    return results


def audit(tag):
    root=qa/tag
    base=root/"snapshot/game/v660"
    sources=json.loads((root/"manifest.json").read_bytes())["source"]
    for name in ("terrain.bin","tarnovia_bank.json"):
        verify(digest(base/name)==sources["v660/"+name],name)
    terrain=bytearray((base/"terrain.bin").read_bytes())
    verify(terrain==(qa/"W660C98/snapshot/game/v660/terrain.bin").read_bytes(),"changed survey")
    scene=Ground(terrain)
    changes=json.loads((base/"tarnovia_bank.json").read_bytes())
    verify(changes==generate() and len(changes)==28,"unexplained changes to hotel cut")
    original={(i,j):cut(i,j,scene.at(i,j)) for i in range(-759,-746) for j in range(297,310)}
    now=original.copy()
    for i,j,old,new in changes:
        address=16+12*((j-scene.z)*scene.w+i-scene.x)
        _,street,surface=struct.unpack_from("<fff",terrain,address)
        verify(abs(original[i,j]-old)<.00001 and abs(new-old)<=.500001 and street< -6 and surface>=0
               and math.dist((i,j),(-753.09,302.768))<4.26,("bad point",i,j))
        now[i,j]=new
    for (i,j),value in now.items():
        struct.pack_into("<f",terrain,16+12*((j-scene.z)*scene.w+i-scene.x),value)
        for offset in (.25,.75):
            face=triangle(i+offset,j+1-offset)
            if all(p in now for p in face):
                verify(slope(face,now)<=max(.41,slope(face,original))+.016,("steeper bank",face))
    rings,cells,bays,entries,_,_,meta=survey(tag)
    old,planes,openings,*_=survey("W660C98")
    verify((rings,cells,bays)==(old,planes,openings),"changed building geometry")
    log=(qa/("probe"+tag)/"engine.log").read_text("utf-8-sig")
    verify(read(log,"bank landing")==[[len(changes)]],"missing landing")
    docs=game/"docs/v660"
    before,current=[json.loads((docs/f"stances-{t}.json").read_bytes()) for t in ("W660C98",tag)]
    verify(current["pck"]==meta["pck"],"different export")
    pending=set(before["pavement"]["for_review"])
    from test_grand_wall import resolve_stairs
    expected=pending-{NAME}
    resolve_stairs(root,current,expected)
    verify(set(current["pavement"]["for_review"])==expected,"unexpected change in stance list")
    approach=profiles(read(log,"door approach"))
    verify(pending<=approach.keys(),"missing profiles")
    [(_,_,_,_,_,x,z,y,w,h)]=[r for r in bays if (r[0],r[1],r[3])==SLOT and r[4]]
    [(nx,nz)]=[c[8:10] for c in cells if tuple(c[:2])==SLOT[:2]]
    a,b=rings["DD3D"][9:11]
    dx,dz=[(q-p)/math.dist(a,b) for p,q in zip(a,b)]
    [near]=[r[4] for r in read(log,"door paving") if tuple(r[:3])==SLOT]
    [outer]=[r[3] for r in read(log,"door approach") if tuple(r[:3])==SLOT]
    errors=[]
    for depth,_,hits in [[.325,[],near],*outer]:
        for lateral,ray in zip((-1,-.5,0,.5,1),hits,strict=True):
            offset=lateral*(w*.5-.31)
            u,v=x+nx*depth+dx*offset,z+nz*depth+dz*offset
            verify(ray is not None,("no ground",depth,lateral))
            if depth==.325 or (lateral==0 and depth<1.6):
                verify(not ray[3] and ray[1]>=.93 and abs(ray[0])<=.23,("unusable landing",depth,lateral,ray))
            errors.append(abs(scene.at(u,v)-y+h*.5-ray[0]))
    verify(max(errors)<.001,("physical height mismatch",max(errors)))
    def spread(rows):return max(p[0] for p in rows)-min(p[0] for p in rows)
    result=dict(**meta,changed=len(changes),max_error_m=max(errors),
                before_m=spread(before["pavement"]["for_review"][NAME]),after_m=spread(near),
                checks={name:approach[name] for name in sorted(pending)})
    receipt=docs/f"bank-{tag}.json"
    if receipt.exists():verify(json.loads(receipt.read_bytes())==result,"changed receipt")
    else:
        with receipt.open("x",encoding="utf-8") as f:json.dump(result,f,indent=2)
    print(tag,len(errors),max(errors),result["before_m"],result["after_m"])
    for name,path in result["checks"].items():print(name,[p["free"] for p in path],[p["level"] for p in path])


class ApproachTests(unittest.TestCase):
    def test_depths_and_collisions(self):
        hits=[None,[0,1,0,[]],[.25,1,0,[]],[0,1,0,[1]],[0,.7,0,[]]]
        group=[[d,["step","wall"],hits] for d in DEPTHS]
        [sample]=profiles([["A",1,2,group]]).values()
        self.assertEqual((sample[0]["free"],sample[0]["level"]),(3,1))
        for bad in (group[:-1],group[::-1]):
            with self.assertRaises(ValueError):profiles([["A",1,2,bad]])
        hits[1][2]=-1
        with self.assertRaises(ValueError):profiles([["A",1,2,group]])

    def test_hotel_edge(self):
        self.assertEqual(cut(-753,302,-14),-14)
        self.assertLess(cut(-753,302,-10),-10)
        self.assertEqual(cut(-753,280,-10),-10)


if __name__=="__main__":
    audit(*sys.argv[1:])
