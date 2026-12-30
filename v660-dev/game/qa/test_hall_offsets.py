"""Reconcile the three northern map edges with the exported hall and tower."""
import json
import math
import sys
import unittest
from buildings import digest,game,qa,verify
from edge_report import report
from mesh_audit import surfaces,triangles
from test_drum_offsets import elevation,crossing


SITE="Rynek/Town Hall D7D1"
TOWER="OldTownEast/HallTowerCore"
MAIN="Rynek/Market walls"
BASE=6.47157


def tower_side(x,z,nx,nz):
    # World-space plane of the east side of the tower's rectangular core.
    theta=math.atan2(.365,.931)
    c,s=math.cos(theta),math.sin(theta)
    x,z=x-232.175,z+85.438
    verify(nx*c-nz*s>.99,"tower normal")
    offset=(4.406/2-x*c+z*s)/(nx*c-nz*s)
    along=-(x+offset*nx)*s-(z+offset*nz)*c
    verify(abs(along-.92)<2.566/2,"beyond end of tower")
    return offset


def check_plane(pair,lower,upper,core=None):
    outside,inside=pair
    verify(outside and outside[2]==(TOWER if core is not None else MAIN),"wrong contact")
    verify(inside is None if core is not None else inside==outside,"wrong return ray")
    if core is not None:
        verify(abs(core-outside[0])<.00052,"tower box shifted")
    verify(abs(lower[0]-upper[0])<.00008,"wall not vertical")
    for distance,alignment,name in (lower,upper):
        verify(name==SITE and alignment>.995 and abs(outside[1]-alignment)<.00055,"wall angle")
        verify(abs(outside[0]-distance)<(.0036 if core is not None else .0008),"wall profile")
    return dict(body=outside[2],contact_m=outside[0],mesh_m=lower[0],
                delta_m=abs(outside[0]-lower[0]),analytic_core_m=core)


def audit(tag):
    raw=report(tag)
    snapshot=qa/tag
    meta=json.loads((snapshot/"manifest.json").read_bytes())
    verify(meta["files"]["TarnowWalk.pck"]==raw["pck"] and raw==json.loads(
        (game/"docs/v660"/f"edges-{tag}.json").read_bytes()),"unrelated survey")
    source=snapshot/"snapshot/game/v660"
    for name in ("terrain.bin","parcels.json","hall.gd"):
        verify(digest(source/name)==meta["source"]["v660/"+name],"changed "+name)
    ring,=[r[1] for r in json.loads((source/"parcels.json").read_bytes()) if r[0]=="D7D1"]
    ground=(source/"terrain.bin").read_bytes()
    folder=qa/("probe"+tag)
    data=surfaces(folder,(folder/"engine.log").read_text(encoding="utf-8-sig"))
    # Only use the main plaster/brick plane for the two reference cuts.
    # The window jamb projects across station 4.3. Station 5.3 hits recessed glazing.
    mesh=[t for t in triangles(data,[SITE]) if min(p[1] for p in t[2:])<BASE+4]
    wall=[t for t in mesh if t[1]==""]
    traces={r["edge"]:r["measurements"] for r in raw["edges"] if r["id"]=="D7D1"}
    verify(sorted(traces)==[4,5,6],"changed town hall edges")
    stations=[]
    for edge,pairs in sorted(traces.items()):
        a,b=ring[edge-1],ring[edge]
        nx,nz=(b[1]-a[1])/math.dist(a,b),(a[0]-b[0])/math.dist(a,b)
        verify(len(pairs)==3,"station count")
        for j,pair in enumerate(pairs,1):
            x,z=[p+(q-p)*j*.25 for p,q in zip(a,b)]
            low,high=[crossing(wall,x,BASE+h,z,nx,nz) for h in (.674,3.892)]
            core=tower_side(x,z,nx,nz) if edge==4 else None
            evidence=check_plane(pair,low,high,core)
            y=elevation(ground,x,z)+1.41
            if j==3 and edge in (4,5):
                material="glass60" if edge==5 else "stone60"
                depth=crossing([t for t in mesh if t[1]==material],x,y,z,nx,nz)[0]
                offset=depth-low[0]
                verify(-.40<offset<-.38 if edge==5 else .88<offset<.90,"missing opening")
                evidence.update(detail=material,oblique_offset_m=offset)
            else:
                depth=crossing(wall,x,y,z,nx,nz)[0]
                verify(abs(depth-low[0])<.00008,"missing wall at cast height")
            stations.append(dict(edge=edge,station=j,**evidence))
    return dict(tag=tag,pck=raw["pck"],id="D7D1",stations=stations,
                peak_m=max(s["delta_m"] for s in stations),
                note="Two reference planes outside windows. Retain all three map offsets.")


class HallOffsets(unittest.TestCase):
    def test_require_core_and_two_heights(self):
        face=(.302,.999,SITE)
        pair=[[.305,.999,TOWER],None]
        self.assertAlmostEqual(check_plane(pair,face,face,.305)["delta_m"],.003)
        self.assertRaises(ValueError,check_plane,pair,face,face,.307)
        self.assertRaises(ValueError,check_plane,pair,face,(.303,.999,SITE),.305)
        self.assertRaises(ValueError,check_plane,[pair[0],pair[0]],face,face,.305)
        self.assertRaises(ValueError,tower_side,232,-100,.93,-.365)

    def test_require_both_wall_contacts(self):
        face=(.5414,.997,SITE)
        hit=[.541,.997,MAIN]
        check_plane([hit,hit],face,face)
        for other in (None,[.543,.997,MAIN],[.541,.997,TOWER]):
            self.assertRaises(ValueError,check_plane,[hit,other],face,face)


if __name__=="__main__":
    result=audit(sys.argv[1])
    target=game/"docs/v660"/("hall-"+result["tag"]+".json")
    if target.exists():verify(json.loads(target.read_bytes())==result,"changed hall evidence")
    else:target.write_text(json.dumps(result,indent=2)+"\n",encoding="utf8")
    print(result["tag"],len(result["stations"]),result["peak_m"])
