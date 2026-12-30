"""Verify the paired physical walls from the raw Godot log and package plan."""
import json
import math
import re
import sys

from buildings import digest, game, qa, rows, unique, verify


def validate(key,index,record,polygons):
    owner=record["owner"]
    match=re.fullmatch(r"OldTownEast/(Shell|Lot|MarketWing)_(\w+)",owner)
    verify(match and match[2]!=key,(key,owner))
    partner=match[2]
    j=record["edge"]
    p,q=polygons[key],polygons[partner]
    verify(0<=index<len(p) and 0<=j<len(q),(key,index,j))
    a,b=p[index-1],p[index]
    u,v=q[j-1],q[j]
    error=min(max(math.dist(a,u),math.dist(b,v)),max(math.dist(a,v),math.dist(b,u)))
    verify(error<=.008 and abs(error-record["error"])<.0001 and math.dist(a,b)>=1,(key,index))
    data=record["data"]
    verify(len(data)==19 and [r[0] for r in data]==list(range(1,20)),key)
    verify({row[1] for row in data} in ({1},{-1}),(key,"opposite interiors"))
    largest=0.
    for _,_,y,levels in data:
        verify(math.isfinite(y) and len(levels)==5,key)
        for pair in levels:
            verify(len(pair)==2 and all(0<=value<=.009 for value in pair),(key,pair))
            largest=max(largest,*pair)
    verify(record["valid"] is True,(key,index,"invalid wall"))
    return dict(id=key,edge=index,owner=owner,paired_edge=j,length_m=math.dist(a,b),
                casts=190,maximum_deviation_m=largest)


def audit(tag):
    verify(re.fullmatch(r"W660C\d+",tag),"version")
    root=qa/tag
    plan=root/"snapshot/game/v660/parcels.json"
    manifest=json.loads((root/"manifest.json").read_bytes())
    sha=digest(root/"unpacked/TarnowWalk.pck")
    probe=qa/("probe"+tag)
    verify(sha==manifest["files"]["TarnowWalk.pck"]==(probe/"pck.sha256").read_text().strip(),tag)
    verify(digest(plan)==manifest["source"]["v660/parcels.json"],"different footprints")
    lots=unique(rows(probe/"parcels.jsonl"))
    polygons={r[0]:r[1] for r in json.loads(plan.read_bytes())}
    checks=[]
    seen=set()
    rejected=[]
    for line in (probe/"engine.log").read_text(encoding="utf-8-sig").splitlines():
        if not line.startswith("TW660 joint "):
            continue
        _,_,key,edge,raw=line.split(" ",4)
        index=int(edge)
        verify((key,index) not in seen,(key,index))
        seen.add((key,index))
        record=json.loads(raw)
        if not record["valid"]:
            rejected.append([key,index])
            continue
        wall=validate(key,index,record,polygons)
        verify(index not in lots[key]["unverified_edges"],wall)
        verify(lots[key]["verified_bodies"].get(record["owner"]+":shared:"+str(record["edge"]))==1,wall)
        checks.append(wall)
    verify(seen,"missing joint log")
    return dict(tag=tag,pck=sha,checks=checks,rejected=rejected,casts=sum(r["casts"] for r in checks))


if __name__=="__main__":
    result=audit(sys.argv[1])
    target=game/"docs/v660"/("shared-"+result["tag"]+".json")
    body=json.dumps(result,indent=2)+"\n"
    if target.exists():
        verify(target.read_text(encoding="utf-8")==body,"retain evidence")
    else:
        target.write_text(body,encoding="utf-8")
    print(result["tag"],len(result["checks"]),result["casts"],result["rejected"])
