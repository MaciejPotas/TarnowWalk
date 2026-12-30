"""Verify the hall, shopfronts and ramp against the unpacked survey and scene meshes."""
import math
import unittest
from buildings import verify
from mesh_audit import surfaces,triangles,levels,vertical
from test_west_survey import read


def hall_geometry(posts,aisles,pairs):
    verify(len(posts)==128 and all(posts),"four pillar samples per post")
    for i,(name,radius) in enumerate(posts):
        verify(name==f"BurekColumn_{i//4:02d}" and abs(radius-.127)<.001,"column name or radius")
    verify(aisles==[None]*18,"blocked market corridor")
    verify(len(pairs)==30 and len({r[0] for r in pairs})==30,"missing or duplicate sign")
    for i,(name,text,x,y,z,facing) in enumerate(sorted(pairs)):
        k=2*i+1
        side=-1 if i<15 else 1
        verify(name==f"BurekPair_{k:02d}" and text==f"{k:02d}, {k+1:02d}","mismatched numbering")
        verify(math.dist((x,y,z),(-19.6+i%15*2.8,3.417,side*4.967))<.001 and
               abs(facing+side)<.0001,"sign outside frame or facing away from aisle")
    return dict(column_casts=len(posts),signs=len(pairs),clear_paths=len(aisles))


def table_profiles(data,contacts):
    verify(len(contacts)==140 and all(contacts),"table coverage")
    positions=[]
    c,s=math.cos(.44),math.sin(.44)
    for i in range(28):
        x=i%14*2.85-18.5+(.273 if i%14==7 else 0)
        z=2.833 if i<14 else -2.833
        for u,v in [(0,0),(.381,1.206),(-.381,1.206),(.381,-1.206),(-.381,-1.206)]:
            positions.append((182.39+c*(x+u)+s*(z+v),116.1-s*(x+u)+c*(z+v)))
    faces=levels(data,["OldTownEast/Burek_Stragany"],positions)
    errors=[]
    for i,((owner,y,up),surface) in enumerate(zip(contacts,faces)):
        verify(surface and owner==f"BurekTable_{i//5:02d}" and abs(up-1)<.0001,"incorrect stall hit")
        errors.append(abs(y-surface[0][0]))
    verify(max(errors)<.001,"board and table collision differ")
    return dict(samples=len(errors),peak_m=max(errors))


def shopfronts(data,rays):
    verify(len(rays)==42 and all(rays),"missing reveal cast")
    recesses=[]
    steps=[]
    for site,x0,z0,x1,z1,openings in [
            ("Zydowska_3_DDB2",299.815,-135.498,292.035,-134.108,[(1.257,0),(3.578,4),(6.426,1)]),
            ("Zydowska_5_DDE6",309.255,-137.348,299.815,-135.498,[(1.193,1),(4.086,0),(6.359,0),(8.522,1)])]:
        owner="OldTownEast/"+site
        span=math.hypot(x1-x0,z1-z0)
        a,b=(x1-x0)/span,(z1-z0)/span
        def project(p):
            x,y,z=p[0]-x0,p[1],p[2]-z0
            return (a*x+b*z,a*z-b*x,y)
        mesh=[[project(p) for p in (v1,v2,v3)] for _,_,v1,v2,v3 in triangles(data,[owner])]
        for x,count in openings:
            for h in (8.072,8.815):
                front=[]
                for shift in (-.829,.112,.836):
                    u,y,d,depth=rays[len(recesses)*3+len(front)]
                    verify(math.dist((x,h,shift),(u,y,d))<.0001,"unexpected survey position")
                    verify(abs(depth-(.18 if shift==.112 else .41))<.001,"unexpected wall collision")
                    hits=[val for t in mesh if (val:=vertical(*t,x+shift,h)) is not None]
                    verify(hits,"gap in street facade")
                    front.append(max(hits))
                reveal=min(front[0],front[2])-front[1]
                verify(.128<reveal<.261,"missing reveal or blocked window")
                recesses.append(reveal)
            if count:
                # Sample the centre of each successive tread, below the door.
                positions=[(x0+a*x-b*(.633+j*.297),z0+b*x+a*(.633+j*.297)) for j in range(count)]
                measured=levels(data,[owner],positions)
                heights=[max(y for y,_,_ in values if 5.7<y<7.2) for values in measured]
                verify(all(abs(u-v-.397/4)<.001 for u,v in zip(heights,heights[1:])),"incorrect rise")
                steps.extend(heights)
    return dict(casts=len(rays),minimum_reveal_m=min(recesses),maximum_reveal_m=max(recesses),steps=steps)


