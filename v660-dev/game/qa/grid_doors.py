"""Reconcile collision grids with the facing building beyond both jambs."""
import json
import math
import re
import unittest
from buildings import verify, qa
from camera_clearance import prepare, distance
from test_west_survey import read


def solid(names, grid):
    if len(names)!=1 or len(grid)!=9:
        return False
    return all(hit and hit[0]==0 and abs(hit[1])<=.22 and -1.00001<=hit[2]<-.99 for hit in grid)


def agrees(owner, peer):
    return (owner=="OldTownEast/Lot_"+peer or owner=="OldTownEast/Shell_"+peer
            or owner in {"Rynek/Market walls","approaches/Approach walls","City/District walls"}
            or bool(re.fullmatch(r"Krakowska/wall650_([0-9]+)/wall650_\1_col",owner)))


def impassable(grid,names,edges,x,z,y,w,h,nx,nz):
    """Prove that even the .62 m walking capsule cannot fit across the opening.

    A lower eave can expose a header while blocking the entire walkable
    part of a doorway. Require a continuous measured wall and three hits
    on the actual collider at mid-height. The third ray may miss above it.
    """
    if len(grid)!=9 or len(names)!=1 or not names[0].startswith("OldTownEast/Lot_"):return
    peer=names[0].removeprefix("OldTownEast/Lot_")
    if any(v and (v[0]!=0 or v[2]>-.98) for v in grid):return
    samples=grid[1::3]
    if not all(samples):return
    measured=sorted(v[1] for v in samples)
    if measured[0]<-.2 or measured[-1]>.5:return
    found=[]
    for _,_,a,b,c,d,lo,hi,ox,oz,_ in edges.get(peer,[]):
        den=nx*ox+nz*oz
        if den>-.98 or lo>y-h/2-.05 or hi<y-h/2+max(2.,h-.18):continue
        lengths=[]
        for side in (-w/2-.13,0,w/2+.13):
            u,v=x+nz*side-a,z-nx*side-b
            depth=-(u*ox+v*oz)/den
            along=(u+nx*depth)*(c-a)+(v+nz*depth)*(d-b)
            if not 0<=along<=(c-a)**2+(d-b)**2:break
            lengths.append(depth)
        if len(lengths)==3 and max(abs(r-s) for r,s in zip(sorted(lengths),measured))<.003:
            found.append(peer)
    if len(found)==1:return peer


def shared_segment(names,grid,segment,peer_ring):
    """Resolve coincident tiles only on a complete reversed cadastral boundary."""
    if len(names)!=2 or len(set(names))!=2 or len(grid)!=9:return False
    if not all(re.fullmatch(r"Krakowska/wall650_([0-9]+)/wall650_\1_col",name) for name in names):return False
    if not all(hit and hit[0] in (0,1) and abs(hit[1])<.001 and -1.00001<=hit[2]<-.999 for hit in grid):return False
    if {hit[0] for hit in grid}!={0,1}:return False
    a,b=segment
    return a!=b and sum(peer_ring[i-1]==b and p==a for i,p in enumerate(peer_ring))==1


def spans(ring,x,z,nx,nz,half,steps):
    """Signed distances to one continuous opposing boundary, including the trim."""
    area=sum(ring[i-1][0]*p[1]-ring[i-1][1]*p[0] for i,p in enumerate(ring))
    if not area:return
    for i,(c,d) in enumerate(ring):
        a,b=ring[i-1]
        length=math.hypot(c-a,d-b)
        if not length:continue
        scale=math.copysign(1/length,area)
        ox,oz=(d-b)*scale,(a-c)*scale
        cos=nx*ox+nz*oz
        if cos>-.99:continue
        depths=[]
        for side in steps:
            u,v=x+nz*side*half-a,z-nx*side*half-b
            depth=-(u*ox+v*oz)/cos
            along=((u+nx*depth)*(c-a)+(v+nz*depth)*(d-b))/length
            if min(along,length-along)<.02:break
            depths.append(depth)
        if len(depths)==len(steps):yield i,cos,depths


