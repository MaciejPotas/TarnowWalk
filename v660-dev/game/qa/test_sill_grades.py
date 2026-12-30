"""Audit local public landing changes against the C96 survey and live collision heights."""
import json
import math
import struct
import sys
import unittest

from access_index import door_key,survey
from buildings import digest,game,qa,verify
from sill_grades import SLOTS,fit,generate,slope,triangle
from test_terrain_steps import Ground
from test_west_survey import read


def audit(tag):
    rings,cells,bays,entries,_,_,meta=survey(tag)
    old,planes,openings,*_=survey("W660C96")
    verify(rings==old and cells==planes and bays==openings,"building moved")
    root=qa/tag
    sources=json.loads((root/"manifest.json").read_bytes())["source"]
    plan=root/"snapshot/game/v660"
    for name in ("terrain.bin","threshold_grades.json"):
        verify(digest(plan/name)==sources["v660/"+name],name)
    data=bytearray((plan/"terrain.bin").read_bytes())
    verify(data==(qa/"W660C96/snapshot/game/v660/terrain.bin").read_bytes(),"changed source grid")
    terrain=Ground(data)
    corrections=json.loads((plan/"threshold_grades.json").read_bytes())
    verify(corrections==generate(),"different from independently fitted landings")
    count=0
    for steps in corrections.values():
        for x,z,original,target in steps:
            i=16+12*((z-terrain.z)*terrain.w+x-terrain.x)
            level,street,surface=struct.unpack_from("<fff",data,i)
            verify(abs(level-original)<.00001 and abs(target-original)<.341 and street< -6 and surface>=0,
                   ("unexpected edit",x,z))
            struct.pack_into("<f",data,i,target)
            count+=1
    log=(qa/("probe"+tag)/"engine.log").read_text("utf-8-sig")
    verify(read(log,"graded landings")==[[len(corrections),count]],"unapplied changes")
    paving={tuple(r[:3]):r[4] for r in read(log,"door paving")}
    paths={door_key(k,x,z,y,h):(nx,nz,scans) for k,x,z,y,h,nx,nz,scans in entries}
    checks={}
    for k,i,f,j,door,x,z,y,w,h in bays:
        name=f"{k}/{i}/{j}"
        if not door or name not in SLOTS:continue
        nx,nz,scans=paths[door_key(k,x,z,y,h)]
        a,b=rings[k][i-1],rings[k][i]
        dx,dz=[(q-p)/math.dist(a,b) for p,q in zip(a,b)]
        errors=[]
        probes=paving[k,i,j]
        for t,ray in zip((-1,-.5,0,.5,1),probes,strict=True):
            verify(ray and not ray[3] and ray[1]>=.93 and abs(ray[0])<=.23,("stance",name,t,ray))
            u,v=x+nx*.325+dx*t*(w*.5-.31),z+nz*.325+dz*t*(w*.5-.31)
            errors.append(abs(terrain.at(u,v)-ray[0]-y+h/2))
        for t,scan in zip((.46,.85,1.22),scans,strict=True):
            verify(scan[0] is not None,("missing approach",name))
            errors.append(abs(terrain.at(x+nx*t,z+nz*t)-scan[0]))
        verify(max(errors)<.001,("collision level",name,errors))
        checks[name]=dict(max_error_m=max(errors),min_normal_y=min(hit[1] for hit in probes),
                          threshold_offsets_m=[hit[0] for hit in probes])
    verify(checks.keys()==SLOTS,"incomplete landing verification")
    docs=game/"docs/v660"
    baseline,current=[json.loads((docs/f"stances-{t}.json").read_bytes()) for t in ("W660C96",tag)]
    verify(current["pck"]==meta["pck"],"different export")
    pending=set(baseline["pavement"]["for_review"])-SLOTS
    if "v660/tarnovia_bank.json" in sources:
        from test_tarnovia_bank import audit as check_bank, NAME
        check_bank(tag)
        pending.remove(NAME)
        from test_grand_wall import resolve_stairs
        resolve_stairs(root,current,pending)
    verify(set(current["pavement"]["for_review"])==pending,"unexplained changes elsewhere")
    report=dict(**meta,vertices=count,checks=checks,pending=sorted(pending))
    path=docs/f"sill-grades-{tag}.json"
    if path.exists():verify(json.loads(path.read_bytes())==report,"preserve previous audit")
    else:
        with path.open("x",encoding="utf-8") as file:json.dump(report,file,indent=2)
    print(tag,count,len(checks),len(pending),max(q["max_error_m"] for q in checks.values()))


class GradeTests(unittest.TestCase):
    def test_ramp_and_protected_road(self):
        points=[(x,.45) for x in (-.4,-.2,0,.2,.4)]
        def land(x,z):return .46*x,-20,0
        rows=fit(land,(0,.45),points,0.)
        heights={(i,j):land(i,j)[0] for i in range(-5,6) for j in range(-5,6)}
        for i,j,base,target in rows:
            self.assertLessEqual(abs(base-target),.341)
            heights[i,j]=target
        self.assertTrue(all(slope(triangle(*point),heights)<.365 for point in points))
        for surface in (lambda x,z:(.46*x,-2,0),lambda x,z:(.46*x,-20,-1)):
            with self.assertRaises(ValueError):fit(surface,(0,.45),points,0.)


if __name__=="__main__":
    audit(*sys.argv[1:])
