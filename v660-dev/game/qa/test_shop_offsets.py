"""Replay the three oblique edge casts across the Rynek 2 display and plinth."""
import json
import math
import re
import sys
import unittest
from buildings import digest,game,qa,verify
from edge_report import report
from mesh_audit import surfaces,triangles
from test_drum_offsets import elevation,crossing


FRONT="OldTownEast/MarketContact_02"
SITE="OldTownEast/Rynek_02"


def compare(pair,face,back_m,front_body,back_body,tolerance):
    outside,inside=pair
    verify(outside and inside and inside[2]==back_body and outside[2]==front_body
           and re.fullmatch(r"OldTownEast/(?:@StaticBody3D@[0-9]+|FlorianBase)",back_body),
           "wrong facade owner")
    depth,cosine,owner=face
    verify(owner==SITE and .999<cosine<=1 and abs(outside[1]-cosine)<.00051
           and abs(inside[1]-cosine)<.00051,"wrong wall normal")
    verify(abs(inside[0]-back_m)<.00055 and outside[0]>inside[0],"backing mismatch")
    verify(abs(outside[0]-depth)<tolerance,"visible shop mismatch")
    return dict(front_m=outside[0],rear_m=inside[0],mesh_m=depth,delta_m=abs(outside[0]-depth))


def audit(tag):
    raw=report(tag)
    target=qa/tag
    source=target/"snapshot/game/v660"
    meta=json.loads((target/"manifest.json").read_bytes())
    verify(meta["files"]["TarnowWalk.pck"]==raw["pck"] and raw==json.loads(
        (game/"docs/v660"/f"edges-{tag}.json").read_bytes()),"unrelated survey")
    for k in ("terrain.bin","parcels.json","market_collision.gd","west.gd"):
        verify(meta["source"]["v660/"+k]==digest(source/k),"changed "+k)
    row,=[r for r in raw["edges"] if (r["id"],r["edge"])==("DD51",3)]
    raw_ground=(source/"terrain.bin").read_bytes()
    ring,=[r[1] for r in json.loads((source/"parcels.json").read_bytes()) if r[0]=="DD51"]
    a,b=ring[2:4]
    nx,nz=(b[1]-a[1])/math.dist(a,b),(a[0]-b[0])/math.dist(a,b)
    c,s=math.cos(1.8399826),math.sin(1.8399826)
    folder=qa/("probe"+tag)
    data=surfaces(folder,(folder/"engine.log").read_text(encoding="utf-8-sig"))
    mesh=list(triangles(data,[SITE]))
    pairs=row["measurements"]
    verify(len(pairs)==3 and pairs[0][1],"missing cast")
    owner=pairs[0][1][2]
    records=[]
    # Keep the older short collider visible as a diagnostic baseline.
    legacy=tag=="W660C37"
    for j,pair in enumerate(pairs):
        x,z=[p+(q-p)*(j+1)*.25 for p,q in zip(a,b)]
        y=elevation(raw_ground,x,z)+1.41
        depth=s*(x-194.623)+c*(z+84.381)
        rear=(.111-.315/2-depth)/(nx*s+nz*c)
        old=legacy and j==2
        face=crossing(mesh,x,y,z,nx,nz)
        detail=compare(pair,face,rear,owner if old else FRONT,owner,.022 if old else .00055)
        if old:verify(detail["delta_m"]>.02,"different baseline")
        records.append(dict(station=j+1,height_m=y-7.246411,**detail))
    return dict(tag=tag,pck=raw["pck"],id="DD51",edge=3,stations=records,legacy=legacy,
                peak_m=max(s["delta_m"] for s in records),note="Map discrepancy retained.")


class ShopTests(unittest.TestCase):
    def test_reject_unmatched_backing_or_plaster(self):
        name="OldTownEast/@StaticBody3D@6605"
        def verify_shop(x,z,body=FRONT):
            return compare([[x,1.,body],[z,1.,name]],(.631,.9997,SITE),.294,FRONT,name,.00055)
        self.assertAlmostEqual(verify_shop(.631,.294)["delta_m"],0)
        self.assertRaises(ValueError,verify_shop,.61,.294)
        self.assertRaises(ValueError,verify_shop,.631,.295)
        self.assertRaises(ValueError,verify_shop,.631,.294,name)


if __name__=="__main__":
    result=audit(sys.argv[1])
    target=game/"docs/v660"/("shop-"+result["tag"]+".json")
    if target.exists():verify(json.loads(target.read_bytes())==result,"changed record")
    else:target.write_text(json.dumps(result,indent=2)+"\n",encoding="utf8")
    print(result["tag"],result["peak_m"])
