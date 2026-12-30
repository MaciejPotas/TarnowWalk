"""Predict actual offsets at all three OSM stations from registered corners."""
import json
import math
import re
import sys
import unittest

from buildings import digest,game,qa,rows,unique,verify
from edge_report import report
from mesh_audit import surfaces
from test_gallery import check_gallery
from test_pavilions import check_sites
from test_pavilions import measured_rings
from test_west_aliases import area,overlap


def offsets(poly,index,other):
 a,b=poly[index-1],poly[index]
 length=math.dist(a,b)
 sign=1 if sum(x*poly[i-1][1]-z*poly[i-1][0]for i,(x,z) in enumerate(poly))>0 else -1
 nx,nz=sign*(a[1]-b[1])/length,sign*(b[0]-a[0])/length
 results=[]
 for fraction in [.25,.5,.75]:
  x=a[0]+(b[0]-a[0])*fraction
  z=a[1]+(b[1]-a[1])*fraction
  hits=[]
  for j,d in enumerate(other):
   c=other[j-1]
   dx,dz=d[0]-c[0],d[1]-c[1]
   det=nz*dx-nx*dz
   if abs(det)<.00001:continue
   u=((x-c[0])*nz-(z-c[1])*nx)/det
   if not 0<=u<=1:continue
   t=(c[0]+u*dx-x)*nx+(c[1]+u*dz-z)*nz
   hits.append((abs(t),t,j))
  verify(hits,"disconnected mapped edge")
  results.append(min(hits)[1:])
 return results
yard="osm-1034601500"
art="osm-913610792"
east="osm-213811558"


def compare(poly,index,other,owner,signals):
    predicted=offsets(poly,index,other)
    verify(len(signals)==len(predicted)==3,"station count")
    result=[]
    for (delta,segment),hit in zip(predicted,signals):
        verify(hit and hit[2]=="OldTownEast/Lot_"+owner and hit[1]>.99 and
               abs(hit[0]-delta)<.00055,"unmatched contact on "+owner)
        result.append(dict(segment=segment,predicted_m=delta,actual_m=hit[0]))
    return dict(owner=owner,stations=result,intersection_m2=overlap(poly,other),
                larger_fraction=overlap(poly,other)/max(area(poly),area(other)))


def audit(tag):
    verify(re.fullmatch(r"W660C[0-9]+",tag),"revision")
    doc=game/"docs/v660"
    probe=qa/("probe"+tag)
    source=qa/tag/"snapshot/game/v660"
    meta=json.loads((qa/tag/"manifest.json").read_bytes())
    raw=report(tag)
    verify(raw==json.loads((doc/f"edges-{tag}.json").read_bytes()) and
           meta["files"]["TarnowWalk.pck"]==raw["pck"],"mixed edge records")
    for f in ["aliases.json","parcels.json"]:
        verify(digest(source/f)==meta["source"]["v660/"+f],"changed "+f)
    p={k:ring for k,ring,*rest in json.loads((source/"parcels.json").read_bytes())}
    lots=unique(rows(probe/"parcels.jsonl"))
    log=(probe/"engine.log").read_text(encoding="utf-8-sig")
    data=surfaces(probe,log)
    check_gallery(data,log,p,lots)
    check_sites(data,log,p,lots)
    verify(json.loads((source/"aliases.json").read_bytes())[east]=="E16D","alias changed")
    for key in ["E16D","E16E"]:
        r=lots[key]
        verify(r["direct_contacts"]==r["samples"]==r["ground"] and not r["issues"]
               and r["verified_bodies"]=={"OldTownEast/Lot_"+key:r["samples"]},key)
    gallery=[p["DDDE"][i] for i in [0,20,19,18,17,16,15]]+p[art][5:]
    cases=[(east,8,[("E16E",p["E16E"]),("E16D",p["E16D"])]),
           (east,12,[("E16D",p["E16D"])]*2),(art,5,[(art,gallery)]*2),
           (yard,2,[(yard,measured_rings(p)[yard])]*2)]
    result=[]
    for k,index,targets in cases:
        row,=[r for r in raw["edges"] if (r["id"],r["edge"])==(k,index)]
        hits=row["measurements"]
        verify(all(len(pair)==2 for pair in hits),"both directions required")
        records=[compare(p[k],index,ring,name,[pair[i] for pair in hits])
                 for i,(name,ring) in enumerate(targets)]
        result.append(dict(source=k,edge=index,directions=records))
    return dict(tag=tag,pck=raw["pck"],raw_count=raw["total"],profiles=result,
                note="Diagnostics only. All source discrepancies and pending reviews retained.")


class MappedTests(unittest.TestCase):
    def test_require_owner_sign_and_every_station(self):
        shape=[[0,0],[0,2],[3,2],[3,0]]
        other=[[.2,0],[.2,2],[3,2],[3,0]]
        hits=[[-.2,1.,"OldTownEast/Lot_X"]]*3
        self.assertEqual(len(compare(shape,1,other,"X",hits)["stations"]),3)
        self.assertRaises(ValueError,compare,shape,1,other,"X",hits[:-1])
        for bad in [None,[.2,1.,"OldTownEast/Lot_X"],[-.2,1.,"OldTownEast/Lot_Y"]]:
            self.assertRaises(ValueError,compare,shape,1,other,"X",hits[:2]+[bad])


if __name__=="__main__":
    result=audit(sys.argv[1])
    path=game/"docs/v660"/("mapped-"+result["tag"]+".json")
    text=json.dumps(result,indent=2)+"\n"
    if path.exists():verify(path.read_text(encoding="utf8")==text,"preserve earlier evidence")
    else:path.write_text(text,encoding="utf8")
    print(result["tag"],len(result["profiles"]),"mapped edges")
