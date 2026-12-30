"""Cross-check DD51's two roof heights, visible walls and physics independently."""
import math
import unittest
from buildings import verify
from mesh_audit import levels, section, triangles, vertical
from test_west_survey import read

SURVEY="OldTownEast/MarketWing_DD51/Survey"
A944="approaches/A944 Rynek 2"
HOUSE="Rynek/Rynek 02"
HEIGHTS=[7.78,10.64,14.4,17.31]


def contacts(rows,previous):
    verify([r[0] for r in rows]==list(range(7,14)),"missing DD51 edges")
    verify(previous==[[""]*19],"obsolete rear collision")
    shared=0
    errors=[]
    for edge,hits in rows:
        verify(len(hits)==76,"incomplete DD51 side")
        for i,hit in enumerate(hits):
            verify(hit and 0<=hit[1]<(.032 if edge==13 else .005),"wall offset")
            if hit[0]=="Market walls":
                # Rynek 3 shares this boundary up to its lower storey.
                verify(edge==7 and i%4<2,"wrong shared wall")
                shared+=1
            else:
                verify(hit[0]=="MarketWing_DD51","wrong wall")
            errors.append(hit[1])
    return dict(casts=len(errors),shared=shared,maximum_m=max(errors),cleared=19)


def roof_tests(data):
    # Independently interpolate from the CityGML roof envelope in game axes.
    corners=[(157.955,17.687,-78.408),(158.105,17.827,-77.978),
             (159.575,19.257,-73.558),(169.045,18.997,-77.008),
             (171.845,18.997,-77.758),(172.435,18.987,-77.938),
             (176.053,18.967,-78.992)]
    low=(174.538,17.687,-83.045)
    samples=[]
    for a,b in zip(corners,corners[1:]):
        for i in range(1,11):
            for j in range(1,12-i):
                samples.append(tuple((i*x+j*y+(12-i-j)*z)/12 for x,y,z in zip(low,a,b)))
    seen=levels(data,[HOUSE,SURVEY],[(x,z) for x,y,z in samples])
    errors=[]
    for (_,y,_),hits in zip(samples,seen):
        verify(len(hits)==1 and hits[0][1]==SURVEY and abs(hits[0][0]-y)<.003,"hidden or missing slope")
        errors.append(abs(hits[0][0]-y))
    # Verify both edges of the vertical step along the upper house.
    for i in range(1,20):
        u=i/20
        x=low[0]+u*(corners[-1][0]-low[0])
        z=low[2]+u*(corners[-1][2]-low[2])
        left,right=levels(data,[HOUSE,SURVEY],[(x-.025,z),(x+.025,z)])
        verify(left and right and left[0][1]==SURVEY and right[0][1]==HOUSE
               and 17.65<left[0][0]<19. and 20.92<right[0][0]<21.2,"broken join")
    return dict(points=len(errors),peak_m=max(errors),step_pairs=19)


def eave_strip(data):
    points=[]
    for i in range(1,90):
        u=i/90
        for j in range(1,11):
            points.append((157.955+u*16.583+.2693*.04*j,-78.408-u*4.637+.963*.04*j))
    samples=levels(data,[A944,SURVEY,HOUSE],points)
    clearances=[]
    for row in samples:
        verify(row and row[0][1]==SURVEY,"cornice through slope")
        trim=[y for y,o,m in row if o==A944 and m=="ivory"]
        if trim:clearances.append(row[0][0]-max(trim))
    verify(len(clearances)>=89 and min(clearances)>.014,"cornice missing or too high")
    return dict(count=len(samples),over_trim=len(clearances),minimum_m=min(clearances))


