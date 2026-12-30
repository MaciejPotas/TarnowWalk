"""Replay transects through the seminary using the exported render buffers."""
import math
import unittest

from buildings import verify
from mesh_audit import surfaces, triangles, vertical
from test_west_survey import read

SKIN = "OldTownEast/WSD_Garden_DDB9"
SHELL = "City/Survey backdrop -1 4"
LENGTH = math.hypot(-3.28, 7.25)


def project(point):
    x, y, z = point
    u, v = x + 68.34, z + 380.96
    return ((-3.28*u + 7.25*v)/LENGTH, (-7.25*u - 3.28*v)/LENGTH, y)


def openings(data):
    # Measure the first visible surface from the garden, including the old
    # tile. A solid original wall behind a rendered column must still fail.
    stations = (1.05, 1.37, 1.69, 3.54, 4.02, 4.46, 6.46, 6.78, 7.05)
    hits = {(x,y): [] for x in stations for y in (-10.15,-9.6,-9.19,-8.58,-7.59)}
    for _,_,p,q,r in triangles(data,[SKIN,SHELL]):
        a,b,c = project(p),project(q),project(r)
        if min(a[2],b[2],c[2]) > -7.59 or max(a[2],b[2],c[2]) < -10.15:
            continue
        left, right = min(a[0],b[0],c[0]),max(a[0],b[0],c[0])
        for (x,y),values in hits.items():
            if left <= x <= right:
                depth = vertical(a,b,c,x,y)
                if depth is not None and -.5 < depth < 3.5:
                    values.append(depth)
    result = []
    for x in stations:
        face = max(hits[x,-7.59], default=-1.)
        verify(.92 < face < 2.5, ("rotunda",x,face))
        back = [max(hits[x,y],default=-1.) for y in (-10.15,-9.6,-9.19,-8.58)]
        verify(all(-.01 < z < .29 for z in back), ("blocked or missing return",x,back))
        result.append([x,face,max(back),face-max(back)])
    return result


def physics(log):
    verify(read(log,"garden cuts")==[{str(i):2 for i in range(48,62)}],"garden cuts")
    (base,) = read(log,"garden datum")
    (record,) = read(log,"garden checks")
    success,rays,steps = record
    verify(success is True and len(rays)==13 and len(steps)==2,"garden checks")
    for i,x in enumerate((1.26,3.98,6.74)):
        for j,y in enumerate((-10.06,-9.41)):
            u,v,owner,depth = rays[3*i+j]
            verify((u,v)==(x,y) and owner==("WSD_Door" if i==1 else "WSD_Return")
                   and abs(depth-(.148 if i==1 else 0))<.004,"garden opening")
        u,kind,owner,height = rays[3*i+2]
        verify((u,kind,owner)==(x,"ceiling","WSD_Soffit") and abs(height+7.89)<.004,"soffit")
    verify(rays[9:]==[[i,"pier",f"WSD_Pier{i}"] for i in (47,52,57,62)],"piers")
    verify(abs(steps[0]-base)<.004 and abs(steps[1]-base+.136)<.004,"stair")
    (treads,) = read(log,"garden treads")
    verify(len(treads)==39,"tread count")
    for j,(x,z,owner,height) in enumerate(treads):
        i=0 if j%3==0 else 1
        verify(abs(x-(4.26+(j//3-6)*.298))<.001 and z==(.52,.83,.98)[j%3]
               and owner==f"WSD_Tread{i}" and abs(height-steps[i])<.003,"tread surface")
    return dict(rays=rays,steps=steps,treads=treads)


def check(folder,log,samples):
    lot=samples["DDB9"]
    verify(lot["direct_contacts"]==lot["samples"]==lot["ground"]==52
           and not lot["issues"] and not lot["unverified_edges"],"DDB9 perimeter")
    return dict(physics=physics(log),profiles=openings(surfaces(folder,log)))


class GardenTests(unittest.TestCase):
    def test_survey_frame(self):
        x,z,h=project((-71.62,-10.,-373.71))
        self.assertAlmostEqual(x,LENGTH)
        self.assertAlmostEqual(z,0.)
        self.assertEqual(h,-10.)
        self.assertGreater(project((-72.17,0.,-378.06))[1],2.29)

    def test_no_return(self):
        with self.assertRaisesRegex(ValueError,"rotunda"):
            openings({SKIN:[],SHELL:[]})
