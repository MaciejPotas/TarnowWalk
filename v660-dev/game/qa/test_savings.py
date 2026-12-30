"""Recheck the sloping plinth, gate and pediment against the live export."""
import json
import math
import unittest

from buildings import verify
from mesh_audit import surfaces,triangles,read
from test_smolik import section,feature


def grade(rows):
    seen={}
    for edge,distance,hits in rows:
        key=edge,distance
        verify(key not in seen and len(hits)==25,"savings survey grid")
        verify(all(hit and math.isfinite(hit[0]) and hit[2]>.5 and
                   hit[1].endswith(("/Walowa floor","/Public_912_240_col")) for hit in hits),"ground")
        seen[key]=[hit[0] for hit in hits]
    verify(set(seen)=={(e,d) for e in (0,2,4,6) for d in (.6,1.14,1.87,2.52,4.,6.)},"coverage")
    heights=[h for e in (0,2,4,6) for h in seen[e,.6]]
    verify(-2.51<min(heights)<-2.34 and 3.55<max(heights)<3.71,"plinth limits")
    return [min(heights),max(heights)]


def check_glass(data,owner,ring):
    a,b=ring[8],ring[7]
    span=math.dist(a,b)
    dx,dz=(b[0]-a[0])/span,(b[1]-a[1])/span
    def local(p):
        x,y,z=p
        x-=a[0]
        z-=a[1]
        return x*dx+z*dz,y,z*dx-x*dz
    # Project actual triangles of the new facade onto the two recessed
    # panes, not onto the cadastral wall behind the street corner.
    panes=set()
    for _,mat,*tri in triangles(data,[owner]):
        if mat!="glass reflection":continue
        xs,ys,zs=zip(*map(local,tri))
        if min(ys)>4 and max(ys)<8 and min(xs)>0 and max(xs)<span and max(map(abs,zs))<.32:
            panes.add(tuple(round(v,3) for v in (min(xs),max(xs),min(ys),max(ys))))
    verify(len(panes)==2,"missing glazing next to tablets")
    for _,_,*tri in triangles(data,["OldTownEast/Walowa_10_E167"]):
        xs,ys,zs=zip(*map(local,tri))
        if max(zs)<-.31 or min(zs)>.65:continue
        for l,r,bottom,top in panes:
            verify(max(xs)<=l or min(xs)>=r or max(ys)<=bottom or min(ys)>=top,
                   "covered window at Walowa 10")
    return sorted(panes)


def check(folder,log,samples,parcels):
    rec=samples["E167"]
    verify(rec["ground"]==rec["direct_contacts"]==rec["samples"]==23 and
           not any(rec[k] for k in ("issues","materials","unverified_edges")),"Walowa lot")
    limits=grade(read(log,"savings grade"))
    ring,=[r[1] for r in json.loads(parcels.read_bytes()) if r[0]=="E167"]
    data=surfaces(folder,log)
    check_glass(data,rec["node"],ring)
    mesh=[t[2:] for t in triangles(data,["OldTownEast/Walowa_10_E167",rec["node"]])]
    cuts={i:section(mesh,ring,i,0.) for i in (2,4,6,8,14)}
    openings=[]
    for e,x,y,depth in [(2,5.32,1.02,.142),(4,5.02,1.1,.0465),(6,2.21,1.98,.129),
                        (6,4.83,1.15,.0465),(8,7.99,2.21,.142)]:
        openings.append([e,x,feature(cuts[e],x,y,depth),feature(cuts[e],x-.73,y,.2215)])
    portal=[feature(cuts[14],x,y,d) for x,y,d in [
        (2.38,4.045,.189),(2.464,5.24,.115),(1.997,5.583,.028),(2.75,5.583,.028),
        (2.38,7.89,.339),(2.38,8.29,.699)]]
    piers=[feature(cuts[14],2.38+s*dx,5.591,.5345) for dx in (1.111,1.68) for s in (-1,1)]
    crest=feature(cuts[6],3.54,16.64,.284)
    return dict(grade=limits,openings=openings,portal=portal,piers=piers,crest=crest)


class SavingsTests(unittest.TestCase):
    def test_tablet_cannot_cover_pane(self):
        ring=[(0,0)]*7+[(10,0),(0,0)]
        def rectangle(left,z,material=""):
            return (material,[(left,5,z),(left+1,5,z),(left+1,7,z),(left,7,z)],[0,1,2,2,3,0])
        site="OldTownEast/Walowa_10_E167"
        data={"old":[rectangle(x,-.3,"glass reflection") for x in [1,5]],site:[rectangle(3,.2)]}
        self.assertEqual(len(check_glass(data,"old",ring)),2)
        data[site].append(rectangle(5.96,.21))
        with self.assertRaisesRegex(ValueError,"covered window"):check_glass(data,"old",ring)

    def test_slope_and_missing_hits(self):
        rows=[(e,d,[[-2.42+e*1.01,"/Walowa floor",.99] for _ in range(25)])
              for e in (0,2,4,6) for d in (.6,1.14,1.87,2.52,4.,6.)]
        self.assertAlmostEqual(grade(rows)[1],3.64)
        with self.assertRaises(ValueError):grade(rows[1:]+[rows[-1]])
        rows[-1][2][-1]=[3.64,"/roof",1.]
        with self.assertRaises(ValueError):grade(rows)
