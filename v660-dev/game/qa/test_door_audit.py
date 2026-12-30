"""Reproject the doorway corners from captured camera telemetry."""
import json
import math
import unittest

from buildings import verify
from test_west_survey import read


def ids(path):
    line,=[v for v in path.read_text("utf8").splitlines() if v.startswith("const IDS=")]
    keys=json.loads(line.partition("=")[2])
    verify(keys and len(keys)==len(set(keys)),"threshold keys")
    return set(keys)


def margins(frame,row,*,centered=True,half_width=.37):
    eye=frame["camera"]
    pitch,yaw,roll=frame["angles"]
    verify(math.dist(eye,row["camera"])<.002 and abs(roll)<.001 and
           abs(eye[1]-row["ground"]-1.53)<.003,"camera placement")
    h=row["height"]
    normal,side=row["normal"],row["side"]
    verify(h>=1.6 and row["rays"]==9 and 41.99<=frame["fov"]<=76.01,"framing")
    verify(abs(math.hypot(*normal)-1)<.001 and abs(math.hypot(*side)-1)<.001
           and abs(sum(a*b for a,b in zip(side,normal)))<.001,"door axes")
    v=[b-a for a,b in zip(eye,row["center"])]
    verify(sum(a*b for a,b in zip(v,normal))< -2.6,"back of wall")
    limit=math.tan(math.radians(frame["fov"])/2)
    points=[]
    for x in (-half_width,0,half_width):
        for y in (-.5,0,.5):
            dx,dy,dz=[offset+x*axis for offset,axis in zip(v,side)]
            dy+=h*y
            forward=-math.sin(yaw)*dx-math.cos(yaw)*dz
            depth=forward*math.cos(pitch)+dy*math.sin(pitch)
            verify(depth>.1,"behind camera")
            up=(dy*math.cos(pitch)-forward*math.sin(pitch))/(depth*limit)
            right=(math.cos(yaw)*dx-math.sin(yaw)*dz)/(depth*limit*16/9)
            points.append(max(abs(up),abs(right)))
    if centered:
        verify(points[4]<.003,"camera misses entry")
    return round(1.-max(points),5)


def check_paving(row,anchor,bounds):
    from camera_clearance import distance
    x,z,span=anchor
    nx,_,nz=row["normal"]
    def at(s):
        return x+nx*s,z+nz*s
    def aligned(v,s):
        return math.dist((v[0],v[2]),at(s))<.003
    verify(aligned(row["center"],.38) and aligned(row["camera"],span),"wrong entrance")
    paving=row.get("paving",[])
    verify(len(paving)==9,"incomplete approach")
    y=row["ground"]
    for i,point in enumerate(paving,1):
        verify(aligned(point,span+(.63-span)*i/9) and abs(point[1]-y)<=.23001,"paving")
        y=point[1]
    verify(abs(y-(row["center"][1]-row["height"]*.5))<.45,"threshold out of reach")
    for _,x0,x1,z0,z1,ring in bounds:
        if not (x0-6<x<x1+6 and z0-6<z<z1+6):
            continue
        verify(all(distance(*at(.47+(span-.47)*i/80),ring)>.41 for i in range(81)),
               "approach crosses building")


def check(log,frames,path):
    expected=ids(path)&{k[6:-7] for k in frames if k.startswith("views/") and k.endswith("-detail")}
    records=read(log,"threshold view")
    verify(len(records)==len(expected) and {row["id"] for row in records}==expected,"threshold coverage")
    selected={}
    unresolved={}
    source=path.read_text("utf8")
    courts={}
    if "const COURT={" in source:
        from camera_clearance import prepare
        raw=source.split("const COURT={",1)[1].split("}",1)[0].strip().rstrip(",")
        courts=json.loads("{"+raw+"}")
        bounds=list(prepare(json.loads((path.parent/"parcels.json").read_bytes())))
    for row in records:
        key=row["id"]
        verify(type(row["openings"]) is int and row["openings"]>=0,"opening count")
        if "camera" not in row:
            verify(math.dist(row["original"],frames["views/"+key+"-detail"]["camera"])<.002,
                   "unmeasured fallback changed camera")
            unresolved[key]="no registered opening" if not row["openings"] else "no clear approach"
            continue
        verify(row["openings"]>0,"missing entrance")
        if key in courts:
            check_paving(row,courts[key],bounds)
        else:
            verify("paving" not in row,"unregistered approach")
        gap=margins(frames["views/"+key+"-detail"],row)
        if gap<=0:
            unresolved[key]="partial framing"
        else:
            selected[key]=dict(margin=gap,view=row)
    return dict(measured=len(records),selected=selected,unresolved=unresolved)


class ThresholdTests(unittest.TestCase):
    def test_courtyard_guard(self):
        from camera_clearance import prepare
        data=dict(camera=[0,1.53,4],normal=[0,0,1],ground=0,center=[0,1,.38],height=2,
                  paving=[[0,0,4-3.37*i/9] for i in range(1,10)])
        check_paving(data,[0,0,4],[])
        wall=[["B",[[-1,1],[1,1],[1,2],[-1,2]]]]
        with self.assertRaises(ValueError):
            check_paving(data,[0,0,4],prepare(wall))
        with self.assertRaises(ValueError):
            check_paving(data,[.07,0,4],[])
        data["paving"][3][1]=.33
        with self.assertRaises(ValueError):
            check_paving(data,[0,0,4],[])

    def test_unmeasured_doors_stay_open(self):
        from unittest.mock import Mock
        path=Mock()
        path.read_text.return_value='const IDS=["A","B"]'
        log="\n".join("TW660 threshold view "+json.dumps(dict(id=key,original=[0,1,2],openings=n))
                      for n,key in enumerate(["A","B"]))
        frames={"views/"+key+"-detail":dict(camera=[0,1,2]) for key in ["A","B"]}
        result=check(log,frames,path)
        self.assertEqual(result["unresolved"],{"A":"no registered opening","B":"no clear approach"})
        self.assertEqual(result["selected"],{})
        with self.assertRaises(ValueError):
            check(log.splitlines()[0],frames,path)

    def test_camera_and_orientation(self):
        frame=dict(camera=[1,1.53,4],angles=[0.,0.,0.],fov=47.)
        row=dict(camera=frame["camera"],center=[1,1.53,0],height=2.1,ground=0.,
                 normal=[0,0,1],side=[1,0,0],rays=9)
        self.assertGreater(margins(frame,row),.3)
        for change in (dict(rays=8),dict(center=[2,1.53,0]),dict(normal=[0,0,-1])):
            with self.assertRaises(ValueError):
                margins(frame,{**row,**change})