def drive_surface(data,profile,weather):
    verify(weather[:5]==[True]*5 and .039<=weather[5]<=1.01,"weather or road texture mismatch")
    c,s=math.cos(.01818),math.sin(.01818)
    points=[]
    for x,j,__,y,up in profile:
        z=-50.51+.25*j
        points.append((-541.515+c*x+s*z,236.555-s*x+c*z))
    faces=levels(data,["OldTownEast/DH_Swit_DE03/EastDrive"],points)
    verify(len(faces)==85 and all(faces),"missing apron triangles")
    error=max(abs(row[0][0]+12.28-hit[3]) for row,hit in zip(faces,profile))
    verify(error<.001,"drive mesh and profile differ")
    return dict(measured=len(faces),max_error_m=error,shared_powder=True)


def post_clearance(x,z,tx,tz):
    dx,dz=tx-x,tz-z
    verify(dx*dx+dz*dz>.25,"sightline too short")
    def gap(px,pz):
        t=max(0,min(1,((px-x)*dx+(pz-z)*dz)/(dx*dx+dz*dz)))
        return math.hypot(x+t*dx-px,z+t*dz-pz)-.127
    return min(gap(i*2.8-21,side) for i in range(16) for side in (-5.15,5.15))


def shop_views(log,frames):
    shops,=read(log,'Burek shops')
    verify(len(shops)==19 and len({tuple(row) for row in shops})==19,"missing shop signs")
    result={}
    c,s=math.cos(.44),math.sin(.44)
    for key,label,u,v in [('E424','ZIOŁA',-12.89,-6.65),('E3B3','ZIOŁA',19.1,-6.61),
                          ('E2B5','KWIATY',-10.19,8.68)]:
        matches=[row for row in shops if math.dist((u,v),(row[1],row[3]))<.045]
        verify(len(matches)==1,"missing or duplicate target "+key)
        words,tx,ty,tz,nz=matches[0]
        frame=frames['views/'+key+'-detail']
        a,b,d=frame['camera']
        x,z=c*(a-182.39)-s*(d-116.1),s*(a-182.39)+c*(d-116.1)
        verify(words==label and nz*(z-tz)>.8,"wrong or reversed shop sign")
        pitch,yaw,roll=frame['angles']
        yaw-=.44
        verify(abs(roll)<.001,"rolled camera")
        gaps=[]
        for i in range(-5,6):
            dx,dy,dz=tx+i*.088-x,ty-b-7.12,tz-z
            forward=-math.sin(yaw)*dx-math.cos(yaw)*dz
            depth=forward*math.cos(pitch)+dy*math.sin(pitch)
            height=dy*math.cos(pitch)-forward*math.sin(pitch)
            width=math.cos(yaw)*dx-math.sin(yaw)*dz
            extent=depth*math.tan(math.radians(frame['fov'])/2)
            verify(abs(height)<extent and abs(width)<extent*1.6,"sign outside frame "+key)
            gaps.append(post_clearance(x,z,x+dx,tz))
        verify(min(gaps)>.012,"pillar hides sign "+key)
        result[key]=dict(sign=label,samples=len(gaps),minimum_gap_m=min(gaps))
    return result


def check(folder,log,graphics):
    def single(token):
        item,=read(log,token)
        return item
    data=surfaces(folder,log)
    material,=read(graphics,"Swit drive material")
    return dict(hall=hall_geometry(single("Burek pillars"),single("Burek corridors"),single("Burek pairs")),
                tables=table_profiles(data,single("Burek tables")),facades=shopfronts(data,single("Zydowska depth")),
                apron=drive_surface(data,single("apron profile"),material))


class HallTests(unittest.TestCase):
    def test_pillar_between_camera_and_sign(self):
        self.assertLess(post_clearance(-12.6,-2,-12.6,-6.65),0)
        self.assertGreater(post_clearance(-12.6,-5.43,-12.6,-6.65),.14)
        self.assertGreater(post_clearance(16.8,-2,16.8,-6.65),1.)
        self.assertRaises(ValueError,post_clearance,1,1,1,1)

    def test_require_aisles_radius_and_facing(self):
        posts=[[f"BurekColumn_{i//4:02d}",.127] for i in range(128)]
        lanes=[None]*18
        signs=[[f"BurekPair_{i*2+1:02d}",f"{i*2+1:02d}, {i*2+2:02d}",-19.6+i%15*2.8,3.417,
                -4.967 if i<15 else 4.967,1 if i<15 else -1] for i in range(30)]
        self.assertEqual(hall_geometry(posts,lanes,signs)["signs"],30)
        self.assertRaises(ValueError,hall_geometry,posts[:-1],lanes,signs)
        self.assertRaises(ValueError,hall_geometry,posts,lanes[1:]+["wall"],signs)
        signs[5][-1]=-1
        self.assertRaises(ValueError,hall_geometry,posts,lanes,signs)
        signs[5][-1]=1
        posts[4][1]=.091
        self.assertRaises(ValueError,hall_geometry,posts,lanes,signs)

    def test_require_real_surfaces(self):
        self.assertRaises(ValueError,table_profiles,{},[None]*140)
        self.assertRaises(ValueError,shopfronts,{},[None]*42)
        self.assertRaises(ValueError,drive_surface,{},[],[True,True,True,False,True,.08])
