"""Reconcile wide casts with the stricter per-edge collision survey."""
import json
import math
import re
import sys
from collections import Counter

from buildings import digest, game, qa, rows, unique, verify


def verify_passage(samples):
    verify(len(samples)==19 and all(len(r)==3 for r in samples),"Basztowa sampling")
    heights=[]
    step=0
    for i,row in enumerate(samples):
        for j,sample in enumerate(row):
            verify(sample is not None,("no ground",i,j))
            y,normal,headroom,clear=sample
            verify(math.isfinite(y) and .93<=normal<=1.001 and clear==[True,True],("passage",i,j))
            if 2<=i<=16:
                verify(headroom is not None and 2.7<=headroom<=4.1,("low or missing soffit",i,j))
                heights.append(headroom)
            if i:
                step=max(step,abs(y-samples[i-1][j][0]))
    verify(step<=.16,("passage step",step))
    return dict(stations=19,lanes=3,clear_rays=114,roof_samples=len(heights),
                min_height=min(heights),max_height=max(heights),max_step=step)


def classify(key,stations):
    verify(len(stations)==3 and all(len(pair)==2 for pair in stations),"edge samples")
    hits=[ray for pair in stations for ray in pair if ray is not None]
    for offset,normal,owner in hits:
        verify(abs(offset)<=1.481 and 0<=normal<=1 and owner,"invalid cast")
    if key in ("osm-1032365459","osm-1225949162"):
        return "open shelter"
    if not hits:
        return "no surface in search range"
    if len(hits)!=6 or len({h[2] for h in hits})!=1 or any(h[1]<.98 for h in hits):
        return "partial or multiple surfaces"
    owner=hits[0][2]
    if owner.startswith(("OldTownEast/Lot_","OldTownEast/Shell_","OldTownEast/MarketWing_")) and not owner.endswith("_"+key):
        return "neighbouring body"
    if all(abs(h[0])>.176 for h in hits):
        return "surface outside tolerance"
    return "check ownership and alignment"


def report(tag):
    verify(re.fullmatch(r"W660C\d+",tag),"version")
    folder=qa/("probe"+tag)
    sha=(folder/"pck.sha256").read_text().strip()
    verify(sha==digest(qa/tag/"unpacked/TarnowWalk.pck"),"different package")
    lots=unique(rows(folder/"parcels.jsonl"))
    verify(len(lots)==985,"incomplete survey")
    log=(folder/"engine.log").read_text(encoding="utf-8-sig").splitlines()
    tracks,=[json.loads(line.split("basztowa ")[1]) for line in log if line.startswith("TW660 basztowa ")]
    profiles={}
    for line in log:
        if line.startswith("TW660 edge "):
            key,values=line[len("TW660 edge "):].split(" ",1)
            verify(key in lots and key not in profiles,key)
            profiles[key]=json.loads(values)
    gaps=[]
    for key,lot in lots.items():
        verify(lot["direct_contacts"]+len(lot["unverified_edges"])==lot["samples"],key)
        for edge in lot["unverified_edges"]:
            probes=profiles[key][str(edge)]
            gaps.append(dict(id=key,edge=edge,reason=classify(key,probes),measurements=probes))
    return dict(tag=tag,pck=sha,log_sha256=digest(folder/"engine.log"),
                basztowa=verify_passage(tracks),unresolved_buildings=len({r["id"] for r in gaps}),
                total=len(gaps),reasons=dict(Counter(r["reason"] for r in gaps)),edges=gaps)


if __name__=="__main__":
    result=report(sys.argv[1])
    target=game/"docs/v660"/("edges-"+result["tag"]+".json")
    body=json.dumps(result,ensure_ascii=False,indent=2)+"\n"
    if target.exists():
        verify(target.read_text(encoding="utf-8")==body,"retain existing survey")
    else:
        target.write_text(body,encoding="utf-8")
    print({k:v for k,v in result.items() if k!="edges"})
