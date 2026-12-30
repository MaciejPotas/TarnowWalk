"""Verify the front openings of Krasińskiego 8 from the exported scene mesh."""
import json
import math
import unittest
from buildings import verify
from mesh_audit import surfaces,triangles,vertical


def section(mesh,ring,edge,datum):
    a,b=ring[edge],ring[edge-1]
    span=math.dist(a,b)
    dx,dz=(b[0]-a[0])/span,(b[1]-a[1])/span
    def local(p):
        x,z=p[0]-a[0],p[2]-a[1]
        return dx*x+dz*z,-dz*x+dx*z,p[1]-datum
    faces=[]
    for tri in mesh:
        p,q,r=map(local,tri)
        if max(p[1],q[1],r[1])<0:continue
        faces.append((p,q,r))
    def cast(x,y):
        return sorted(t for p,q,r in faces if (t:=vertical(p,q,r,x,y)) is not None and 0<t<3.12)
    return cast


def feature(cast,x,y,depth):
    values=cast(x,y)
    verify(values and abs(max(values)-depth)<.008,(x,y,depth,values))
    return round(max(values),4)


def check(folder,log,samples,parcels,require_skin=False,require_north=False):
    record=samples["D678"]
    verify(record["samples"]==record["direct_contacts"]==record["ground"]==13 and
           not any(record[k] for k in ("issues","materials","unverified_edges")),"lot 8")
    owner,width,length,height,datum=record["model_sizes"][0]
    verify(owner=="OldTownEast/Lot_D678/Envelope" and math.dist(
        (width,length,height),(14.46,17.71,15.5))<.002,"changed survey envelope")
    data=surfaces(folder,log)
    mesh=[t[2:] for t in triangles(data,["OldTownEast/Smolik_D678"])]
    ring,=[r[1] for r in json.loads(parcels.read_bytes()) if r[0]=="D678"]
    tower,wing=[section(mesh,ring,i,datum) for i in (6,10)]
    middle=math.dist(ring[5],ring[6])*.5
    verify(not tower(middle,1.385),"door under tower window")
    def behind_fence(x,y):
        hits=wing(x,y)
        # A diagonal fence wire can cross a sill ray. Confirm its actual
        # plane separately, and reject any unrelated obstruction.
        foreground=[v for v in hits if v>2.]
        verify(all(abs(v-2.741)<.009 for v in foreground),"unknown obstruction before sill")
        return [v for v in hits if v<=2.]
    sills=[feature(cast,x,1.882,.353) for cast,x in [(tower,middle),(behind_fence,1.32),(behind_fence,4.018)]]
    frames=[feature(tower,middle,3.519,.138),feature(tower,middle,7.36,.138)]
    triplet=[feature(tower,middle+.868*k,11.67,.056) for k in (-1,0,1)]
    for x in (1.32,4.018,6.712):
        feature(wing,x,7.36,.138)
        verify(not wing(x,10.135),"unexpected third floor on wing")
    for x in (1.32,4.018):feature(wing,x,3.519,.138)
    busts=[feature(tower,middle+s*1.53,8.35,.532) for s in (-1,1)]
    posts=(5.392,7.284)
    if require_north:
        gate=[]
        for x in posts:
            values=wing(x,2.539)
            verify(any(abs(v-2.894)<.001 for v in values),"missing helmet under visor")
            gate.append(round(min(values,key=lambda v:abs(v-2.894)),4))
            for j in range(-2,3):feature(wing,x+j*.043,2.539,2.9265)
            feature(wing,x,1.879,2.977)
    else:
        gate=[feature(wing,x,2.539,2.894) for x in posts]
    result=dict(survey_edges=13,lower_sills=sills,tower_frames=frames,upper_windows=triplet,
                portraits=busts,helmets=gate,balcony=feature(wing,6.71,5.55,1.469),
                arch_key=feature(tower,middle,4.533,.291),medallion=feature(tower,middle,10.135,.355))
    if require_skin:
        panels=[t[2:] for t in triangles(data,["OldTownEast/Smolik_Masonry"])]
        deviations=[]
        for edge in (6,7,8,9,10):
            cast=section(panels,ring,edge,datum)
            for u in range(1,20):
                x=u*math.dist(ring[edge],ring[edge-1])/20.
                for y in range(1,15 if edge in (6,7) else 10):
                    depths=cast(x,y)
                    verify(depths and min(abs(v-.035) for v in depths)<.001,
                           ("gap in brickwork",edge,u,y))
                    deviations.append(min(abs(v-.035) for v in depths))
        result.update(brick_samples=len(deviations),max_deviation_m=max(deviations))
        if require_north:
            cast=section(panels,ring,5,datum)
            side=[]
            for step in range(1,28):
                x=.25*step
                for y in range(1,15 if x<5.4 else 11):
                    depths=cast(x,y)
                    verify(depths and min(abs(v-.035) for v in depths)<.001,
                           ("missing north face",x,y))
                    side.append(min(abs(v-.035) for v in depths))
            verify(not cast(6.142,12.181),"north wall above actual eave")
            result.update(north_samples=len(side),north_max_m=max(side),visor_bars=10,gate_plates=2)
    return result


class SmolikTests(unittest.TestCase):
    def test_require_the_outermost_face(self):
        ring=[(0,-2),(0,0)]
        tri=[(.35,0,0),(.35,0,-1),(.35,1,0)]
        plane=section([tri],ring,1,0)
        self.assertAlmostEqual(feature(plane,.25,.5,.35),.35)
        self.assertRaises(ValueError,feature,plane,1.2,.5,.35)
        self.assertRaises(ValueError,feature,plane,.25,.5,.38)
        self.assertRaises(ValueError,feature,lambda x,y:[.35,.56],.25,.5,.35)
