"""Reconstruct sightlines from the world-space triangles emitted by the game."""
import json
import math
import sys
import unittest

from access_index import survey
from buildings import digest,game,qa,verify
from mesh_audit import surfaces,triangles,levels
from test_west_survey import read

OWNER="OldTownEast/Lot_osm-910126414/"
X,Z=207.932,-213.65


def openings(points):
    rows=[[],[],[]]
    for x,h,z in points:
        radius=math.hypot(x,z)
        verify(4.04<radius<4.2 and z<0,"slit detached from masonry")
        rows[int(h>4)+int(h>7)].append((math.atan2(x,-z),h))
    result=[]
    for i,items in enumerate(rows):
        bands=[]
        for theta,h in sorted(items):
            if not bands or theta-bands[-1][-1][0]>.14:bands.append([])
            bands[-1].append((theta,h))
        verify(len(bands)==[4,5,8][i],("openings",i,len(bands)))
        for band in bands:
            low=min(y for _,y in band)
            high=max(y for _,y in band)
            verify(abs(low-[2.44,5.55,7.96][i])<.025 and .78<high-low<1.04,"height")
            def width(half):
                angles=[a for a,y in band if (y>high-.18)==half]
                return (max(angles)-min(angles))*4.1
            verify(.204<width(True)<.235,"shaft")
            verify((.35<width(False)<.4) if i<2 else (.2<width(False)<.235),"round base")
        result.append(len(bands))
    return result


def sightline(rise,eye,range_m):
    # Height of the apex above the ray from the eye through the front eave.
    return rise-(9.51-eye)*4.51/(range_m-4.51)


def check(data,y0):
    roof=OWNER+"StandingCopper"
    holes=OWNER+"LoopHoles"
    def local(node):
        for _,_,*face in triangles(data,[node]):
            for x,y,z in face:yield x-X,y-y0,z-Z
    counts=openings(local(holes))
    coords=[(math.hypot(x,z),y) for x,y,z in local(roof)]
    top=max(h for r,h in coords)
    verify(16.01<top<16.03 and abs(max(r for r,h in coords)-4.51)<.001,"needle or eaves")
    verify(abs(max(r for r,h in coords if 14.39<h<14.46)-.184)<.001,"finial")
    radii=(.49,1.67,2.88,4.27)
    samples=[(r,k) for k in range(64) for r in radii]
    probes=[(X+r*math.sin(math.pi*k/32),Z+r*math.cos(math.pi*k/32)) for r,k in samples]
    rises=[]
    for (r,k),faces in zip(samples,levels(data,[roof],probes)):
        verify(faces,("missing roof",k,r))
        height=max(p[0] for p in faces)-y0
        rho=r if k%2==0 else r/math.cos(math.pi/32)
        lift=height-(9.51+3.96*(4.51-rho)/(4.51-.095))
        verify(.015<lift<.056 if k%2==0 else abs(lift)<.001,("fold",k,r,lift))
        if k%2:rises.append((height-9.51)*(4.51-.095)/(4.51-rho))
    clearance=sightline(min(rises),7.53-y0,32.55)
    verify(clearance>2.65,"concealed roof")
    return dict(vertical_rays=len(samples),rise_m=min(rises),needle_m=top,
                visible_height_m=clearance,openings_low_to_high=counts)


def audit(tag):
    *_,meta=survey(tag)
    root=qa/("probe"+tag)
    log=(root/"engine.log").read_text("utf-8-sig")
    (y0,_),=read(log,"tower check")
    report=check(surfaces(root,log),y0)
    docs=game/"docs/v660"
    evidence=json.loads((docs/f"evidence-yard{tag}.json").read_bytes())
    verify(evidence["pck"]==meta["pck"],"cross-build photos")
    photos={}
    for view in ("front","left","right","detail","control"):
        name=f"osm-910126414-{view}.jpg"
        photos[name]=digest(qa/("yard"+tag)/"views"/name)
        verify(photos[name]==evidence["captures"][name],"different photograph")
    result=dict(**meta,tower=report,images=photos)
    out=docs/f"bastion-{tag}.json"
    if out.exists():verify(json.loads(out.read_bytes())==result,"changed receipt")
    else:
        with out.open("x",encoding="utf-8") as file:json.dump(result,file,indent=2)
    print(tag,report)


class BastionTests(unittest.TestCase):
    def test_occluded_old_roof(self):
        self.assertLess(sightline(2.47,1.55,18.75),0)
        self.assertGreater(sightline(3.96,1.55,18.75),1.4)

    def test_missing_and_floating(self):
        for values in ([],[(0,2.54,-4.24)]):
            with self.assertRaises(ValueError):openings(values)


if __name__=="__main__":audit(sys.argv[1])
