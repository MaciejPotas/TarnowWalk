"""Audit overlapping registrations without editing either footprint or its raw score."""
import json
import re
import sys
import unittest

from buildings import digest, game, qa, rows, unique, verify
from mesh_audit import surfaces, section

SITES={
    "osm-221182520":("D749",797,[8,9,10,11,12],[8]),
    "osm-221183206":("0F02",695,[0,8],[0,8,9]),
    "osm-221182652":("CEA2",597,[8,9,10],[9,10,11]),
}


def area(poly):
    return abs(sum(poly[i-1][0]*v[1]-poly[i-1][1]*v[0] for i,v in enumerate(poly)))*.5


def spans(ring,z):
    pts=[]
    for i,(x1,z1) in enumerate(ring):
        x0,z0=ring[i-1]
        if (z0<=z<z1) or (z1<=z<z0):
            pts.append(x0+(z-z0)*(x1-x0)/(z1-z0))
    verify(len(pts)%2==0,"odd scan line")
    pts.sort()
    return list(zip(pts[::2],pts[1::2]))


def overlap(a,b):
    # All endpoints and crossings divide the two simple polygons into
    # strips with linear intersection width. The midpoint rule is exact.
    cuts={z for _,z in a+b}
    for i,(x,y) in enumerate(a):
        u,v=a[i-1][0]-x,a[i-1][1]-y
        for j,(s,t) in enumerate(b):
            w,h=b[j-1][0]-s,b[j-1][1]-t
            det=u*h-v*w
            if abs(det)<1e-12:continue
            r=((s-x)*h-(t-y)*w)/det
            q=((s-x)*v-(t-y)*u)/det
            if 0<r<1 and 0<q<1:cuts.add(y+r*v)
    result=0.
    cuts=sorted(cuts)
    for lo,hi in zip(cuts,cuts[1:]):
        z=(lo+hi)*.5
        for x0,x1 in spans(a,z):
            for x2,x3 in spans(b,z):
                result+=(hi-lo)*max(0.,min(x1,x3)-max(x0,x2))
    return result


def audit(tag):
    verify(re.fullmatch(r"W660C[0-9]+",tag),"revision")
    docs=game/"docs/v660"
    folder=qa/("probe"+tag)
    source=qa/tag/"snapshot/game/v660"
    meta=json.loads((qa/tag/"manifest.json").read_bytes())
    raw=json.loads((docs/f"edges-{tag}.json").read_bytes())
    log=folder/"engine.log"
    verify(meta["revision"]==raw["tag"]==tag and digest(log)==raw["log_sha256"] and
           (folder/"pck.sha256").read_text().strip()==meta["files"]["TarnowWalk.pck"]==raw["pck"],"mixed export")
    for filename in ["aliases.json","parcels.json"]:
        verify(digest(source/filename)==meta["source"]["v660/"+filename],"changed geometry inputs")
    aliases=json.loads((source/"aliases.json").read_bytes())
    rings={k:ring for k,ring,*rest in json.loads((source/"parcels.json").read_bytes())}
    lots=unique(rows(folder/"parcels.jsonl"))
    data=surfaces(folder,log.read_text(encoding="utf-8-sig"))
    result={}
    for osm,(mapped,tile,expected,edges) in SITES.items():
        verify(aliases.get(osm)==mapped,"changed building identity")
        gaps=sorted(r["edge"] for r in raw["edges"] if r["id"]==osm)
        verify(gaps==expected and sorted(lots[osm]["unverified_edges"])==expected,"changed original measurements")
        lot=lots[mapped]
        verify(lot["direct_contacts"]==lot["samples"]==lot["ground"] and not lot["issues"]
               and not lot["unverified_edges"],"missing canonical wall")
        a,b=rings[osm],rings[mapped]
        common=overlap(a,b)
        ratio=common/max(area(a),area(b))
        reference={"D749":751.170,"0F02":161.173,"CEA2":539.338}
        verify(abs(common-reference[mapped])<.002,"changed footprint intersection")
        profiles=[section(data,"Krakowska/wall650_"+str(tile),"wall",b,e,
                          [-8.,-7.5,-7.,-6.,-5.,-4.,-3.,-2.]) for e in edges]
        result[osm]=dict(mapped=mapped,osm_edges=gaps,canonical_edges=edges,
                         canonical_contacts=lot["direct_contacts"],area_osm=area(a),
                         area_mapped=area(b),overlap_m2=common,larger_fraction=ratio,profiles=profiles)
    return dict(tag=tag,pck=raw["pck"],raw_count=raw["total"],sites=result,
                note="Two inventories per site. Keep raw OSM gaps and independent visual review open.")


class OverlapTests(unittest.TestCase):
    def test_intersecting_and_reversed(self):
        a=[[0,0],[4,0],[4,4],[0,4]]
        b=[[-1,2],[2,5],[5,2],[2,-1]]
        self.assertAlmostEqual(overlap(a,b),14.)
        self.assertAlmostEqual(overlap(b[::-1],a),14.)
        self.assertAlmostEqual(overlap(a,a),16.)
        self.assertAlmostEqual(overlap(a,[[x+4,y] for x,y in a]),0.)

    def test_concave_notch(self):
        a=[[0,0],[6,0],[6,4],[4,4],[4,1],[2,1],[2,4],[0,4]]
        b=[[1,2],[5,2],[5,5],[1,5]]
        self.assertAlmostEqual(overlap(a,b),4.)


if __name__=="__main__":
    tag=sys.argv[1]
    result=audit(tag)
    dest=game/"docs/v660"/f"aliases-{tag}.json"
    text=json.dumps(result,ensure_ascii=False,indent=2)+"\n"
    if dest.exists():verify(dest.read_text(encoding="utf8")==text,"retain earlier evidence")
    else:dest.write_text(text,encoding="utf8")
    for k,v in result["sites"].items():
        print(k,v["mapped"],v["larger_fraction"],sum(p["count"] for p in v["profiles"]),
              max(p["peak_m"] for p in v["profiles"]))
