"""Recheck both existing stair cores from the measured tower, independent of camera choice."""
import json
import math
import unittest
from buildings import verify
from mesh_audit import surfaces,triangles
from test_smolik import section,feature
from test_door_audit import margins


def portal(cast,x):
    taps=[(0.,-.042,.759),(-.092,1.129,.5425),(.092,1.129,.5425),
          (-.21,1.21,.452),(.21,1.21,.452),(-.953,1.2,.32),(.953,1.2,.32)]
    for offset in (-1.18,0.,1.18):
        taps.extend([(offset,2.77,1.7525),(offset,2.927,1.7745)])
    return [feature(cast,x+s,y,d) for s,y,d in taps]


def check(folder,log,parcels,entry,frame):
    ring=next(r[1] for r in json.loads(parcels.read_bytes()) if r[0]=="DDF5")
    owner="OldTownEast/Glowackiego_6_DDF5"
    mesh=[t[2:] for t in triangles(surfaces(folder,log),[owner])]
    sill=-12.0519
    cast=section(mesh,ring,2,sill)
    a,b=ring[2],ring[1]
    length=math.dist(a,b)
    verify(entry["openings"]==2 and abs(entry["center"][1]-entry["height"]*.5-sill)<.003,
           "wrong stair count or height")
    x,z=(entry["center"][i]-.548*entry["normal"][i] for i in (0,2))
    result={}
    for ratio in (.254,.746):
        result[str(ratio)]=portal(cast,length*ratio)
        station=[u+(v-u)*ratio for u,v in zip(a,b)]
        if math.dist((x,z),station)<.004:
            result["axis"]=ratio
    verify("axis" in result,"target off the measured door")
    # Project the most distant edges of the threshold and the nearest
    # edge of the canopy. Both must fit, including the house number.
    for name,height,width,offset in [("sill",sill,2.048,.759),("cap",sill+2.943,2.583,1.7745)]:
        shifted=[x+(offset-.548)*n for x,n in zip(entry["center"],entry["normal"])]
        shifted[1]=height+(.83 if name=="sill" else -.83)
        gap=margins(frame,dict(entry,center=shifted,height=1.66),centered=False,half_width=width*.5)
        verify(gap>.035,"clipped "+name)
        result[name+"_margin"]=gap
    return result


class TowerEntryTests(unittest.TestCase):
    def test_loss_of_one_handle(self):
        def cast(x,y):
            return [{-.042:.759,1.129:.5425,1.21:.452,1.2:.32,2.77:1.7525,2.927:1.7745}[y]]
        self.assertEqual(len(portal(cast,0)),13)
        with self.assertRaises(ValueError):
            portal(lambda x,y: [] if x<0 and y==1.129 else cast(x,y),0)
