"""Reconcile a frozen Krakowska replay with the two physical car bodies."""
import ast
import json
import math
import sys
import unittest

from buildings import digest,game,qa,verify


def axes(yaw):
    return complex(math.cos(yaw),-math.sin(yaw)),complex(-math.sin(yaw),-math.cos(yaw))


def dot(u,v):
    return (u*v.conjugate()).real


def gap(first,second):
    """Signed separation on the best separating axis of two oriented boxes."""
    p,a,w,h=first
    q,b,u,v=second
    frame=(*axes(a),*axes(b))
    return max(abs(dot(q-p,axis))-sum(abs(dot(axis,n))*r for n,r in zip(frame,(w,h,u,v)))
               for axis in frame)


def dimensions(profile):
    # Match the chassis boxes in mobility.gd, excluding visual mirror tips.
    return (profile[0]-.03)/2,(profile[2]-.025)/2


def read(path):
    return [json.loads(line) for line in path.read_bytes().splitlines() if line.endswith(b"}")]


def audit(version="95"):
    root=qa/"streets"
    prior=root/"86/bin/cc1903b2d5403f"
    run={"95":"65246e45dd2d68","97":"10f7751b4d67f3"}[version]
    staged=root/"prefix"/version/"bin"/run
    campaign=(prior/"campaign.txt").read_text().strip()
    verify(campaign=="1798602624658213900" and (staged/"source_campaign.txt").read_text().strip()==campaign,
           "wrong campaign")
    source=root/"campaigns"/campaign/"src"
    ref,new=[json.loads((d/"manifest.json").read_bytes()) for d in (prior,staged)]
    origin=json.loads((staged/"prefix_source.json").read_bytes())
    verify(ref["direction"]==new["direction"]=="reverse" and ref["files"]==new["files"] and
           ref["revision"]==new["revision"] and origin["run"]==prior.relative_to(root).as_posix()
           and ref["test_revision"]==origin["original_pilot"] and
           origin["driver"]==digest(staged/"pilot.gd") and origin["driver"][:16]==new["test_revision"],
           "production or driver mismatch")
    previous,pilot=[json.loads((d/"pilot.json").read_bytes()) for d in (prior,staged)]
    verify(previous[:244]==pilot and len(pilot)==244 and pilot[-1][:3]==["172991299","Krakowska","car"],
           "route order")
    left,right=read(prior/"routes.jsonl")[:244],read(staged/"routes.jsonl")
    verify(len(left)==len(right)==244 and
           all((a["id"],a["mode"])==(b["id"],b["mode"])==(c[0],c[2])
               for a,b,c in zip(left,right,pilot)),"missing trial")
    changed=[]
    for r in right:
        name=r["id"]+"-"+r["mode"]+".jsonl"
        verify(name==r["trace"],"trace name")
        if digest(prior/name)!=digest(staged/name):changed.append(name)
    for name in ("v660/start.gd","v660/models.gd","v660/mobility.gd"):
        verify(digest(source/name)==ref["files"][name],name)
    parking=(source/"v660/start.gd").read_text("utf8").split("const PARK=")[1].split("]]")[0]+"]]"
    profiles=(source/"v660/models.gd").read_text("utf8").split("const PROFILES = ")[1].splitlines()
    models=[ast.literal_eval(line.strip().rstrip(",")) for line in profiles[1:9]]
    x,_,z,yaw,index=ast.literal_eval(parking)[2]
    parked=(complex(x,z),yaw,*dimensions(models[index]))
    verify(left[-1]["last_collider"]==f"Car_03_{index}" and left[-1]["issue"]=="STUCK","original jam")
    def summary(folder,record):
        samples=read(folder/record["trace"])
        verify(len(samples)>1 and all(r["model"]==0 for r in samples),"wrong active car")
        distances=[gap((complex(r["position"][0],r["position"][2]),r["yaw"],*dimensions(models[0])),parked)
                   for r in samples]
        return dict(status=record["status"],contacts=record["contacts"],issue=record["issue"],
                    progress=record["furthest_m"],gap_m=min(distances),
                    offsets=sorted({round(r["lane"],3) for r in samples}),
                    trace=digest(folder/record["trace"]))
    data=dict(campaign=campaign,revision=ref["revision"],original=summary(prior,left[-1]),
              replay=summary(staged,right[-1]),driver=origin["driver"],cases=len(right),
              changed_traces=changed,failures=[r["trace"] for r in right if r["status"]!="PASS"])
    data["isolated_recovery"]=not data["failures"] and changed==[right[-1]["trace"]] and (
        data["replay"]["contacts"]==0 and data["replay"]["gap_m"]>.15)
    out=game/f"docs/v660/prefix-W660C{version}.json"
    if out.exists():verify(json.loads(out.read_bytes())==data,"keep original replay")
    else:
        with out.open("x",encoding="utf-8") as file:json.dump(data,file,indent=2)
    print(data["isolated_recovery"],len(changed),data["original"],data["replay"])


class ParkingTests(unittest.TestCase):
    def test_separation_handles_rotation_and_overlap(self):
        car=(0j,0,1,2)
        self.assertAlmostEqual(gap(car,(2.3+0j,0,1,2)),.3)
        self.assertAlmostEqual(gap(car,(2.3+0j,math.pi/2,1,2)),-.7)
        self.assertAlmostEqual(gap(car,(4j,0,1,2)),0)
        self.assertAlmostEqual(gap(car,(2+2j,math.pi/4,1,2)),gap((2+2j,math.pi/4,1,2),car))


if __name__=="__main__":
    audit(*sys.argv[1:])
