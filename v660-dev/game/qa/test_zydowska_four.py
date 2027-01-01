"""Verify the recessed joinery in the two measured planes, using the exported surfaces."""
import json
import math
import sys
import unittest
from access_index import survey
from buildings import digest,game,qa,verify
from mesh_audit import surfaces


def project(a,b,p):
    length=math.dist(a,b)
    u,v=[(q-r)/length for q,r in zip(b,a)]
    x,y,z=p
    return (x-a[0])*u+(z-a[1])*v,y,(z-a[1])*u-(x-a[0])*v


def depth(triangles,u,v):
    values=[]
    for (a,b,c),(d,e,f),(g,h,i) in triangles:
        det=(d-a)*(h-b)-(g-a)*(e-b)
        if abs(det)<1e-8:continue
        x=((u-a)*(h-b)-(v-b)*(g-a))/det
        y=((v-b)*(d-a)-(u-a)*(e-b))/det
        if min(x,y,1-x-y)>=-1e-6:values.append(c+(f-c)*x+(i-c)*y)
    verify(values,("hole",u,v))
    return max(values)


def audit(tag):
    rings,*_,meta=survey(tag)
    root=qa/("probe"+tag)
    data=surfaces(root,(root/"engine.log").read_text("utf-8-sig"))
    report=planes(data,rings,modern=int(tag.removeprefix('W660C'))>=185)
    return save_report(tag,meta,report)


def planes(data,rings,modern=True):
    panels=data["OldTownEast/Zydowska_4_D76E"]
    verify(panels,"no D76E mesh")
    ring=rings["D76E"]
    report={}
    for side,face,axes,levels,door in (
            ("south",3,(1.107,3.358),(12.417,15.419),1.091),
            ("north",0,(1.372,2.923),(12.111,15.147,18.251),1.372) if modern else
            ("north",0,(1.01,2.683),(11.397,13.663,15.919),1.01)):
        a,b=ring[face],ring[face-1]
        triangles=[]
        for material,vertices,indices in panels:
            local=[project(a,b,p) for p in vertices]
            for start in range(0,len(indices),3):
                points=[local[t] for t in indices[start:start+3]]
                if all(abs(p[2])<1. for p in points):triangles.append(points)
        details=[]
        for y in levels:
            coat=depth(triangles,sum(axes)*.5,y)
            for x in axes:
                # Panes are a separate batch. Check the timber backing,
                # vertical mullion, cross bar and outside face of the plaster.
                recess=depth(triangles,x+.166,y)
                post=depth(triangles,x,y)
                rail=depth(triangles,x+.16,y+(.45 if side=="south" else .366))
                verify(.418<coat<.433 and .27<recess<.29 and .338<post<.355 and .355<rail<.37,
                       (side,x,y,coat,recess,post,rail))
                details.append([x,y,coat-recess])
        leaf=depth(triangles,door+.138,8.48)
        verify(.315<leaf<.39,("door",side,leaf))
        report[side]=dict(sashes=details,door_depth=leaf,triangles=len(triangles))
    return report


def save_report(tag,meta,report):
    docs=game/"docs/v660"
    evidence=json.loads((docs/f"evidence-yard{tag}.json").read_bytes())
    verify(meta["pck"]==evidence["pck"],"different export")
    photos={}
    for view in ("front","left","right","detail","control"):
        name=f"D76E-{view}.jpg"
        photos[name]=digest(qa/("yard"+tag)/"views"/name)
        verify(photos[name]==evidence["captures"][name],"different photograph")
    result=dict(**meta,planes=report,images=photos)
    out=docs/f"zydowska-four-{tag}.json"
    if out.exists():verify(json.loads(out.read_bytes())==result,"changed receipt")
    else:
        with out.open("x",encoding="utf-8") as file:json.dump(result,file,indent=2)
    print(tag,{k:(len(v["sashes"]),v["triangles"]) for k,v in report.items()})


class FrontTests(unittest.TestCase):
    def test_depth_and_reversed_edge(self):
        self.assertEqual(project((1,2),(1,0),(1.5,7,1)),(1,7,.5))
        triangles=[[(0,0,h),(2,0,h),(0,2,h)] for h in (.2,.1,.4)]
        self.assertEqual(depth(triangles,.5,.5),.4)
        with self.assertRaises(ValueError):depth(triangles,2,2)


if __name__=="__main__":
    audit(*sys.argv[1:])
