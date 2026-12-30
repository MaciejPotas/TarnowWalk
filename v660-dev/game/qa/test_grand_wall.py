"""Screen the two Bernardynska returns for joinery embedded in stair masonry."""
import json
import math
import sys
import unittest
from access_index import survey
from buildings import digest,game,qa,verify
from test_west_survey import read


SIDES={("DB7B",3):("GrandWall_035",1),("D63D",5):("GrandWall_032",-1)}
DOORS={"DB7B/3/4":"GrandWall_035","D63D/5/3":"GrandWall_032"}


def enabled(root):
    return "func stair_return(" in (root/"snapshot/game/v660/district.gd").read_text("utf8")


def resolve_stairs(root,report,pending):
    if enabled(root):
        verify(report["stair_returns"]==DOORS,"unexpected stair exclusions")
        for slot in DOORS:pending.remove(slot)


def local(x,z):
    a,b=-4.208,-20.342
    length=math.hypot(a,b)
    x,z=x-226.047,z-44.055
    return (a*x+b*z)/length,(-b*x+a*z)/length


def margin(centre,normal,size,sign):
    x,y,z=centre
    nx,nz=normal
    w,h=size
    margins=[7.305-abs(y-2.285)-h*.5-.11]
    for offset in (-w*.5-.13,w*.5+.13):
        for depth in (0.,.46):
            s,u=local(x+nx*depth-nz*offset,z+nz*depth+nx*offset)
            margins.extend([.497-abs(sign*3.791-u),7.375-abs(9.71-s)])
    return min(margins)


def embedded(cells,bays):
    sides={("DB7B",3):1,("D63D",5):-1}
    axes={tuple(c[:2]):c[8:10] for c in cells}
    result={}
    for k,i,f,j,door,x,z,y,w,h in bays:
        if (k,i) not in sides:continue
        inside=margin((x,y,z),axes[k,i],(w,h),sides[k,i])
        if inside>.001:
            result[f"{k}/{i}/{f}/{j}"]=dict(door=door,margin_m=inside)
    return result


def body_margin(body,centre,normal,size,door):
    x,y,z=centre
    px,py,pz,width,height,length,xx,xz,zx,zz=body
    nx,nz=normal
    w,h=size
    gaps=[height/2-abs(y-py-h/2-.165),height/2-abs(y-py+h/2+.27)]
    for offset in (-w/2-.235,w/2+.235):
        for depth in (0.,.58 if door else .395):
            u=x-px+nx*depth-nz*offset
            v=z-pz+nz*depth+nx*offset
            gaps.extend((width/2-abs(u*xx+v*xz),length/2-abs(u*zx+v*zz)))
    return min(gaps)


def checked(tag,cells,bays):
    log=(qa/("probe"+tag)/"engine.log").read_text("utf-8-sig")
    fixtures=read(log,"stair fitting")
    walls=read(log,"stair wall")
    solids={}
    for name,*body,disabled,layer in walls:
        verify(name not in solids and not disabled and layer&1,("missing stair collision",name))
        solids[name]=body
    for name,side in SIDES.values():
        body=solids[name]
        x,y,z,w,h,d,xx,xz,zx,zz=body
        verify(math.dist((*local(x,z),y,w,h,d),(9.71,side*3.791,2.285,.994,14.61,14.75))<.001,
               ("wall placement",name))
        verify(math.dist(local(x+xx,z+xz),(9.71,side*3.791+1))<.001 and
               math.dist(local(x+zx,z+zz),(8.71,side*3.791))<.001,"wall rotation")
        verify(sum(math.dist(p,body)<.001 for p in fixtures)==1,"render and collision differ")
    # Check every hand-made stair window and the oak portal, independently
    # of the ordinary opening schedule and the suppression log.
    for side,offsets in ((-1,[5.,10.,15.]),(1,[4.6,10.])):
        for s in offsets:
            for y in (.071,3.564):
                check_fixture(fixtures,s,y,side)
    check_fixture(fixtures,13.983,3.564,1,curved=True)
    verify(sum(math.dist((*local(p[0],p[2]),p[1],*p[3:6]),
                         (13.983,3.118,-1.567,1.213,2.1,.068))<.002 for p in fixtures)==1,"oak portal")
    axes={tuple(c[:2]):c[8:10] for c in cells}
    margins={}
    expected={}
    kept=0
    for k,i,f,j,door,x,z,y,w,h in bays:
        if (k,i) not in SIDES:continue
        owner,_=SIDES[k,i]
        nx,nz=axes[k,i]
        gap=body_margin(solids[owner],(x,y,z),(nx,nz),(w,h),door)
        name=f"{k}/{i}/{f}/{j}"
        centre=(x+.104*nx,y,z+.104*nz,w+.24,h+.22,.15)
        observed=sum(math.dist(p[:6],centre)<.001 for p in fixtures)
        if gap>.01:
            verify(observed==0,("buried trim still present",name))
            margins[name]=gap
            expected[k,i,f,j]=(owner,-2)
        else:
            verify(observed==1,("visible trim removed",name))
            kept+=1
    verify(margins.keys()==embedded(cells,bays).keys() and len(margins)==22 and kept==7,"changed coverage")
    verify({f"{k}/{i}/{j}":expected[k,i,f,j][0] for k,i,f,j,door,*_ in bays
            if door and (k,i,f,j) in expected}==DOORS,"other stair entrances")
    return expected,margins


