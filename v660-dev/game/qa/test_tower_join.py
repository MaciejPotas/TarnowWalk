"""Distinguish the inside of the round tower from the tangent return wall."""
import json
import math
import re
import sys
import unittest

from buildings import digest,game,qa,verify
from edge_report import report
from test_gallery import TOWER


def wall_contacts(ring,measurements):
    a,b=ring[6:8]
    dx,dz=b[0]-a[0],b[1]-a[1]
    length=math.hypot(dx,dz)
    nx,nz=-dz/length,dx/length
    c,s=math.cos(.118),math.sin(.118)
    dot=nx*c-nz*s
    verify(len(measurements)==3 and all(len(row)==2 for row in measurements),"three two-sided casts")
    owner=measurements[0][1]
    verify(owner and re.fullmatch(r"OldTownEast/(?:@StaticBody3D@[0-9]+|BastionReturn)",owner[2]),"wall identity")
    result=[]
    for i,pair in enumerate(measurements):
        u=(i+1)*.25
        x=a[0]+u*dx-(207.932-4.02)
        z=a[1]+u*dz-(-213.65-2.61)
        for side,hit in enumerate(pair):
            if (i,side)==(0,0):
                verify(hit and hit[2]=="OldTownEast/Lot_"+TOWER and hit[1]>.98 and -.19<hit[0]<-.16,"tower contact")
                continue
            verify(hit and hit[2]==owner[2] and abs(hit[1]-abs(dot))<=.00051,"return wall contact")
            face=.29 if side else -.29
            predicted=(face-(x*c-z*s))/dot
            along=(x+nx*predicted)*s+(z+nz*predicted)*c
            verify(abs(along)<3.72 and abs(predicted-hit[0])<.00054,"return wall limit")
            result.append(dict(fraction=u,face_m=face,along_m=along,expected_m=predicted,hit_m=hit[0]))
    return dict(owner=owner[2],contacts=result,peak_delta_m=max(abs(r["expected_m"]-r["hit_m"]) for r in result))


def audit(tag):
    verify(re.fullmatch("W660C[0-9]+",tag),"revision")
    folder=qa/tag
    source=folder/"snapshot/game/v660"
    meta=json.loads((folder/"manifest.json").read_bytes())
    for name in ("bastion.gd","parcels.json"):
        verify(digest(source/name)==meta["source"]["v660/"+name],"geometry hash")
    code=(source/"bastion.gd").read_text(encoding="utf8")
    verify("Vector3(207.932,d.height(207.93,-216.86)-.54,-213.65)" in code,"tower origin")
    transform="center+Vector3(-4.02,6.042,-2.61),Vector3(.58,14.23,7.44)"
    verify("d.box("+transform+",wall,.118)" in code and
           "d.barrier("+transform+").rotation.y=.118" in code,"changed wall geometry")
    raw=report(tag)
    verify(raw==json.loads((game/"docs/v660"/f"edges-{tag}.json").read_bytes())
           and raw["pck"]==meta["files"]["TarnowWalk.pck"],"mixed records")
    gaps={r["edge"]:r["measurements"] for r in raw["edges"] if r["id"]==TOWER}
    verify(set(gaps)=={1,4,5,7},"preserve map discrepancies")
    ring,=[r[1] for r in json.loads((source/"parcels.json").read_bytes()) if r[0]==TOWER]
    a,b=ring[:2]
    dx,dz=b[0]-a[0],b[1]-a[1]
    span=math.hypot(dx,dz)
    radii=[]
    for i,pair in enumerate(gaps[1]):
        verify(pair==[None,None],"unexpected contact inside tower")
        u=.25*(i+1)
        for reach in [-1.48,1.48]:
            radii.append(math.hypot(a[0]+u*dx-reach*dz/span-207.932,
                                    a[1]+u*dz+reach*dx/span+213.65))
    inner=4.05*math.cos(math.pi/40)
    verify(len(radii)==6 and max(radii)<inner,"horizontal projection outside drum")
    return dict(tag=tag,pck=raw["pck"],id=TOWER,raw_edges=sorted(gaps),
                edge_1=dict(max_radius_in_plan_m=max(radii),minimum_drum_apothem_m=inner),
                edge_7=wall_contacts(ring,gaps[7]),
                note="Plan geometry only. No raw edge or acceptance status changed.")


class JoinTests(unittest.TestCase):
    def test_return_requires_same_owner_side_normal_and_depth(self):
        ring=[None]*6+[[204.911,-216.642],[203.798,-215.678]]
        owner="OldTownEast/@StaticBody3D@1700"
        def wall(t):return [t,.561,owner]
        hits=[[[-.176,.987,"OldTownEast/Lot_"+TOWER],wall(.788)],
              [wall(1.279),wall(.245)],[wall(.736),wall(-.298)]]
        self.assertEqual(len(wall_contacts(ring,hits)["contacts"]),5)
        for bad in [None,wall(.298),wall(-.296),[-.298,.564,owner],[-.298,.561,owner+"1"]]:
            self.assertRaises(ValueError,wall_contacts,ring,hits[:2]+[[wall(.736),bad]])


if __name__=="__main__":
    data=audit(sys.argv[1])
    target=game/"docs/v660"/("tower-"+data["tag"]+".json")
    if target.exists():verify(json.loads(target.read_bytes())==data,"preserve previous record")
    else:target.write_text(json.dumps(data,indent=2)+"\n",encoding="utf8")
    print(data["edge_1"],data["edge_7"]["peak_delta_m"])
