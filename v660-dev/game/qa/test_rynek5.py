"""Reconcile the four courtyard panels with DD20, its roof and live physics."""
import math
import unittest
from buildings import verify
from test_west_survey import read
from mesh_audit import levels,triangles,vertical


def panels(records):
    verify([row[0] for row in records]==[13,14,15,16],"wrong side of Rynek 5")
    offsets=[]
    for edge,hits in records:
        verify(len(hits)==76,"missing sections")
        for r in hits:
            verify(r and r[0]=="MarketWing_DD20" and r[2] is not None
                   and 0<=r[1]<.006 and 0<=r[2]<.006 and abs(r[1]-r[2])<.0002,"courtyard wall")
            offsets.append(r[2])
    return dict(casts=len(offsets),maximum_m=max(offsets))


def shared_vertices(walk):
    pts=[(170.2959,5.7602,-34.2691),(172.5627,5.91,-34.6861),(177.953,6.063,-36.188)]
    for name in ("PavementRepairs","approaches/Approach ground"):
        for point in pts:
            found=[p for tri in walk[name] for p in tri if math.dist(p[::2],point[::2])<.002]
            verify(found and all(math.dist(p,point)<.0001 for p in found),"courtyard joint")
    return pts


def check_ground(log,data):
    verify(read(log,"Rynek5 infill")==[16] and read(log,"Rynek5 joint")==
           [["PavementRepairs",[3,4,2]],["Approach ground",[1,3,2]],["cobbles",[1,3,2]]],
           "Rynek5 triangle selection")
    grid,=read(log,"Rynek5 grid")
    walk,=read(log,"Rynek5 walk")
    pts=shared_vertices(walk)
    owner="OldTownEast/Rynek05Floor"
    cover=[owner,"OldTownEast/Public_1056_384","OldTownEast/Public_1008_384",
           "approaches/Approach paving"]
    verify(len(grid)==340 and {(round(r[0],2),round(r[1],2)) for r in grid}==
           {(round(169.17+.5*i,2),round(-42.19+.5*j,2)) for i in range(20) for j in range(17)},
           "Rynek5 incomplete floor grid")
    def key(face,lift):
        return sorted((round(x,4),round(y-lift,4),round(z,4)) for x,y,z in face)
    verify(sorted(key(face,.003) for _,_,*face in triangles(data,[owner]))==
           sorted(key(face,0) for face in walk["PavementRepairs"]),"Rynek5 floor shape")
    samples=levels(data,cover,[r[:2] for r in grid])
    offsets=[]
    fill=[]
    for r,visible in zip(grid,samples):
        verify(len(r)==5 and r[2] in walk and r[4]>.90,"Rynek5 missing floor")
        x,z,name,y,_=r
        hits=[vertical(*tri,x,z) for tri in walk[name]]
        verify(any(v is not None and abs(v-y)<.0002 for v in hits),"Rynek5 physics mismatch")
        heights=[h-y for h,_,_ in visible if 4.91<h<6.81]
        verify(heights and -.001<max(heights)<.03,"Rynek5 visible floor gap")
        offsets.append(max(heights))
        if name=="PavementRepairs":
            verify(abs(max(heights)-.003)<.0001,"Rynek5 infill gap")
            fill.append(max(heights))
    verify(len(fill)==229,"Rynek5 support changed")
    return dict(count=len(grid),max_m=max(offsets),min_m=min(offsets),joints=list(map(list,pts)),
                infill_count=len(fill),infill_max_m=max(fill),infill_triangles=16)


def check_rynek5(log,data,ring,row):
    verify(read(log,"Rynek5 faces")==[[8,8]],"old diagonal walls")
    verify(row["direct_contacts"]==row["samples"]==row["ground"]==14 and not row["issues"]
           and not row["unverified_edges"] and row["verified_bodies"].get("OldTownEast/MarketWing_DD20")==2,
           "wrong parcel or missing contact")
    stats=panels(read(log,"Rynek5 edge"))
    if read(log,"Rynek5 joint"):stats["ground"]=check_ground(log,data)
    points=[]
    for edge in range(13,17):
        a,b=ring[edge-1:edge+1]
        n=math.dist(a,b)
        dx,dz=(b[0]-a[0])/n,(b[1]-a[1])/n
        for j in range(1,20):
            x,z=a[0]+dx*n*j/20,a[1]+dz*n*j/20
            for d in (.035,-.035):points.append((x-dz*d,z+dx*d))
    samples=levels(data,["Rynek/Rynek 05"],points)
    roof=[max((y for y,owner,m in hits if m=="tile60"),default=None) for hits in samples]
    verify(all(y is not None and 16.<y<16.75 for y in roof[::2]) and
           all(y is None for y in roof[1::2]),"roof overhang changed")
    return dict(stats,roof_pairs=len(roof)//2,offset_m=.035,low_m=min(roof[::2]),high_m=max(roof[::2]))


class Rynek5Tests(unittest.TestCase):
    def test_surface_must_join_every_neighbour(self):
        pts=[[170.2959,5.7602,-34.2691],[172.5627,5.91,-34.6861],[177.953,6.063,-36.188]]
        walk={"PavementRepairs":[pts],"approaches/Approach ground":[pts]}
        self.assertEqual(len(shared_vertices(walk)),3)
        walk["PavementRepairs"].append([[172.5627,5.7851,-34.6861]])
        self.assertRaises(ValueError,shared_vertices,walk)
    def test_require_mesh_and_matching_physics(self):
        records=[[edge,[["MarketWing_DD20",.004,.004] for _ in range(76)]] for edge in range(13,17)]
        self.assertEqual(panels(records)["casts"],304)
        self.assertRaises(ValueError,panels,records[:-1])
        for faulty in [None,["wrong",.004,.004],["MarketWing_DD20",.007,.007],
                       ["MarketWing_DD20",.003,.005],["MarketWing_DD20",.003,None]]:
            records[2][1][35]=faulty
            self.assertRaises(ValueError,panels,records)