def backed(names,grid,bounds,rings,k,x,z,w,nx,nz):
    """Ground may hit the sidewalk. Both higher rows must follow the opposite wall."""
    if len(grid)!=9:return
    middle,upper=grid[1::3],grid[2::3]
    if not all(middle+upper) or len({v[0] for v in middle})!=1:return
    candidates=[]
    for peer,x0,x1,z0,z1,_ in bounds:
        if peer==k or not (x0-1<x<x1+1 and z0-1<z<z1+1):continue
        for edge,cos,depths in spans(rings[peer],x,z,nx,nz,w/2+.13,(-1,0,1)):
            if max(map(abs,depths))>.22:continue
            owner=names[middle[0][0]]
            foundation=f"OldTownEast/Foundation_{peer}_{edge}"
            if owner not in (foundation,"OldTownEast/Lot_"+peer,"OldTownEast/Shell_"+peer,
                             "Walowa/Walowa architecture"):continue
            # motion_foundations.gd places a .24 m hull .045 m behind the facade.
            def matches(row,offset):
                if any(abs(v[2]-cos)>.0005 for v in row):return False
                ds=[v[1] for v in row]
                return any(max(abs(a+offset-b) for a,b in zip(order,ds))<.003
                           for order in (depths,depths[::-1]))
            if not matches(middle,.075/cos if owner==foundation else 0.):continue
            if all(names[v[0]]==owner for v in upper):
                if not matches(upper,.075/cos if owner==foundation else 0.):continue
            elif not (owner==foundation and all(names[v[0]]=="City/District walls" for v in upper)
                      and matches(upper,0.)):continue
            candidates.append(peer)
    if len(candidates)==1:return candidates[0]


