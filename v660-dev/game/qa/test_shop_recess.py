"""Verify the recessed shop entrance from original vertices, not camera targets."""
import json
import math
import unittest

from buildings import verify
from mesh_audit import surfaces


def opening(mesh,ring):
    a,b=ring[:2]
    length=math.dist(a,b)
    dx,dz=(v-u for u,v in zip(a,b))
    dx,dz=dx/length,dz/length
    bounds={}
    for mat,points,_ in mesh:
        if mat not in ("door field","shop bronze","handle brass","cut reveal"):
            continue
        local=[]
        for x,y,z in points:
            x-=a[0]
            z-=a[1]
            s,d=x*dx+z*dz,x*dz-z*dx
            if 7.25<s<8.74 and -.65<d<.1 and y<2.2:
                local.append((s,y,d))
        verify(local,"empty portal "+mat)
        bounds[mat]=[[min(axis),max(axis)] for axis in zip(*local)]
    verify(len(bounds)==4,"missing entrance component")
    (left,right),(base,_),(back,face)=bounds["door field"]
    handle,grip,projection=bounds["handle brass"]
    jamb,_,reveal=bounds["cut reveal"]
    _,(_,head),_=bounds["shop bronze"]
    verify(jamb[0]<left<handle[0]<handle[1]<right<jamb[1] and
           back<face<projection[0]<projection[1]<reveal[1] and
           .36<-face<.49 and .96<right-left<1.23 and 2.1<head-base<2.3 and
           .76<grip[0]-base<grip[1]-base<1.21,"door geometry")
    return bounds


def check(folder,log,parcels,entry,frame):
    from test_door_audit import margins
    mesh=surfaces(folder,log)["City/-049C-E053 D65C"]
    ring=next(r[1] for r in json.loads(parcels.read_bytes()) if r[0]=="D65C")
    bounds=opening(mesh,ring)
    a,b=ring[:2]
    normal=entry["normal"]
    along=sum(bounds["door field"][0])*.5
    depth=bounds["door field"][2][1]
    center=[a[i]+along*(b[i]-a[i])/math.dist(a,b) for i in range(2)]
    target=[entry["center"][i]-.38*normal[i] for i in (0,2)]
    verify(math.dist(center,target)<.004,"wrong shop bay")
    # Actual leaf is recessed behind the outer wall. Check its full height
    # against the image separately from the outer portal's framing.
    foot=bounds["door field"][1][0]
    top=bounds["shop bronze"][1][1]
    inner=dict(entry,center=[x+(depth-.38)*n for x,n in zip(entry["center"],normal)],
               height=top-foot)
    inner["center"][1]=(foot+top)*.5
    left,right=bounds["door field"][0]
    gap=margins(frame,inner,centered=False,half_width=(right-left)*.5)
    verify(gap>.06,"shop leaf clipped")
    return dict(bounds=bounds,leaf_margin=gap)


class ShopTests(unittest.TestCase):
    def test_components_and_depth(self):
        def part(name,s,t,y,h,front,back):
            return (name,[(s,y,-front),(t,h,-back)],[])
        mesh=[part("door field",7.42,8.56,-.1,.68,-.414,-.478),
              part("handle brass",7.56,7.59,.71,.95,-.3,-.35),
              part("shop bronze",7.33,8.65,0,2.11,-.35,-.46),
              part("cut reveal",7.34,8.64,-.03,2.13,.01,-.45)]
        ring=[(0,0),(15,0)]
        self.assertEqual(len(opening(mesh,ring)),4)
        for bad in (mesh[:-1],mesh[1:]+[part("door field",7.42,8.56,-.1,.68,-.21,-.27)]):
            with self.assertRaises(ValueError):
                opening(bad,ring)
