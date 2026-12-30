"""Recheck both wings of Bernardynska 24 from the exported vertices."""
import json
import math
import unittest

from buildings import verify
from mesh_audit import surfaces,triangles,levels
from test_west_survey import read
from test_smolik import section


def join(west,east):
    a,b=west[1:3]
    length=math.dist(a,b)
    dx,dz=(b[0]-a[0])/length,(b[1]-a[1])/length
    offsets=[]
    for (x,z) in (east[0],east[-1]):
        normal=dx*(z-a[1])-dz*(x-a[0])
        verify(abs(normal)<.002,"detached wing")
        offsets.append(dx*(x-a[0])+dz*(z-a[1]))
    verify(0<offsets[0]<offsets[1]<length,"reversed or protruding wing")
    return [offsets[0],length-offsets[1]]


def check(folder,log,samples,parcels,finish=False):
    data=surfaces(folder,log)
    rings={r[0]:r[1] for r in json.loads(parcels.read_bytes())}
    setbacks=join(rings["twB24"],rings["twB24a"])
    verify(math.dist(setbacks,[2.423,1.599])<.002,"setbacks")
    wings={}
    for key,n,delta in [("twB24",4,2.453),("twB24a",6,3.38)]:
        lot=samples[key]
        verify(lot["direct_contacts"]==lot["samples"]==lot["ground"]==n
               and not lot["issues"] and not lot["unverified_edges"],key)
        ((count,h,rise,_),)=read(log,"monastery "+key)
        verify(count==n and abs(rise-delta)<.002,"ridge height")
        name=f"OldTownEast/Lot_{key}/Ridge"
        corners=levels(data,[name],[
            (x*.999+sum(p[0] for p in rings[key])*.001/n,
             z*.999+sum(p[1] for p in rings[key])*.001/n)
            for x,z in rings[key]])
        verify(all(hits and abs(hits[0][0]-(h-.032))<.035 for hits in corners),("eaves",key,corners))
        ridge=max(p[1] for _,_,*tri in triangles(data,[name]) for p in tri)
        verify(abs(ridge-(h-.032+rise))<.002,key)
        wings[key]=dict(eaves=h-.032,peak=ridge,contacts=n)
    face=[t[2:] for t in triangles(data,["OldTownEast/Bernardynska_24a_Apse"])]
    ring=rings["twB24a"]
    # section starts at its second argument's indexed endpoint.
    h=wings["twB24a"]["eaves"]+.032
    cast=section(face,[ring[1],ring[0]],1,h)
    spans=[]
    for i in range(4):
        x=math.dist(*ring[:2])*(.122+.211*i)
        observations=[]
        for y in (-2.51,-5.617,-9.542):
            depths=cast(x,y)
            verify(any(abs(t-.4415)<.004 for t in depths),("missing mullion",i,y,depths))
            observations.append(max(depths))
        spans.append(observations)
    record=dict(setbacks=setbacks,wings=wings,window_axes=spans)
    if finish:
        record["lancets"]=lancets(face,ring,h)
        record["flashing"]=flashing(data,rings["E86D"],samples["E86D"])
    return record


def lancets(face,ring,h):
    results=[]
    for i in (2,3):
        cast=section(face,[ring[i],ring[i-1]],1,h)
        x=math.dist(ring[i-1],ring[i])*.5
        # A blind panel extends to .272 m and used to conceal the glazing.
        # Require exposed glass on all four lights above and below the bar.
        for u in (-.545,-.175,.175,.545):
            for y in (-3.75,-3.375,-3.098):
                hits=cast(x+u,y)
                verify(hits and .317<max(hits)<.326,("occluded pane",i,u,y,hits))
                results.append(round(max(hits),5))
    return results


def flashing(data,ring,record):
    verify(record["samples"]==record["direct_contacts"]==record["ground"]==19
           and not record["unverified_edges"] and not record["issues"],"footway wall")
    shell=[t[2:] for t in triangles(data,["OldTownEast/Lot_E86D/Envelope"])]
    finish=[t[2:] for t in triangles(data,["OldTownEast/Sikorskiego_Return_E86D"])]
    def heights(point):
        return [v[1] for tri in shell for v in tri if math.dist((v[0],v[2]),point)<.002]
    samples=[]
    for i in range(3,13):
        a,b=ring[i],ring[i-1]
        cast=section(finish,ring,i,0.)
        for t in (.16,.5,.84):
            top=max(heights(a))*(1-t)+max(heights(b))*t
            x=t*math.dist(a,b)
            cap=cast(x,top-.034)
            base=cast(x,min(heights(a))+.21)
            verify(cap and abs(max(cap)-.1335)<.002 and base and abs(max(base)-.085)<.002,
                   ("wall return",i,t,cap,base))
            samples.append([i,t,round(max(cap),5),round(max(base),5)])
    return samples


class JointTests(unittest.TestCase):
    def test_return_lengths_and_gap(self):
        end=[(-1,0),(0,0),(0,9)]
        self.assertEqual(join(end,[(0,2),(0,8)]),[2,1])
        for pair in [[(.03,2),(0,8)],[(0,8),(0,2)],[(0,-1),(0,8)]]:
            with self.assertRaises(ValueError):
                join(end,pair)
