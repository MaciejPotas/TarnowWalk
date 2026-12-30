"""Screen the two Bernardynska returns for joinery embedded in stair masonry."""
import json
import math
import sys
import unittest
from access_index import survey
from buildings import digest,game,qa,verify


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
    path=game/"docs/v660"/f"grand-wall-{tag}.json"
    if path.exists():verify(json.loads(path.read_bytes())==results,"different result")
    else:
        with path.open("x",encoding="utf-8") as f:json.dump(results,f,indent=2)
    print(tag,len(plan),min(v["margin_m"] for v in plan.values()))


class GrandTests(unittest.TestCase):
    def test_sides_and_coping(self):
        p=(228.28,-2.38,35.2721)
        n=(-.98,.2)
        self.assertGreater(margin(p,n,(1.51,2.52),1),.1)
        self.assertLess(margin(p,n,(1.51,2.52),-1),0)
        self.assertLess(margin((p[0],9.,p[2]),n,(1.51,2.52),1),0)
        self.assertLess(margin(p,n,(18.,2.52),1),0)


if __name__=="__main__":
    audit(*sys.argv[1:])