def profile(data,rows,staggered=False):
    heights=[.52,.97,1.58,1.91,2.52,2.97] if staggered else [1.32,2.18]
    shift=.1 if staggered else 0.
    co,si=math.cos(1.8399826),math.sin(1.8399826)
    def local(v):
        x,y,z=v[0]-194.623,v[1]-7.246411,v[2]+84.381
        return (x*co-z*si,x*si+z*co,y)
    verify(len(rows)==70*len(heights) and all(rows),"incomplete front")
    surfaces=[tuple(local(v) for v in (a,b,c)) for _,_,a,b,c in triangles(data,["OldTownEast/Rynek_02"])]
    boxes=[(min(p[0] for p in t),max(p[0] for p in t),min(p[2] for p in t),max(p[2] for p in t),t) for t in surfaces]
    seen=[]
    for i,(u,h,body,contact) in enumerate(rows):
        verify(abs(u+shift-(i//len(heights)+1)*.2)<.0001 and abs(h-heights[i%len(heights)])<.0001
               and math.isfinite(contact),"frontage locations")
        depths=[vertical(*tri,u,h) for x0,x1,y0,y1,tri in boxes if x0<=u<=x1 and y0<=h<=y1]
        front=max((z for z in depths if z is not None and -.80<z<1.22),default=None)
        verify(front is not None,"missing front")
        seen.append([round(u,2),h,body,round(contact,4),round(front,4),round(contact-front,4)])
    verify(all(r[2]=="MarketContact_02" for r in seen),"missing front collision")
    offsets=[r[-1] for r in seen]
    return dict(count=len(seen),behind_m=-min(offsets),ahead_m=max(offsets),
                beyond_5cm=sum(abs(x)>.05 for x in offsets),profile=seen)


def canopy_checks(rows):
    verify(len(rows)==12 and all(rows),"incomplete canopy")
    clear=[]
    for i,(x,depth,owner,y) in enumerate(rows):
        verify(abs(x-14.168232*(.122+.141*(i//4)))<.0001 and
               abs(depth-[.84,1.173,1.78,2.401][i%4])<.0001 and owner=="MarketContact_02",
               "wrong canopy position")
        # Independent underside of the inclined cloth, fitting and valance.
        target=3.719-(depth-.068)*.911/2.356-.036*math.hypot(1.,.911/2.356)
        if i%4==1:target=2.6735
        if i%4==3:target=2.6095
        verify(abs(y-target)<.002,"wrong canopy underside")
        clear.append(y)
    return dict(count=len(rows),lowest_m=min(clear),highest_m=max(clear))


def check_rynek2(log,data,ring,row):
    verify(read(log,"Rynek2 fitted")==[[3080,12,7,3,6,22]],"source selection")
    verify(row["direct_contacts"]==12 and row["ground"]==row["samples"]==13
           and row["unverified_edges"]==[3] and not row["issues"],"DD51 ground survey")
    result=contacts(read(log,"Rynek2 side"),read(log,"Rynek2 previous"))
    result["roof"]=roof_tests(data)
    result["walls"]=[section(data,SURVEY,"Render A944",ring,i,HEIGHTS) for i in range(7,13)]
    # Openings interrupt A944. Check continuous bands between storeys.
    inner=[ring[12],[175.949,-83.44]]
    result["bands"]=section(data,A944,"Render A944",inner,1,[11.02,14.12,17.5])
    if read(log,"Rynek2 frontage"):
        rows,=read(log,"Rynek2 frontage")
        result["shop"]=profile(data,rows)
        result["eave"]=eave_strip(data)
    if read(log,"Rynek2 staggered"):
        extra,=read(log,"Rynek2 staggered")
        result["extra"]=profile(data,extra,True)
        verify(result["shop"]["beyond_5cm"]==0,"DD51 main profile")
        verify(all(abs(diff)<=.05 for _,y,_,_,_,diff in result["extra"]["profile"] if y<=2.52),
               "DD51 lower display profile")
    if read(log,"Rynek2 canopy"):
        canopy,=read(log,"Rynek2 canopy")
        result["canopy"]=canopy_checks(canopy)
        verify(result["extra"]["beyond_5cm"]==0,"DD51 fittings")
    return result


class WingTests(unittest.TestCase):
    def test_canopy_and_bar_are_separate(self):
        rows=[[14.168232*(.122+.141*i),depth,"MarketContact_02",y] for i in range(3)
              for depth,y in zip([.84,1.173,1.78,2.401],[3.3819,2.6735,3.0184,2.6095])]
        self.assertEqual(canopy_checks(rows)["count"],12)
        rows[1][-1]=3.2531
        self.assertRaises(ValueError,canopy_checks,rows)

    def test_require_complete_front(self):
        for rows in ([],[None]*140,[[1.,1.32,"MarketContact_02",.29]]*139):
            self.assertRaises(ValueError,profile,{},rows)
        self.assertRaises(ValueError,profile,{},[[1.,1.32,"MarketContact_02",.29]]*140,True)

    def test_require_complete_collision_and_empty_old_position(self):
        rows=[[edge,[["MarketWing_DD51",.001] for _ in range(76)]] for edge in range(7,14)]
        empty=[[""]*19]
        self.assertEqual(contacts(rows,empty)["casts"],532)
        self.assertRaises(ValueError,contacts,rows[:-1],empty)
        self.assertRaises(ValueError,contacts,rows,[[""]*18+["Approach walls"]])
        rows[0][1][0]=["Market walls",.002]
        self.assertEqual(contacts(rows,empty)["shared"],1)
        for faulty in [None,["wrong",.002],["MarketWing_DD51",.005],["Market walls",.001]]:
            rows[1][1][4]=faulty
            self.assertRaises(ValueError,contacts,rows,empty)
