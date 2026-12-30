"""Check the real export's ticket booth against its single mapped footprint."""
import math
import unittest
from buildings import verify
from test_west_survey import read


KEY="osm-1570125472"
OWNER="OldTownEast/Lot_"+KEY
REMOVED={"render650_1590":[60,0],"roof650_8":[60,0],"wall650_1590":[60,60]}


def verify_faces(faces,entrance):
    verify(len(faces)==4 and all(len(w)==51 for w in faces),"incomplete faces")
    worst=0.
    for wall in faces:
        for r in wall:
            verify(r and r[0]==OWNER and 0<=r[1]<.001 and .9999<r[2]<=1.00001,"offset or other owner")
            worst=max(worst,r[1])
    verify(len(entrance)==3,"entry stations")
    steps=[]
    for points,obstacles in entrance:
        verify(len(points)==5 and obstacles==["",""],"blocked ticket booth")
        for j,r in enumerate(points):
            verify(r and -12.9<r[0]<-12.65 and .99<r[1]<=1.00001,"floor")
            if j:steps.append(abs(r[0]-points[j-1][0]))
    verify(max(steps)<.03,"step at door")
    return dict(casts=204,peak_m=worst,floor_samples=15,peak_step_m=max(steps),unobstructed=6)


def check_planty(log,lots):
    old,=read(log,"Planty retired")
    base,=read(log,"Planty base")
    (walls,entrance),=read(log,"Planty checks")
    verify(old==REMOVED and math.dist(base,[-666.5655,-12.794,454.09625,-2.49331])<.002,"booth replacement")
    lot=lots[KEY]
    verify(lot["exists"] and lot["node"]==OWNER+"/Envelope" and lot["verified_bodies"]=={OWNER:4}
           and lot["direct_contacts"]==lot["samples"]==lot["ground"]==4 and not lot["issues"]
           and not lot["materials"] and not lot["unverified_edges"],"wrong lot or collider")
    cover,=read(log,"courtyard cover")
    verify(len(cover)==2 and all(len(v)==49 for v in cover),"incomplete roof grid")
    roofs={}
    for k,grid in zip(["osm-221182652","osm-1034601500"],cover):
        hits=[r for r in grid if r]
        verify(all(len(r)==2 and math.isfinite(r[0]) and r[1] for r in hits),"roof")
        roofs[k]=dict(grid_count=49,hits=len(hits),layers=sorted({r[1] for r in hits}))
    return dict(verify_faces(walls,entrance),retired=old,datum=base,other_courtyard_surfaces=roofs)


def check_stop(log,require_vertices=True):
    (contacts,paths),=read(log,"Planty stop")
    verify(contacts==["Planty"+n for n in ("Back","Bench","Roof","Bin","Left","Right")],"shelter contacts")
    verify(len(paths)==7,"missing walk")
    steps=[]
    offsets=[]
    for blocks,points in paths:
        verify(blocks==["","",""] and len(points)==41,"obstructed walk")
        for i,p in enumerate(points):
            verify(p and len(p)==3 and -.02<p[2]<.023 and .984<p[1]<=1.00001
                   and -13.<p[0]<-12.5,"surface discontinuity")
            offsets.append(p[2])
            if i:steps.append(abs(p[0]-points[i-1][0]))
    verify(max(steps)<.03,"step at shelter")
    result=dict(contacts=contacts,paths=len(paths),free_runs=3*len(paths),floor_samples=len(offsets),
                peak_step_m=max(steps),height_delta_m=[min(offsets),max(offsets)])
    if require_vertices:
        (n,low,high,worst),=read(log,"Planty vertices")
        verify(n==4158 and -12.9<low<high<-12.65 and 0<worst<.013,"pavement mesh or grade")
        result.update(vertices=n,visible_y_m=[low,high],max_rise_per_20cm_m=worst)
    return result


class TicketTests(unittest.TestCase):
    def test_shelter_and_path_clearance(self):
        import json
        parts=["Planty"+n for n in ("Back","Bench","Roof","Bin","Left","Right")]
        paths=[[["","",""],[[-12.8,1.,.012] for _ in range(41)]] for _ in range(7)]
        def line(mesh=(4158,-12.86,-12.71,.003)):
            return "TW660 Planty stop "+json.dumps([parts,paths])+"\nTW660 Planty vertices "+json.dumps(mesh)
        self.assertEqual(check_stop(line())["floor_samples"],287)
        for mesh in [(4157,-12.86,-12.71,.003),(4158,-12.86,-10.13,.48),(4158,-12.86,-12.71,.08)]:
            self.assertRaises(ValueError,check_stop,line(mesh))
        self.assertRaises(ValueError,check_stop,line().splitlines()[0])
        paths[0][0][2]="lamp"
        self.assertRaises(ValueError,check_stop,line())
        paths[0][0][2]=""
        for bad in [None,[-12.8,1.,.05],[-12.8,.89,.012],[-12.85,1.,.012]]:
            paths[1][1][18]=bad
            self.assertRaises(ValueError,check_stop,line())
        paths[1][1][18]=[-12.8,1.,.012]
        parts[2]=""
        self.assertRaises(ValueError,check_stop,line())

    def test_bad_owner_and_obstruction(self):
        walls=[[[OWNER,0.,1.] for _ in range(51)] for _ in range(4)]
        door=[[[[-12.78,1.] for _ in range(5)],["",""]] for _ in range(3)]
        self.assertEqual(verify_faces(walls,door)["casts"],204)
        for bad in [None,["legacy",0.,1.],[OWNER,.01,1.],[OWNER,0.,.9]]:
            walls[1][12]=bad
            self.assertRaises(ValueError,verify_faces,walls,door)
        walls[1][12]=[OWNER,0.,1.]
        door[2][1][0]="fence"
        self.assertRaises(ValueError,verify_faces,walls,door)
        door[2][1][0]=""
        door[1][0][2][0]= -12.69
        self.assertRaises(ValueError,verify_faces,walls,door)
