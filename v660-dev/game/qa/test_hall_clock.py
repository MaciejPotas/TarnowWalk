"""Reproject the exported relief onto each original Roman dial in world coordinates."""
import json
import math
import sys
import unittest
from buildings import digest,game,qa,verify
from mesh_audit import surfaces
from access_index import survey


def project(face,p):
    a,b,c,d=face
    axis=[end-start for start,end in zip(a,c)]
    width=math.hypot(*axis)
    verify(abs(width-2.1)<.001 and abs(d[1]-a[1]-2.34)<.001 and abs(axis[1])<.001,"dial orientation")
    vx,_,vz=[v/width for v in axis]
    x,y,z=[value-(lo+hi)*.5 for value,lo,hi in zip(p,a,b)]
    return x*vx+z*vz,y,z*vx-x*vz


def check(points):
    verify(len(points)==724*3,"incomplete clock")
    verify(all(abs(x)<=1.127 and abs(y)<=1.261 and -.015<z<.181 for x,y,z in points),"trim extent")
    for i in range(0,len(points),3):
        (x,y,_),(a,b,_),(c,d,_)=points[i:i+3]
        verify(abs((a-x)*(d-y)-(c-x)*(b-y))>1.e-6,"collapsed ornament")
    for radius in (.966,.586,.102,.079):
        sectors={round(math.atan2(y,x)*80/math.tau)%80 for x,y,z in points if abs(math.hypot(x,y)-radius)<.0002}
        verify(len(sectors)==80,"broken brass ring")
    markers={round(math.degrees(math.atan2(x,y)))%360 for x,y,z in points
             if abs(math.hypot(x,y)-.833)<.0002 and .013<z<.015}
    verify(markers==set(range(15,360,30)),"hour divisions")
    tips=[]
    for length in (.82,.491):
        angles=[math.degrees(math.atan2(x,y)) for x,y,z in points
                if abs(math.hypot(x,y)-length)<.0002 and z>.08]
        verify(angles and max(angles)-min(angles)<.01,"missing or split hand")
        tips.append(sum(angles)/len(angles))
    verify(abs(tips[0]-38.6)<.1 and abs(tips[1]+54.3)<.1,"hands moved")
    return dict(triangles=len(points)//3,markers=len(markers),angles_deg=tips)


def audit(tag):
    *_,meta=survey(tag)
    folder=qa/("probe"+tag)
    data=surfaces(folder,(folder/"engine.log").read_text("utf-8-sig"))
    dial,=[v for m,v,_ in data["Rynek/Town Hall D7D1"] if m=="tower dial"]
    (material,vertices,indices),=data["OldTownEast/HallDials"]
    verify(len(dial)==8 and material=="Hall clock relief" and len(indices)==4344,"clock geometry")
    sides={}
    for name,start in (("south",0),("north",4)):
        local=[project(dial[start:start+4],vertices[i]) for i in indices]
        sides[name]=check([p for p in local if abs(p[2])<1.])
    docs=game/"docs/v660"
    evidence=json.loads((docs/f"evidence-yard{tag}.json").read_bytes())
    verify(evidence["pck"]==meta["pck"],"different render")
    views={}
    for camera in ("front","left","right","detail","control"):
        filename=f"D7D1-{camera}.jpg"
        views[camera]=digest(qa/("yard"+tag)/"views"/filename)
        verify(views[camera]==evidence["captures"][filename],"changed image")
    report=dict(**meta,sides=sides,views=views)
    path=docs/f"hall-clock-{tag}.json"
    if path.exists():verify(json.loads(path.read_bytes())==report,"preserve previous audit")
    else:
        with path.open("x",encoding="utf-8") as file:json.dump(report,file,indent=2)
    print(tag,sides)


class ClockTests(unittest.TestCase):
    def test_outward_depth_depends_on_orientation(self):
        face=[(-1.05,0,1),(1.05,2.34,1),(1.05,0,1),(-1.05,2.34,1)]
        self.assertAlmostEqual(project(face,(.3,1.17,1.12))[2],.12)
        self.assertAlmostEqual(project(face[2:]+face[:2],(.3,1.17,1.12))[2],-.12)
        with self.assertRaises(ValueError):project(face[::-1],(.3,1.17,1.12))
        with self.assertRaises(ValueError):check([(0,0,0)]*2172)


if __name__=="__main__":
    audit(*sys.argv[1:])