def check_fixture(fixtures,s,y,side,curved=False):
    size=(1.421,1.983,.082) if side<0 or curved else (1.173,2.127,.086)
    u=side*(3.25-(.069 if side<0 or curved else .064))
    count=sum(math.dist((*local(p[0],p[2]),p[1],*p[3:6]),(s,u,y,*size))<.002 for p in fixtures)
    verify(count==1,("stair window",s,u,y,count))


def audit(tag):
    _,cells,bays,*_,meta=survey(tag)
    root=qa/tag
    script=root/"snapshot/game/v660/motion_grand.gd"
    verify(digest(script)==json.loads((root/"manifest.json").read_bytes())["source"]["v660/motion_grand.gd"],
           "wrong stair model")
    source=script.read_text("utf8")
    verify("_frame(Vector2(226.047,44.055),Vector2(221.839,23.713))" in source and
           '_block(i*3.791,2.285,9.71,.994,14.61,14.75,plaster,"Wall")' in source,"recheck wall bounds")
    plan=embedded(cells,bays)
    verify(len(plan)==22 and {k for k,v in plan.items() if v["door"]}=={"D63D/5/0/3","DB7B/3/0/4"},
           "recheck buried joinery")
    results=dict(**meta,source=digest(script),candidates=plan)
    if enabled(root):
        _,clearance=checked(tag,cells,bays)
        results.update(full_margins=clearance,kept_frames=7,stair_windows=11,portals=1)
    path=game/"docs/v660"/f"grand-wall-{tag}.json"
    if path.exists():verify(json.loads(path.read_bytes())==results,"different result")
    else:
        with path.open("x",encoding="utf-8") as f:json.dump(results,f,indent=2)
    print(tag,len(plan),min(v["margin_m"] for v in plan.values()))


class GrandTests(unittest.TestCase):
    def test_threshold_nose_and_ends(self):
        box=(0,0,0,3,4,1,1,0,0,1)
        args=((0,0,-.02),(0,1),(1.2,2.5))
        self.assertGreater(body_margin(box,*args,False),.01)
        self.assertLess(body_margin(box,*args,True),0.)
        self.assertLess(body_margin(box,(.8,0,-.25),(0,1),(1.2,2.5),True),0.)
        self.assertLess(body_margin(box,(0,.6,-.25),(0,1),(1.2,2.5),True),0.)
    def test_sides_and_coping(self):
        p=(228.28,-2.38,35.2721)
        n=(-.98,.2)
        self.assertGreater(margin(p,n,(1.51,2.52),1),.1)
        self.assertLess(margin(p,n,(1.51,2.52),-1),0)
        self.assertLess(margin((p[0],9.,p[2]),n,(1.51,2.52),1),0)
        self.assertLess(margin(p,n,(18.,2.52),1),0)


if __name__=="__main__":
    audit(*sys.argv[1:])
