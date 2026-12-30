"""Cross-sections of the visible northern walls against the live hall colliders."""
import math
import unittest
from buildings import verify
from mesh_audit import triangles, vertical
from test_west_survey import read

HALL="Rynek/Town Hall D7D1"
TOWER="OldTownEast/HallTowerCore"
MARKET="Rynek/Market walls"
HEIGHTS=(7.1,7.88,10.05)


def surfaces_at(data,ring,edge):
    a,b=ring[edge-1:edge+1]
    length=math.dist(a,b)
    ux,uz=(b[0]-a[0])/length,(b[1]-a[1])/length

    def project(v):
        x,y,z=v[0]-a[0],v[1],v[2]-a[1]
        return ux*x+uz*z,uz*x-ux*z,y

    faces=[]
    for _,material,va,vb,vc in triangles(data,[HALL]):
        if min(va[1],vb[1],vc[1])>max(HEIGHTS) or max(va[1],vb[1],vc[1])<min(HEIGHTS):continue
        vs=[project(f) for f in (va,vb,vc)]
        if max(v[0] for v in vs)<0 or min(v[0] for v in vs)>length:continue
        faces.append((material,vs))
    samples=[]
    for i in range(1,20):
        for h in HEIGHTS:
            hits=[(d,m) for m,f in faces if (d:=vertical(*f,i*length/20,h)) is not None and -1.6<d<1.6]
            samples.append(sorted(hits,reverse=True))
    return samples


def match_section(edge,hits,samples):
    verify(len(samples)==len(hits)==57 and all(samples),"missing hall surface")
    deviations=[]
    gaps=[]
    recesses=[]
    offsets=[]
    for j,(hit,visible) in enumerate(zip(hits,samples)):
        station=j//3+1
        height=HEIGHTS[j%3]
        if hit is None:
            verify(edge==4 and station>=18,"unexpected open hall wall")
            gaps.append([station,height])
            continue
        owner,depth,alignment=hit
        verify(owner==(TOWER if edge in (3,4) else MARKET) or
               (owner==MARKET and edge==4 and station==13),"wrong hall body")
        verify(math.isfinite(depth) and abs(depth)<1.6 and 0<=alignment<=1.00001,"bad cast")
        visible_depth,material=visible[0]
        if j%3==1:
            if abs(visible_depth-depth)>.01:
                recesses.append([station,material,visible_depth,depth])
            continue
        verify(abs(visible_depth-depth)<.005,"hall collider separated from masonry")
        deviations.append(abs(visible_depth-depth))
        offsets.append(depth)
    return dict(casts=len(hits),exposed=len(deviations),max_error_m=max(deviations),
                cadastral_range_m=[min(offsets),max(offsets)],missing=gaps,window_profile=recesses)


def junction(rows,ring):
    return _side_casts(rows,ring,(.68,.93,1.24))


def origins(rows,ring):
    return _side_casts(rows,ring,(1.6,))


def _side_casts(rows,ring,shifts):
    per_station=len(HEIGHTS)*len(shifts)
    verify(len(rows)==2*per_station and all(rows),"missing north-wall contacts")
    # Locate the two interior stations in the hall's retained north frame.
    a,b=ring[3:5]
    length=math.dist(a,b)
    distances=[]
    for i,(station,shift,y,owner,distance,alignment) in enumerate(rows):
        verify(station==18+i//per_station and abs(shift-shifts[i//3%len(shifts)])<.0001
               and abs(y-HEIGHTS[i%3])<.0001,"wrong junction station")
        x=a[0]+(b[0]-a[0])*station/20+shift*(b[1]-a[1])/length
        z=a[1]+(b[1]-a[1])*station/20-shift*(b[0]-a[0])/length
        expected=((x-248.73)*10.23+(z+92.38)*25.43)/math.hypot(10.23,25.43)
        verify(owner==MARKET and .999<alignment<1.001 and expected>.6
               and abs(expected-distance)<.004,"north facade missing or shifted")
        distances.append(distance)
    return dict(count=len(rows),min_inside_m=min(distances),max_inside_m=max(distances))


def check_hall(data,log,ring):
    rows=read(log,"hall profile")
    verify([row[0] for row in rows]==[3,4,5,6],"missing D7D1 profile")
    return {str(k):match_section(k,hits,surfaces_at(data,ring,k)) for k,hits in rows}


class HallTests(unittest.TestCase):
    def test_actual_ray_origins(self):
        ring=[[0.,0.]]*3+[[233.075,-88.048],[234.245,-85.458]]
        rows=[[i,1.6,h,MARKET,d,1.] for i,d in [(18,.66499),(19,.80697)] for h in HEIGHTS]
        self.assertEqual(origins(rows,ring)["count"],6)
        for k,value in enumerate([19,1.24,10.05,TOWER,.677,.83]):
            bad=[row[:] for row in rows]
            bad[0][k]=value
            self.assertRaises(ValueError,origins,bad,ring)
        self.assertRaises(ValueError,origins,rows[:-1],ring)
        self.assertRaises(ValueError,junction,rows,ring)

    def test_junction_requires_an_exterior_cast(self):
        ring=[[0.,0.]]*3+[[233.075,-88.048],[234.245,-85.458]]
        for rows in [[],[None]*18,[[18,.68,7.1,TOWER,.7,1.]]*18,[[18,.68,7.1,MARKET,0.,1.]]*18]:
            self.assertRaises(ValueError,junction,rows,ring)

    def test_require_the_actual_masonry_and_owner(self):
        hit=[MARKET,.62,.999]
        samples=[[(.62,"")]]*57
        self.assertEqual(match_section(5,[hit]*57,samples)["exposed"],38)
        for faulty in [None,[TOWER,.62,.999],[MARKET,.64,.999],[MARKET,math.nan,.999]]:
            self.assertRaises(ValueError,match_section,5,[faulty]+[hit]*56,samples)
        self.assertRaises(ValueError,match_section,5,[hit]*57,[[]]+samples[1:])

    def test_no_automatic_pass_at_the_tower_junction(self):
        hits=[[TOWER,.3,.997]]*51+[None]*6
        samples=[[(.30,"")]]*57
        result=match_section(4,hits,samples)
        self.assertEqual(len(result["missing"]),6)
        self.assertEqual(result["exposed"],34)
        self.assertRaises(ValueError,match_section,4,[None]+hits[1:],samples)
