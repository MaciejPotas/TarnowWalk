"""Replay surface measurements from a single live survey without launching the game."""
from collections import defaultdict
from contextvars import ContextVar
from functools import wraps
from types import MappingProxyType
import json
import math
import struct
from buildings import digest, verify
from test_west_survey import read

MARKET="Rynek/Rynek 04"
EAST="approaches/A609 Rynek 4"
WEST="approaches/A602 Plac Kazimierza Wielkiego 2"
GALLERY="approaches/Passage vaults piers and glazed gallery"

_current=ContextVar("current_survey",default=None)


def one_survey(fn):
    """Keep immutable vertex buffers only for the lifetime of a single audit."""
    @wraps(fn)
    def run(*args,**kwargs):
        state=_current.set({})
        try:
            return fn(*args,**kwargs)
        finally:
            _current.reset(state)
    return run


def surfaces(folder,log):
    binary,index=folder/"surfaces.bin",folder/"surfaces.json"
    records=json.loads(index.read_bytes())
    key=(len(records),digest(binary),digest(index))
    verify(read(log,"geometry cache")==[list(key)],"geometry digest")
    cache=_current.get()
    if cache is not None and key in cache:
        return cache[key]
    result=defaultdict(list)
    with binary.open("rb") as f:
        for owner,slot,material,n,m in records:
            verify(len(result[owner])==slot and 0<n<2_000_000 and 0<m<6_000_000 and m%3==0,"mesh format")
            points=tuple(struct.iter_unpack("<fff",f.read(n*12)))
            ids=struct.unpack(f"<{m}I",f.read(m*4))
            verify(len(points)==n and max(ids)<n and all(math.isfinite(x) for v in points for x in v),"bad points")
            result[owner].append((material,points,ids))
        verify(not f.read(1),"unexpected geometry")
    if cache is None:
        return result
    snapshot=MappingProxyType({owner:tuple(parts) for owner,parts in result.items()})
    cache[key]=snapshot
    return snapshot


def triangles(data,owners):
    for owner in owners:
        verify(owner in data,owner)
        for mat,points,ids in data[owner]:
            for i in range(0,len(ids),3):
                yield owner,mat,points[ids[i]],points[ids[i+1]],points[ids[i+2]]


def vertical(a,b,c,x,z):
    # Barycentric projection. Include both halves at a shared edge.
    dx,dz=b[0]-a[0],b[2]-a[2]
    ex,ez=c[0]-a[0],c[2]-a[2]
    det=dx*ez-ex*dz
    if abs(det)<1e-10:return
    u=((x-a[0])*ez-(z-a[2])*ex)/det
    v=(dx*(z-a[2])-dz*(x-a[0]))/det
    if min(u,v,1-u-v)>=-1e-7:
        return (1-u-v)*a[1]+u*b[1]+v*c[1]


def levels(data,owners,positions):
    result=[[] for p in positions]
    for owner,mat,a,b,c in triangles(data,owners):
        x0=min(a[0],b[0],c[0])
        x1=max(a[0],b[0],c[0])
        z0=min(a[2],b[2],c[2])
        z1=max(a[2],b[2],c[2])
        for i,(x,z) in enumerate(positions):
            if not (x0-1e-6<=x<=x1+1e-6 and z0-1e-6<=z<=z1+1e-6):continue
            y=vertical(a,b,c,x,z)
            if y is not None:result[i].append((y,owner,mat))
    return [sorted(p,reverse=True) for p in result]


def section(data,owner,kind,ring,edge,heights):
    a,b=ring[edge-1],ring[edge]
    length=math.dist(a,b)
    nx,nz=-(b[1]-a[1])/length,(b[0]-a[0])/length
    mesh=[]
    for _,material,p,q,r in triangles(data,[owner]):
        if material!=kind:continue
        # Rotate the face into distance along the edge, normal offset, elevation.
        face=[((x-a[0])*nz-(z-a[1])*nx,(x-a[0])*nx+(z-a[1])*nz,y) for x,y,z in (p,q,r)]
        if min(v[1] for v in face)>.01 or max(v[1] for v in face)<-.01:continue
        mesh.append(face)
    errors=[]
    for h in heights:
        for i in range(1,20):
            distances=[vertical(*tri,length*i/20,h) for tri in mesh]
            peak=min((abs(x) for x in distances if x is not None),default=math.inf)
            verify(peak<.008,(owner,edge,h,i,peak))
            errors.append(peak)
    return dict(owner=owner,material=kind,levels_m=heights,count=len(errors),peak_m=max(errors))


