"""Verify world positions and dimensions of DD1B fittings after batching."""
from math import dist
import unittest

from buildings import verify
from test_west_survey import read

A=(108.675,-122.938)
B=(111.835,-130.938)
C=(119.615,-151.048)
D=(124.645,-162.348)


def world(a,b,x,y,z):
    dx,dz=b[0]-a[0],b[1]-a[1]
    return [a[0]+(x*dx-z*dz)/dist(a,b), y, a[1]+(z*dx+x*dz)/dist(a,b)]


def require(parts,kind,point,size):
    found=[row for row in parts if row[0]==kind and len(row)==7
           and dist(point,row[1:4])<.003 and dist(size,row[4:])<.003]
    verify(len(found)==1,(kind,point,size,len(found)))
    return found[0]


def check(log,samples):
    lot=samples["DD1B"]
    verify(lot["direct_contacts"]==lot["ground"]==lot["samples"]==13
           and not lot["issues"] and not lot["unverified_edges"],"academy survey")
    (parts,)=read(log,"museum hardware")
    lamps=[]
    verify(sum(r[0]=="light" for r in parts)==3,"unexpected lamp at the brick arch")
    for a,b,x,y in [(B,C,.617,10.299),(B,C,16.708,10.455),(C,D,11.822,11.831)]:
        group=[]
        for kind,h,z,size in [("arm",0,.789,[.068,.053,1.147]),
                              ("glass",.303,1.217,[.213,.084,.213]),
                              ("cap",.773,1.217,[.493,.062,.493]),
                              ("light",.503,1.217,[3.68,18.,8.])]:
            group.append(require(parts,kind,world(a,b,x,y+h,z),size))
        lamps.append(group)
    def sill(i,height,opening):
        size=[opening+2*.271+.09,.073,.291]
        return require(parts,"sill",world(B,C,1.989+4.352*i,height-.25,.278),size)
    sills=[sill(i,6.83+.147*i,1.522) for i in [0,1,2,4]]
    upper=[sill(i,11.507+.059*i,1.542) for i in range(5)]
    lintel=require(parts,"lintel",world(B,C,15.045,9.324,.373),[1.952,.245,.411])
    key=require(parts,"key",world(A,B,6.358,8.489,.466),[.261,.332,.216])
    return dict(lamps=lamps,sills=sills,upper_sills=upper,lintel=lintel,keystone=key)


class AcademyTests(unittest.TestCase):
    def test_outward_projections(self):
        self.assertEqual(world((1,2),(1,0),1,3,.5),[1.5,3,1])
        self.assertAlmostEqual(dist(world(B,C,0,0,0),world(B,C,0,0,1.217)),1.217)

    def test_missing_doubled_or_retracted(self):
        fitting=["arm",1,2,3,.068,.053,1.147]
        for items in [[],[fitting,fitting],[["arm",1,2,2.96,*fitting[4:]]]]:
            with self.assertRaises(ValueError):
                require(items,"arm",[1,2,3],fitting[4:])