def narrow(profile,ring,x,z,width,nx,nz,edge=None,offset=0.):
    """Require a single plane at all 15 points. An open end is inconclusive."""
    if len(profile)!=15 or not all(profile) or width<.62:return False
    valid=0
    half=width/2+.13
    for i,cos,depths in spans(ring,x,z,nx,nz,half,(-1,-.5,0,.5,1)):
        if edge is not None and i!=edge:continue
        if any(v[0]!=0 or abs(v[2]-cos)>.0005 for v in profile):continue
        measured=[d+offset/cos for d in depths]
        if min(measured)<-.20:continue
        # A .31 m radius walker can't put its centre on the door jamb.
        # Interpolate the most favourable separation available to its centre.
        slope=abs(measured[-1]-measured[0])/(2*half)
        if measured[2]+slope*(width/2-.31)>.60:continue
        if any(all(abs(v[1]-ds[j//3])<.003 and v[1]<=.63 for j,v in enumerate(profile))
               for ds in (measured,measured[::-1])):
            valid+=1
    return valid==1


def clearance_rows(log,folder,visible,axes,rings,rows):
    samples=read(log,"door clearance")
    verify(len(samples)==len(visible) and {tuple(r[:3]) for r in samples}==set(visible),
           "missing or repeated pedestrian profile")
    # gallery.gd uses the adjacent surveyed house returns, not the generalised parcel.
    gallery="osm-913610792"
    outline=[rings["DDDE"][j] for j in (0,20,19,18,17,16,15)]+rings[gallery][5:7]
    plinth="osm-213811939"
    base,=[r[1] for r in json.loads((folder/"foundations.json").read_bytes()) if r[0]=="Rynek/Rynek 06"]
    verify(base==rings[plinth],"Rynek 6 geometry changed")
    clear=set()
    candidates={}
    for k,i,j,names,profile in samples:
        verify(len(profile)==15 and len(set(names))==len(names) and
               all(v is None or len(v)==3 and type(v[0]) is int and 0<=v[0]<len(names)
                   and -.241<v[1]<1.761 and abs(v[2])<1.00001 for v in profile) and
               {v[0] for v in profile if v}==set(range(len(names))),"invalid pedestrian profile")
        slot=f"{k}/{i}/{j}"
        if slot in rows:continue
        if not names:
            clear.add(k)
            continue
        if len(names)!=1 or not all(profile):continue
        edge,offset=None,0.
        if names[0].startswith("OldTownEast/Lot_"):
            peer=names[0].removeprefix("OldTownEast/Lot_")
        elif m:=re.fullmatch(r"OldTownEast/Foundation_Rynek_06_([0-9]+)",names[0]):
            peer,edge,offset=plinth,int(m[1]),.18
        else:continue
        if peer==k or peer not in rings:continue
        x,z,y,w,h=visible[k,i,j]
        nx,nz=axes[k,i]
        if narrow(profile,outline if peer==gallery else rings[peer],x,z,w,nx,nz,edge,offset):
            candidates[slot]=[peer,*[round(v,5) for v in (x,z,y,w,h,nx,nz)]]
    return {slot:row for slot,row in candidates.items() if slot.split("/")[0] in clear}


def centre_rows(log,visible,axes,rings,rows):
    """Reviewed returns. The trim can extend beyond a corner even though
    no usable walker centre can get past it. Require a second entrance.
    """
    cases={("DF7D",17,2):("D67A",2,"OldTownEast/Lot_D67A"),
           ("osm-999704096",0,0):("D99E",2,"City/District walls"),
           ("E16E",8,0):("E16F",7,"OldTownEast/Shell_E16F")}
    scans={}
    for token in ("door grid","door clearance","door stance"):
        records=read(log,token)
        scans[token]={tuple(r[:3]):r[3:] for r in records}
        verify(len(records)==len(visible) and scans[token].keys()==visible.keys(),token)
    result={}
    for key,(peer,edge,owner) in cases.items():
        k,i,j=key
        x,z,y,w,h=visible[key]
        nx,nz=axes[k,i]
        slot=f"{k}/{i}/{j}"
        verify(slot not in rows and w>=1.5,slot)
        verify(any(l==k and not names and f"{l}/{a}/{b}" not in rows for (l,a,b),(names,_) in
                   scans["door clearance"].items()),("missing alternate",slot))
        names,stance=scans["door stance"][key]
        verify(len(stance)==5 and all(stance),("clear stance",slot))
        bodies,hits=scans["door clearance"][key]
        labels,grid=scans["door grid"][key]
        segments=[(cos,ds) for idx,cos,ds in spans(rings[peer],x,z,nx,nz,w/2-.31,(-1,0,1))
                  if idx==edge and max(map(abs,ds))<.35]
        verify(len(segments)==1,("missing return",slot))
        cos,ds=segments[0]
        if owner.startswith("OldTownEast/Shell_"):
            # The plinth below the cathedral square wall projects beyond
            # the named collision shell. Match the body in this run only.
            verify(all(v and labels[v[0]]==owner and abs(v[1])<.001 and v[2]<-.999
                       for v in grid[1::3]) and max(map(abs,ds))<.001,"shell position")
            verify(all(v and -.135<v[1]<-.128 and v[2]<-.999 for v in hits[::3]+hits[1::3]),
                   "raised base")
            owner=bodies[hits[0][0]]
            verify(all(bodies[v[0]]==owner for v in hits[::3]+hits[1::3]),"different base")
        else:
            # Three central columns span 88.5 cm, 5 mm less than the
            # centre range. The continuous segment above covers both ends.
            def consistent(order):
                return all(v and bodies[v[0]]==owner and abs(v[2]-cos)<.0006
                           and abs(v[1]-order[t//3])<.003 for t,v in enumerate(hits[3:12]))
            verify(consistent(ds) or consistent(ds[::-1]),("return profile",slot))
        verify(owner in names and all(names.index(owner) in contacts for contacts in stance),
               ("incomplete obstruction",slot))
        result[slot]=[peer,*[round(v,5) for v in (x,z,y,w,h,nx,nz)]]
    return result


def review(tag,rings,cells,bays,excluded,check_clearance=False,split_tiles=False,backing=False,profiles=False,centres=False):
    log=(qa/("probe"+tag)/"engine.log").read_text("utf-8-sig")
    grids=read(log,"door grid")
    visible={(k,i,j):(x,z,y,w,h) for k,i,f,j,door,x,z,y,w,h in bays
             if door and (k,i,f,j) not in excluded}
    verify(len(grids)==len(visible) and {tuple(g[:3]) for g in grids}==set(visible),
           "missing or repeated door grid")
    axes={(c[0],c[1]):c[8:10] for c in cells}
    bounds=list(prepare(rings.items()))
    walls={}
    for c in cells:walls.setdefault(c[0],[]).append(c)
    rows={}
    for k,i,j,names,grid in grids:
        verify(len(grid)==9 and all(v is None or len(v)==3 and type(v[0]) is int and
               0<=v[0]<len(names) and -.241<v[1]<.581 and abs(v[2])<1.00001 for v in grid),
               "invalid grid data")
        x,z,y,w,h=visible[k,i,j]
        nx,nz=axes[k,i]
        if check_clearance:
            peer=impassable(grid,names,walls,x,z,y,w,h,nx,nz)
            if peer and peer!=k:
                rows[f"{k}/{i}/{j}"]=[peer,*[round(v,5) for v in (x,z,y,w,h,nx,nz)]]
                continue
        single=solid(names,grid)
        if not single and not (split_tiles and len(names)==2):continue
        candidates=[]
        for other,x0,x1,z0,z1,edges in bounds:
            if other==k or not (x0-2<x<x1+2 and z0-2<z<z1+2):continue
            if all(distance(x+nx*t+nz*s,z+nz*t-nx*s,edges)==0
                   for t in (.46,.85,1.22) for s in (-w*.5-.13,0,w*.5+.13)):
                candidates.append(other)
        if len(candidates)!=1 or not agrees(names[0],candidates[0]):continue
        if not single and not shared_segment(names,grid,(rings[k][i-1],rings[k][i]),rings[candidates[0]]):continue
        rows[f"{k}/{i}/{j}"]=[candidates[0],*[round(v,5) for v in (x,z,y,w,h,nx,nz)]]
    if backing:
        pending={}
        retained=set()
        for k,i,j,names,grid in grids:
            slot=f"{k}/{i}/{j}"
            if slot in rows:continue
            x,z,y,w,h=visible[k,i,j]
            nx,nz=axes[k,i]
            peer=backed(names,grid,bounds,rings,k,x,z,w,nx,nz)
            if peer:
                pending[slot]=[peer,*[round(v,5) for v in (x,z,y,w,h,nx,nz)]]
            elif not any(grid):
                retained.add(k)
        rows.update((slot,row) for slot,row in pending.items() if slot.split("/")[0] in retained)
    if profiles:
        rows.update(clearance_rows(log,qa/tag/"snapshot/game/v660",visible,axes,rings,rows))
    if centres:
        rows.update(centre_rows(log,visible,axes,rings,rows))
    return rows


def checked(tag,rings,cells,bays,excluded):
    path=qa/tag/"snapshot/game/v660/closed_doors.gd"
    text=path.read_text("utf8")
    profiles="const PEDESTRIAN=true" in text
    if profiles:
        log=(qa/("probe"+tag)/"engine.log").read_text("utf-8-sig")
        capsule=read(log,"walker capsule")
        verify(len(capsule)==1 and math.dist(capsule[0],[.31,1.79,1.,1.])<.0001,
               "walker dimensions changed")
    expected=review(tag,rings,cells,bays,excluded,check_clearance="const CLEARANCE=true" in text,
                    split_tiles="const SPLIT_TILES=true" in text,backing="const BACKING=true" in text,
                    profiles=profiles,centres="const CENTRES=true" in text)
    verify(json.loads(text.split("const PANELS=",1)[1])==expected,"stale party wall records")
    return {(k,int(i),0,int(j)):(row[0],-1)
            for name,row in expected.items() for k,i,j in [name.split("/")]}


class CollisionTests(unittest.TestCase):
    def test_pedestrian_gap_requires_all_heights_and_both_jambs(self):
        hits=[[0,.59,-1]]*15
        ring=[[-2,.59],[2,.59],[2,4],[-2,4]]
        args=(ring,0,0,1.51,0,1)
        self.assertTrue(narrow(hits,*args))
        for i in range(15):
            for bad in (None,[0,.58,-1],[0,.59,.9],[1,.59,-1]):
                self.assertFalse(narrow(hits[:i]+[bad]+hits[i+1:],*args))
        ring[0][0]=-.8
        self.assertFalse(narrow(hits,*args))
        ring[:2]=[[-2,.64],[2,.64]]
        self.assertFalse(narrow([[0,.64,-1]]*15,*args))

    def test_pedestrian_plinth_requires_exact_index_and_offset(self):
        hits=[[0,-.18,-1]]*15
        args=(hits,[[-2,0],[2,0],[2,4],[-2,4]],0,0,1.51,0,1)
        self.assertTrue(narrow(*args,1,.18))
        self.assertFalse(narrow(*args,0,.18))
        self.assertFalse(narrow(*args,1,.075))

    def test_plinth_must_align_with_named_edge_and_upper_wall(self):
        names=["OldTownEast/Foundation_B_1","City/District walls","footpath"]
        grid=[[2,0,0],[0,-.075,-1],[1,0,-1]]*3
        rings={"B":[[-3,0],[3,0],[3,3],[-3,3]]}
        args=(list(prepare(rings.items())),rings,"A",0,0,1.5,0,1)
        self.assertEqual(backed(names,grid,*args),"B")
        for idx,bad in [(1,None),(4,[0,-.07,-1]),(5,[2,0,-1]),(7,[0,-.075,-.96]),(8,None)]:
            self.assertIsNone(backed(names,grid[:idx]+[bad]+grid[idx+1:],*args))
        for wrong in ("OldTownEast/Foundation_C_1","OldTownEast/Foundation_B_0"):
            self.assertIsNone(backed([wrong,*names[1:]],grid,*args))
        rings["B"][0][0]=-.87
        self.assertIsNone(backed(names,grid,*args))

    def test_split_requires_two_real_tiles_and_a_full_reversed_wall(self):
        names=[f"Krakowska/wall650_{n}/wall650_{n}_col" for n in (1096,1196)]
        grid=[[0,0,-1]]+[[1,.00002,-1]]*8
        edge=([1,0],[7,0])
        ring=[[7,0],[1,0],[4,2]]
        self.assertTrue(shared_segment(names,grid,edge,ring))
        for bad in (None,[1,.002,-1],[0,0,.99]):
            self.assertFalse(shared_segment(names,grid[:-1]+[bad],edge,ring))
        self.assertFalse(shared_segment(names,grid,edge,ring[::-1]))
        self.assertFalse(shared_segment(names,grid,edge,[[7,0],[1.01,0],[4,2]]))
        self.assertFalse(shared_segment([names[0],"other"],grid,edge,ring))

    def test_low_wall_has_to_span_the_frame(self):
        hits=[[0,.38,-1],[0,.38,-1],None]*3
        wall=["B",0,3,.38,-3,.38,-.2,2.38,0,-1,"survey"]
        args=(["OldTownEast/Lot_B"],{"B":[wall]},0,0,1.26,1.5,2.52,0,1)
        self.assertEqual(impassable(hits,*args),"B")
        for i in [1,4,7]:
            self.assertIsNone(impassable(hits[:i]+[None]+hits[i+1:],*args))
        wall[7]=2.15
        self.assertIsNone(impassable(hits,*args))
        wall[7]=2.38
        wall[2]=.87
        self.assertIsNone(impassable(hits,*args))
    def test_require_every_corner(self):
        hits=[[0,.18,-1]]*9
        self.assertTrue(solid(["wall"],hits))
        for bad in [None,[0,.24,-1],[0,.1,-.97],[1,.1,-1]]:
            self.assertFalse(solid(["wall"],hits[:-1]+[bad]))
        self.assertFalse(solid(["wall","other"],hits))
        self.assertFalse(agrees("OldTownEast/Lot_A","B"))
        self.assertFalse(agrees("OldTownEast/Public_438","B"))
        self.assertTrue(agrees("Krakowska/wall650_3/wall650_3_col","B"))