def check_eave(data,log,ring):
    (key,j,x,z),=read(log,"uncovered point")
    verify(key=="D887" and j==16 and math.dist((x,z),(173.10333,-61.05425))<.0001,"different roof sample")
    a,b=ring[9:11]
    length=math.dist(a,b)
    dx,dz=-(b[1]-a[1])/length,(b[0]-a[0])/length
    setback=(x-a[0])*dx+(z-a[1])*dz
    verify(0<setback<.003,"not at eave")
    points=[(x+dx*t,z+dz*t) for t in (0.,.001,.005,.05)]
    raw,*insets=levels(data,[MARKET,EAST,GALLERY],points)
    verify(raw and raw[0][1:]==(EAST,"stone60") and 20.<raw[0][0]<20.2 and
           any(o==GALLERY and 10.<y<11. for y,o,m in raw),"missing cornice or vault")
    verify(all(p and p[0][1:]==(MARKET,"tile60") and 21.7<p[0][0]<22. for p in insets),"missing roof")
    return dict(index=j,point=[x,z],inside_m=setback,first=list(raw[0]),insets_m=[.001,.005,.05],
                tile_height_m=[p[0][0] for p in insets])


def check_finish(data,log):
    verify(read(log,"Tertila paving")==[{"cobbles":168,"court stone":1186}],"pavement range")
    length=math.hypot(35.077,7.246)
    def point(u,v):
        return (150.636+(u*35.077+v*7.246)/length,-52.845+(-u*7.246+v*35.077)/length)
    slab,base="OldTownEast/TertilaSlabs","approaches/Approach paving"
    grid=[point(i*.5,v) for i in range(1,72) for v in (-2.27,-1.62,-1.,-.51,.07,.45,1.05,1.7,2.4)]
    transitions=[point(u+du,v) for u in (0.,36.) for v in (-1.25,-1.,-.6,0.,.6,1.,1.25) for du in (-.04,.04)]
    hits=levels(data,[slab,base],grid+transitions)
    offsets=[]
    for row in hits[:len(grid)]:
        verify(row and row[0][1]==slab and any(owner==base for y,owner,m in row),"exposed old pavement")
        offsets.append(row[0][0]-max(y for y,owner,m in row if owner==base))
    verify(min(offsets)>.003 and max(offsets)<.05,"surface blend")
    ends=hits[len(grid):]
    verify(all(ends),"missing threshold")
    peak=max(abs(a[0][0]-b[0][0]) for a,b in zip(ends[::2],ends[1::2]))
    verify(peak<.018,"visible step")
    return dict(slab_samples=len(grid),separation_m=[min(offsets),max(offsets)],
                threshold_pairs=len(ends)//2,peak_m=peak)


def check_mesh(folder,log,rings,lots):
    data=surfaces(folder,log)
    verify(all(lots[k]["exists"] and lots[k]["node"]==WEST for k in ("D888","D889")),"shared model assignment")
    profiles={}
    for k,edges,owner,kind,heights in [
            ("D889",[2,3,4],WEST,"Render A602",[15.4,15.95,23.98]),
            ("D887",[10,12],EAST,"Render A609",[15.4,15.95])]:
        for edge in edges:
            profiles[f"{k}-{edge}"]=section(data,owner,kind,rings[k],edge,heights)
    ends=[section(data,owner,kind,rings["D889"],1,[7.8,8.6])
          for owner,kind in [(WEST,"Render A602"),(EAST,"Render A609")]]
    result=dict(receipt=read(log,"geometry cache")[0],eave=check_eave(data,log,rings["D887"]),
                upper=profiles,arcade_end=ends)
    if "OldTownEast/TertilaSlabs" in data:
        result["finish"]=check_finish(data,log)
        for i in (3,4,5):
            profiles[f"D888-{i}"]=section(data,WEST,"Render A602",rings["D888"],i,[21.,23.,24.])
    if read(log,"Rynek5 faces"):
        from test_rynek5 import check_rynek5
        result["rynek5"]=check_rynek5(log,data,rings["DD20"],lots["DD20"])
    if read(log,"Rynek2 fitted"):
        from test_rynek2 import check_rynek2
        result["rynek2"]=check_rynek2(log,data,rings["DD51"],lots["DD51"])
    if read(log,"hall profile"):
        from test_hall_profile import check_hall
        result["hall"]=check_hall(data,log,rings["D7D1"])
    if read(log,"hall junction"):
        from test_hall_profile import junction
        rows,=read(log,"hall junction")
        result["junction"]=junction(rows,rings["D7D1"])
    if read(log,"small site check"):
        from test_pavilions import check_sites
        result["small_sites"]=check_sites(data,log,rings,lots)
    if read(log,"gallery check"):
        from test_gallery import check_gallery
        result["leliwita"]=check_gallery(data,log,rings,lots)
    return result


def check_ground(log):
    (lowered,peak),=read(log,"Tertila lowered")
    verify(lowered==9 and abs(peak-6.69105)<.002,"arcade grade")
    rows=read(log,"Tertila floor")
    verify([r[0] for r in rows]==list(range(1,16,2)),"missing slab lines")
    errors=[]
    piers=[]
    for j,line in rows:
        verify([r[0] for r in line]==list(range(49 if j<4 else 1,144,2)),"missing slab samples")
        for r in line:
            verify(len(r)==5,"floor missing")
            i,y,h,up,name=r
            verify(.998<up<=1.00001 and 5.79<y<6.88,"bad pavement")
            if name=="Approach walls":
                verify(j==5 and i in (47,61,63,77) and abs(y-h)<.011,"unexpected wall")
                piers.append(i)
                continue
            verify(name==("TertilaArcade" if j<4 else "Approach ground") and .003<y-h<.02,"slab alignment")
            errors.append(y-h)
    verify(piers==[47,61,63,77],"missing pier bases")
    paths=read(log,"Tertila arcade")
    verify([r[0] for r in paths]==[-3.62,-3.33,-3.04],"incomplete arcade survey")
    for v,path in paths:
        verify(len(path)==93,"walk length")
        for i,r in enumerate(path):
            verify(r and r[0]==12+i*.25 and r[1]=="TertilaArcade" and abs(r[2])<.001,"arcade floor")
            # A602 and A609 both close this side lane at station 12.81.
            expected=[[y,"Approach walls"] for y in (.24,1.15,1.9)] if i==4 else []
            verify(r[3]==expected,"wall missing or blocked arcade")
    return dict(terrain_changes=lowered,points=len(errors),pier_indices=piers,delta_m=[min(errors),max(errors)],
                arcade_ground=279,arcade_end_m=[12.75,13.],free_interval_m=[13.,35.],free_rays=3*3*88)


def check_return(log):
    (visible,rows),=read(log,"Tertila return")
    verify(visible is True and len(rows)==65,"arcade return visibility")
    for row in rows:
        verify(row and row[0]=="TertilaReturn" and abs(row[1]-.302)<.001 and
               abs(row[1]-row[2])<.001,"arcade end opening")
    return dict(casts=len(rows),max_error_m=max(abs(hit-mesh) for owner,hit,mesh in rows))


def audit(folder,log,lots,plan):
    rings={k:ring for k,ring,*rest in json.loads(plan.read_bytes())}
    result=dict(check_mesh(folder,log,rings,lots),ground=check_ground(log))
    if "TertilaReturn" in plan.with_name("tertil.gd").read_text("utf8"):
        result["return_wall"]=check_return(log)
    if plan.with_name("rynek5_bay.gd").exists():
        verify("rynek5" in result,"missing DD20 measurements")
    if plan.with_name("pavilion_pair.gd").exists():
        verify("small_sites" in result,"missing small site measurements")
    if plan.with_name("rynek2_wing.gd").exists():
        verify("rynek2" in result,"missing DD51 measurements")
        if "Rynek2 frontage" in plan.with_name("rynek2_wing.gd").read_text("utf8"):
            verify("eave" in result["rynek2"] and "shop" in result["rynek2"],"missing DD51 roof or shop")
        if "Rynek2 staggered" in plan.with_name("rynek2_wing.gd").read_text("utf8"):
            verify("extra" in result["rynek2"] and "hall" in result,"missing wall checks")
        if "Rynek2 canopy" in plan.with_name("rynek2_wing.gd").read_text("utf8"):
            verify("canopy" in result["rynek2"] and "junction" in result,"missing exterior casts")
    return result
